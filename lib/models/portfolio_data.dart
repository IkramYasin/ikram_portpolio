String _asString(dynamic value, [String fallback = '']) {
  if (value is String) return value;
  if (value == null) return fallback;
  return value.toString();
}

String? _asNullableString(dynamic value) {
  if (value == null) return null;
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}

double _asUnitDouble(dynamic value, [double fallback = 0.5]) {
  if (value is num) {
    return value.toDouble().clamp(0.0, 1.0);
  }
  final parsed = double.tryParse(_asString(value));
  if (parsed == null) return fallback;
  return parsed.clamp(0.0, 1.0);
}

List<T> _asList<T>(dynamic value, T Function(Map<String, dynamic>) mapper) {
  if (value is! List) return <T>[];
  return value
      .whereType<Map>()
      .map((item) => mapper(Map<String, dynamic>.from(item)))
      .toList();
}

class PortfolioData {
  final About about;
  final List<Skill> skills;
  final List<Project> projects;
  final List<Training> training;
  final List<Certificate> certificates;
  final ContactInfo contactInfo;

  PortfolioData({
    required this.about,
    required this.skills,
    required this.projects,
    required this.training,
    required this.certificates,
    required this.contactInfo,
  });

  factory PortfolioData.empty() {
    return PortfolioData(
      about: About(name: '', profession: '', summary: ''),
      skills: [],
      projects: [],
      training: [],
      certificates: [],
      contactInfo: ContactInfo(
        email: '',
        githubUrl: '',
        linkedinUrl: '',
        cvUrl: '',
      ),
    );
  }

  factory PortfolioData.fromJson(Map<String, dynamic> json) {
    final aboutMap = json['about'] is Map
        ? Map<String, dynamic>.from(json['about'] as Map)
        : <String, dynamic>{};
    final contactMap = json['contactInfo'] is Map
        ? Map<String, dynamic>.from(json['contactInfo'] as Map)
        : <String, dynamic>{};

    return PortfolioData(
      about: About.fromJson(aboutMap),
      skills: _asList(json['skills'], Skill.fromJson),
      projects: _asList(json['projects'], Project.fromJson),
      training: _asList(json['training'], Training.fromJson),
      certificates: _asList(json['certificates'], Certificate.fromJson),
      contactInfo: ContactInfo.fromJson(contactMap),
    );
  }

  PortfolioData copyWith({
    About? about,
    List<Skill>? skills,
    List<Project>? projects,
    List<Training>? training,
    List<Certificate>? certificates,
    ContactInfo? contactInfo,
  }) {
    return PortfolioData(
      about: about ?? this.about.copyWith(),
      skills: skills ?? this.skills.map((s) => s.copyWith()).toList(),
      projects: projects ?? this.projects.map((p) => p.copyWith()).toList(),
      training: training ?? this.training.map((t) => t.copyWith()).toList(),
      certificates:
          certificates ?? this.certificates.map((c) => c.copyWith()).toList(),
      contactInfo: contactInfo ?? this.contactInfo.copyWith(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'about': about.toJson(),
      'skills': skills.map((i) => i.toJson()).toList(),
      'projects': projects.map((i) => i.toJson()).toList(),
      'training': training.map((i) => i.toJson()).toList(),
      'certificates': certificates.map((i) => i.toJson()).toList(),
      'contactInfo': contactInfo.toJson(),
    };
  }
}

class About {
  String name;
  String profession;
  String summary;

  About({required this.name, required this.profession, required this.summary});

  About copyWith({
    String? name,
    String? profession,
    String? summary,
  }) {
    return About(
      name: name ?? this.name,
      profession: profession ?? this.profession,
      summary: summary ?? this.summary,
    );
  }

  factory About.fromJson(Map<String, dynamic> json) {
    return About(
      name: _asString(json['name']),
      profession: _asString(json['profession']),
      summary: _asString(json['summary']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'profession': profession,
      'summary': summary,
    };
  }
}

class Skill {
  String name;
  double level;

  Skill({required this.name, required this.level});

  Skill copyWith({
    String? name,
    double? level,
  }) {
    return Skill(
      name: name ?? this.name,
      level: level ?? this.level,
    );
  }

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      name: _asString(json['name']),
      level: _asUnitDouble(json['level'], 0.5),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'level': level,
    };
  }
}

class Project {
  String name;
  String description;
  String url;
  List<String> tags;

  Project({
    required this.name,
    required this.description,
    required this.url,
    required this.tags,
  });

  Project copyWith({
    String? name,
    String? description,
    String? url,
    List<String>? tags,
  }) {
    return Project(
      name: name ?? this.name,
      description: description ?? this.description,
      url: url ?? this.url,
      tags: List<String>.from(tags ?? this.tags),
    );
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final parsedTags = rawTags is List
        ? rawTags
              .map((t) => _asString(t).trim())
              .where((t) => t.isNotEmpty)
              .toList()
        : <String>[];

    return Project(
      name: _asString(json['name']),
      description: _asString(json['description']),
      url: _asString(json['url']),
      tags: parsedTags,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'url': url,
      'tags': tags,
    };
  }
}

