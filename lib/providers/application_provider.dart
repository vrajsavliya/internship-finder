import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/application_model.dart';

class ApplicationNotifier extends Notifier<List<ApplicationModel>> {
  @override
  List<ApplicationModel> build() => [];

  void addApplication(ApplicationModel app) {
    if (!state.any((existing) => existing.internshipId == app.internshipId)) {
      state = [...state, app];
    }
  }

  void updateStatus(String id, ApplicationStatus status) {
    state = [
      for (final app in state)
        if (app.id == id)
          ApplicationModel(
            id: app.id,
            internshipId: app.internshipId,
            userId: app.userId,
            status: status,
            appliedAt: app.appliedAt,
          )
        else
          app
    ];
  }
}

final applicationsProvider = NotifierProvider<ApplicationNotifier, List<ApplicationModel>>(() {
  return ApplicationNotifier();
});
