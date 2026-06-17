class InternshipModel {
  final String id;
  final String title;
  final String company;
  final String location;
  final bool remote;
  final String stipend;
  final List<String> skillsRequired;
  final String applyUrl;
  final String deadline;
  final int matchScore;
  final String reason;
  final List<String> missingSkills;

  InternshipModel({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.remote,
    required this.stipend,
    required this.skillsRequired,
    required this.applyUrl,
    required this.deadline,
    required this.matchScore,
    required this.reason,
    required this.missingSkills,
  });

  factory InternshipModel.fromJson(Map<String, dynamic> json) {
    return InternshipModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      company: json['company'] as String? ?? '',
      location: json['location'] as String? ?? '',
      remote: json['remote'] as bool? ?? false,
      stipend: json['stipend'] as String? ?? '',
      skillsRequired: List<String>.from(json['skillsRequired'] ?? []),
      applyUrl: json['applyUrl'] as String? ?? '',
      deadline: json['deadline'] as String? ?? '',
      matchScore: json['matchScore'] as int? ?? 0,
      reason: json['reason'] as String? ?? '',
      missingSkills: List<String>.from(json['missingSkills'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'company': company,
      'location': location,
      'remote': remote,
      'stipend': stipend,
      'skillsRequired': skillsRequired,
      'applyUrl': applyUrl,
      'deadline': deadline,
      'matchScore': matchScore,
      'reason': reason,
      'missingSkills': missingSkills,
    };
  }
}