class Training {
  String name;
  String institution;
  String? year;

  Training({required this.name, required this.institution, this.year});

  Training copyWith({
    String? name,
    String? institution,
    String? year,
  }) {
    return Training(
      name: name ?? this.name,
      institution: institution ?? this.institution,
      year: year ?? this.year,
    );
  }

  factory Training.fromJson(Map<String, dynamic> json) {
    return Training(
      name: _asString(json['name']),
      institution: _asString(json['institution']),
      year: _asNullableString(json['year']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'institution': institution,
      'year': year,
    };
  }
}

class Certificate {
  String name;
  String institution;
  String? year;
  String url;

  Certificate({
    required this.name,
    required this.institution,
    this.year,
    required this.url,
  });

  Certificate copyWith({
    String? name,
    String? institution,
    String? year,
    String? url,
  }) {
    return Certificate(
      name: name ?? this.name,
      institution: institution ?? this.institution,
      year: year ?? this.year,
      url: url ?? this.url,
    );
  }

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      name: _asString(json['name']),
      institution: _asString(json['institution']),
      year: _asNullableString(json['year']),
      url: _asString(json['url']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'institution': institution,
      'year': year,
      'url': url,
    };
  }
}

class ContactInfo {
  String email;
  String githubUrl;
  String linkedinUrl;
  String? phone;
  String? location;
  String? availability;
  String? cvUrl;

  ContactInfo({
    required this.email,
    required this.githubUrl,
    required this.linkedinUrl,
    this.phone,
    this.location,
    this.availability,
    this.cvUrl,
  });

  ContactInfo copyWith({
    String? email,
    String? githubUrl,
    String? linkedinUrl,
    String? phone,
    String? location,
    String? availability,
    String? cvUrl,
    bool clearPhone = false,
    bool clearLocation = false,
    bool clearAvailability = false,
    bool clearCvUrl = false,
  }) {
    return ContactInfo(
      email: email ?? this.email,
      githubUrl: githubUrl ?? this.githubUrl,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      phone: clearPhone ? null : (phone ?? this.phone),
      location: clearLocation ? null : (location ?? this.location),
      availability: clearAvailability
          ? null
          : (availability ?? this.availability),
      cvUrl: clearCvUrl ? null : (cvUrl ?? this.cvUrl),
    );
  }

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      email: _asString(json['email']),
      githubUrl: _asString(json['githubUrl']),
      linkedinUrl: _asString(json['linkedinUrl']),
      phone: _asNullableString(json['phone']),
      location: _asNullableString(json['location']),
      availability: _asNullableString(json['availability']),
      cvUrl: _asNullableString(json['cvUrl']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'githubUrl': githubUrl,
      'linkedinUrl': linkedinUrl,
      'phone': phone,
      'location': location,
      'availability': availability,
      'cvUrl': cvUrl,
    };
  }
}

enum MessageSource { firestore, backend }

class ContactMessage {
  final String id;
  final String name;
  final String email;
  final String subject;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final MessageSource source;

  ContactMessage({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
    required this.createdAt,
    required this.isRead,
    this.source = MessageSource.firestore,
  });

  ContactMessage copyWith({bool? isRead}) {
    return ContactMessage(
      id: id,
      name: name,
      email: email,
      subject: subject,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      source: source,
    );
  }

  factory ContactMessage.fromFirestore(String id, Map<String, dynamic> json) {
    final rawDate = json['createdAt'];
    final parsedDate = rawDate is String
        ? (DateTime.tryParse(rawDate) ?? DateTime.now())
        : DateTime.now();
    return ContactMessage(
      id: id,
      name: _asString(json['name']),
      email: _asString(json['email']),
      subject: _asString(json['subject'], 'Portfolio Inquiry'),
      message: _asString(json['message']),
      createdAt: parsedDate,
      isRead: json['isRead'] == true,
      source: MessageSource.firestore,
    );
  }

  factory ContactMessage.fromBackend(Map<String, dynamic> json) {
    final rawDate = json['created_at'];
    final parsedDate = rawDate is String
        ? (DateTime.tryParse(rawDate) ?? DateTime.now())
        : DateTime.now();
    return ContactMessage(
      id: _asString(json['id']),
      name: _asString(json['name']),
      email: _asString(json['email']),
      subject: _asString(json['subject'], 'Portfolio Inquiry'),
      message: _asString(json['message']),
      createdAt: parsedDate,
      isRead: json['is_read'] == true,
      source: MessageSource.backend,
    );
  }
}
