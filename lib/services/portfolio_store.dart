import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/services/contact_service.dart';

class PortfolioStore with ChangeNotifier {
  static final PortfolioStore _instance = PortfolioStore._();
  factory PortfolioStore() => _instance;
  PortfolioStore._()
    : _portfolioData = PortfolioData.empty(),
      _isLoading = true,
      _hasLoaded = false;

  @visibleForTesting
  PortfolioStore.withPortfolioData(PortfolioData data)
    : _portfolioData = data,
      _isLoading = false,
      _hasLoaded = true;

  final ContactService _contactService = const ContactService();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  DocumentReference<Map<String, dynamic>> get _document =>
      FirebaseFirestore.instance.collection('portfolio').doc('data');

  CollectionReference<Map<String, dynamic>> get _messagesCollection =>
      FirebaseFirestore.instance.collection('contact_messages');

  PortfolioData _portfolioData;
  PortfolioData get portfolioData => _portfolioData;

  List<ContactMessage> _messages = [];
  List<ContactMessage> get messages => List.unmodifiable(_messages);

  bool _isLoading;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  bool _isLoadingMessages = false;
  bool get isLoadingMessages => _isLoadingMessages;

  bool _hasLoaded;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _messagesError;
  String? get messagesError => _messagesError;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> load({bool force = false}) async {
    if (_hasLoaded && !force) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (!_firebaseReady) {
        _portfolioData = PortfolioData.empty();
        _errorMessage = 'Firebase is unavailable; portfolio data could not be loaded.';
        _hasLoaded = true;
        return;
      }

      final snapshot = await _document.get().timeout(
        const Duration(seconds: 6),
      );
      if (snapshot.exists && snapshot.data() != null) {
        _portfolioData = PortfolioData.fromJson(snapshot.data()!);
      } else {
        _portfolioData = PortfolioData.empty();
      }
      _hasLoaded = true;
    } catch (e) {
      debugPrint('Error loading portfolio data: $e');
      _portfolioData = PortfolioData.empty();
      _errorMessage = 'Unable to load portfolio data. Check your connection and try again.';
      _hasLoaded = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> save(PortfolioData data) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (!_firebaseReady) {
        throw StateError('Firebase is not initialized.');
      }
      await _document.set(data.toJson()).timeout(const Duration(seconds: 10));
      _portfolioData = data.copyWith();
      _hasLoaded = true;
    } catch (e) {
      _errorMessage = 'Failed to save changes: $e';
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages() async {
    _isLoadingMessages = true;
    _messagesError = null;
    notifyListeners();

    final firestoreMessages = <ContactMessage>[];
    final backendMessages = <ContactMessage>[];
    String? firestoreErr;
    String? backendErr;
    var firestoreOk = false;
    var backendOk = false;

    if (_firebaseReady) {
      try {
        final query = await _messagesCollection
            .orderBy('createdAt', descending: true)
            .limit(100)
            .get()
            .timeout(const Duration(seconds: 8));
        firestoreMessages.addAll(
          query.docs.map(
            (doc) => ContactMessage.fromFirestore(doc.id, doc.data()),
          ),
        );
        firestoreOk = true;
      } on FirebaseException catch (e) {
        debugPrint('Firestore messages error: ${e.code} ${e.message}');
        firestoreErr = e.code == 'permission-denied'
            ? 'Firestore permission denied (deploy updated firestore.rules)'
            : 'Firestore error (${e.code})';
      } catch (e) {
        debugPrint('Firestore messages error: $e');
        firestoreErr = 'Firestore request failed';
      }

      try {
        final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
        if (idToken != null && idToken.isNotEmpty) {
          final fetched = await _contactService.fetchAdminMessages(
            idToken: idToken,
          );
          backendMessages.addAll(fetched);
          backendOk = true;
        }
      } on ContactException catch (e) {
        debugPrint('Backend messages error: ${e.message}');
        backendErr = e.message;
      } catch (e) {
        debugPrint('Backend messages error: $e');
        backendErr = 'Backend API unreachable';
      }
    } else {
      _messagesError = 'Firebase is unavailable; inbox requires Firebase.';
      _isLoadingMessages = false;
      notifyListeners();
      return;
    }

    if (firestoreOk || backendOk) {
      final merged = <ContactMessage>[...firestoreMessages];
      final seenKeys = firestoreMessages
          .map((m) => '${m.email.toLowerCase()}|${m.subject}|${m.message}')
          .toSet();
      for (final msg in backendMessages) {
        final key = '${msg.email.toLowerCase()}|${msg.subject}|${msg.message}';
        if (!seenKeys.contains(key)) {
          merged.add(msg);
          seenKeys.add(key);
        }
      }
      merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _messages = merged;
      _messagesError = null;
    } else {
      final backendSummary = backendErr != null ? 'Backend: $backendErr' : null;
      final parts = <String>[?firestoreErr, ?backendSummary];
      _messagesError = parts.isNotEmpty
          ? parts.join(' · ')
          : 'Could not load inbox messages.';
    }

    _isLoadingMessages = false;
    notifyListeners();
  }

  Future<void> toggleMessageRead(ContactMessage msg) async {
    if (!_firebaseReady) return;
    final nextState = !msg.isRead;
    try {
      if (msg.source == MessageSource.backend) {
        final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
        if (idToken == null || idToken.isEmpty) return;
        await _contactService.updateMessageRead(
          idToken: idToken,
          messageId: msg.id,
          isRead: nextState,
        );
      } else {
        await _messagesCollection.doc(msg.id).update({'isRead': nextState});
      }
      _messages = _messages
          .map((m) => m.id == msg.id ? m.copyWith(isRead: nextState) : m)
          .toList();
      _messagesError = null;
    } catch (e) {
      _messagesError = 'Could not update message: $e';
    }
    notifyListeners();
  }

  Future<void> deleteMessage(String id) async {
    if (!_firebaseReady) return;
    final target = _messages.where((m) => m.id == id).firstOrNull;
    if (target == null) return;
    try {
      if (target.source == MessageSource.backend) {
        final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
        if (idToken == null || idToken.isEmpty) return;
        await _contactService.deleteBackendMessage(
          idToken: idToken,
          messageId: target.id,
        );
      } else {
        await _messagesCollection.doc(target.id).delete();
      }
      _messages = _messages.where((m) => m.id != id).toList();
      _messagesError = null;
    } catch (e) {
      _messagesError = 'Could not delete message: $e';
    }
    notifyListeners();
  }

  Future<void> addProject(Project project) async {
    final updatedProjects = List<Project>.from(_portfolioData.projects)
      ..add(project);
    await save(_portfolioData.copyWith(projects: updatedProjects));
  }

  Future<void> addSkill(Skill skill) async {
    final updatedSkills = List<Skill>.from(_portfolioData.skills)..add(skill);
    await save(_portfolioData.copyWith(skills: updatedSkills));
  }

  Future<void> addTraining(Training training) async {
    final updatedTraining = List<Training>.from(_portfolioData.training)
      ..add(training);
    await save(_portfolioData.copyWith(training: updatedTraining));
  }

  Future<void> addCertificate(Certificate certificate) async {
    final updatedCertificates = List<Certificate>.from(
      _portfolioData.certificates,
    )..add(certificate);
    await save(_portfolioData.copyWith(certificates: updatedCertificates));
  }

}
