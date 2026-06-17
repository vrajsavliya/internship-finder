enum ApplicationStatus { saved, applied, interviewing, offered, rejected }

class ApplicationModel {
  final String id;
  final String internshipId;
  final String userId;
  final ApplicationStatus status;
  final DateTime appliedAt;

  ApplicationModel({
    required this.id,
    required this.internshipId,
    required this.userId,
    required this.status,
    required this.appliedAt,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'] as String? ?? '',
      internshipId: json['internshipId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      status: ApplicationStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'saved'),
        orElse: () => ApplicationStatus.saved,
      ),
      appliedAt: json['appliedAt'] != null
          ? DateTime.parse(json['appliedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'internshipId': internshipId,
      'userId': userId,
      'status': status.name,
      'appliedAt': appliedAt.toIso8601String(),
    };
  }
}
