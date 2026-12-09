import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/portfolio_data.dart';

class ContactException implements Exception {
  ContactException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Submits contact form messages to FastAPI (POST /api/contact) and mirrors
/// validated messages to Firestore so the Admin Inbox stays durable on serverless hosts.
class ContactService {
  const ContactService();

  Future<void> submitMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final trimmedSubject = subject.trim().isEmpty
        ? 'Portfolio Inquiry'
        : subject.trim();
    final trimmedMessage = message.trim();

    final uri = Uri.parse('$kApiBaseUrl/api/contact');
    var apiAccepted = false;

    try {
      final response = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': trimmedName,
              'email': trimmedEmail,
              'subject': trimmedSubject,
              'message': trimmedMessage,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final data = _decodeJson(response.bodyBytes);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final errorMsg = (data is Map)
            ? (data['error'] ?? data['detail'])
            : null;
        final code = (data is Map && data['code'] is String)
            ? data['code'] as String
            : null;
        throw ContactException(
          errorMsg is String
              ? errorMsg
              : 'Could not send your message. Please check your input.',
          code: code,
        );
      }

      apiAccepted = true;
    } on ContactException {
      rethrow;
    } catch (_) {
      apiAccepted = false;
    }

    if (Firebase.apps.isNotEmpty) {
      try {
        await FirebaseFirestore.instance
            .collection('contact_messages')
            .add({
              'name': trimmedName,
              'email': trimmedEmail,
              'subject': trimmedSubject,
              'message': trimmedMessage,
              'createdAt': DateTime.now().toUtc().toIso8601String(),
              'isRead': false,
            })
            .timeout(const Duration(seconds: 8));
        return;
      } catch (_) {
        if (apiAccepted) return;
      }
    }

    if (!apiAccepted) {
      throw ContactException(
        'Could not deliver your message right now. Please try again shortly.',
        code: 'DELIVERY_UNAVAILABLE',
      );
    }
  }

  Future<List<ContactMessage>> fetchAdminMessages({
    required String idToken,
    int page = 1,
    int pageSize = 50,
  }) async {
    final uri = Uri.parse(
      '$kApiBaseUrl/api/contact/messages?page=$page&page_size=$pageSize',
    );
    final response = await http
        .get(
          uri,
          headers: {
            'Authorization': 'Bearer $idToken',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    final data = _decodeJson(response.bodyBytes);
    if (response.statusCode != 200) {
      final msg = (data is Map) ? (data['error'] ?? data['detail']) : null;
      throw ContactException(
        msg is String ? msg : 'Backend returned HTTP ${response.statusCode}.',
      );
    }

    final items = (data is Map && data['items'] is List)
        ? data['items'] as List
        : const <dynamic>[];
    return items
        .whereType<Map>()
        .map((m) => ContactMessage.fromBackend(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> updateMessageRead({
    required String idToken,
    required String messageId,
    required bool isRead,
  }) async {
    final uri = Uri.parse('$kApiBaseUrl/api/contact/messages/$messageId');
    final response = await http
        .patch(
          uri,
          headers: {
            'Authorization': 'Bearer $idToken',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'is_read': isRead}),
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      final data = _decodeJson(response.bodyBytes);
      final msg = (data is Map) ? (data['error'] ?? data['detail']) : null;
      throw ContactException(
        msg is String ? msg : 'Failed to update message status.',
      );
    }
  }

  Future<void> deleteBackendMessage({
    required String idToken,
    required String messageId,
  }) async {
    final uri = Uri.parse('$kApiBaseUrl/api/contact/messages/$messageId');
    final response = await http
        .delete(
          uri,
          headers: {
            'Authorization': 'Bearer $idToken',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      final data = _decodeJson(response.bodyBytes);
      final msg = (data is Map) ? (data['error'] ?? data['detail']) : null;
      throw ContactException(
        msg is String ? msg : 'Failed to delete message.',
      );
    }
  }

  dynamic _decodeJson(List<int> bodyBytes) {
    try {
      return jsonDecode(utf8.decode(bodyBytes));
    } catch (_) {
      return null;
    }
  }
}
