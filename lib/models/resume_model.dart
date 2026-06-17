class ResumeModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final List<String> education;
  final List<String> skills;
  final List<String> projects;
  final List<String> certifications;
  final List<String> experience;
  final List<String> preferredRoles;
  final List<String> technologies;
  final String github;
  final String linkedin;

  ResumeModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.education,
    required this.skills,
    required this.projects,
    required this.certifications,
    required this.experience,
    required this.preferredRoles,
    required this.technologies,
    required this.github,
    required this.linkedin,
  });

  factory ResumeModel.fromJson(Map<String, dynamic> json) {
    return ResumeModel(
      uid: json['uid'] as String? ?? '',
      name: _safeString(json['name']),
      email: _safeString(json['email']),
      phone: _safeString(json['phone']),
      education: _safeStringList(json['education']),
      skills: _safeStringList(json['skills']),
      projects: _safeStringList(json['projects']),
      certifications: _safeStringList(json['certifications']),
      experience: _safeStringList(json['experience']),
      preferredRoles: _safeStringList(json['preferredRoles']),
      technologies: _safeStringList(json['technologies']),
      github: _safeString(json['github']),
      linkedin: _safeString(json['linkedin']),
    );
  }

  /// Safely convert any value to a String (handles null, String, Map, etc.)
  static String _safeString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  /// Safely convert a list that may contain Strings, Maps, or nulls to a `List` of `String`.
  /// Map items are serialized as "key: value" pairs for readability.
  static List<String> _safeStringList(dynamic value) {
    if (value == null) return [];
    if (value is! List) return [];
    return value.map((item) {
      if (item == null) return '';
      if (item is String) return item;
      if (item is Map) {
        // Convert map to "key: value, key: value" readable string
        return item.entries
            .where((e) => e.value != null && e.value.toString().isNotEmpty)
            .map((e) => '${e.key}: ${e.value}')
            .join(', ');
      }
      return item.toString();
    }).where((s) => s.isNotEmpty).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'education': education,
      'skills': skills,
      'projects': projects,
      'certifications': certifications,
      'experience': experience,
      'preferredRoles': preferredRoles,
      'technologies': technologies,
      'github': github,
      'linkedin': linkedin,
    };
  }
}
