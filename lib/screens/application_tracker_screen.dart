import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../models/application_model.dart';
import '../providers/application_provider.dart';
import '../providers/internship_provider.dart';

class ApplicationTrackerScreen extends ConsumerWidget {
  const ApplicationTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Tracker'),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width,
            maxWidth: (ApplicationStatus.values.length * 180).toDouble(),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: ApplicationStatus.values
                .map((status) => _buildKanbanColumn(context, ref, status))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildKanbanColumn(
      BuildContext context, WidgetRef ref, ApplicationStatus status) {
    final applications = ref.watch(applicationsProvider);
    final columnApps = applications.where((a) => a.status == status).toList();

    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.card.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Column header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      status.name.toUpperCase(),
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _statusColor(status),
                          ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${columnApps.length}',
                      style: TextStyle(
                        color: _statusColor(status),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Cards
            Expanded(
              child: DragTarget<String>(
                onAcceptWithDetails: (details) {
                  ref
                      .read(applicationsProvider.notifier)
                      .updateStatus(details.data, status);
                },
                builder: (context, candidateData, rejectedData) {
                  return Container(
                    color: candidateData.isNotEmpty
                        ? _statusColor(status).withValues(alpha: 0.08)
                        : Colors.transparent,
                    child: columnApps.isEmpty
                        ? Center(
                            child: Text(
                              'Drop here',
                              style: TextStyle(
                                color: AppColors.subtext.withValues(alpha: 0.5),
                                fontSize: 12,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(8),
                            itemCount: columnApps.length,
                            itemBuilder: (context, index) {
                              final app = columnApps[index];
                              return LongPressDraggable<String>(
                                data: app.id,
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: SizedBox(
                                    width: 200,
                                    child: _buildCard(ref, app, context),
                                  ),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.3,
                                  child: _buildCard(ref, app, context),
                                ),
                                child: _buildCard(ref, app, context),
                              );
                            },
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(WidgetRef ref, ApplicationModel app, BuildContext context) {
    final internshipsAsync = ref.watch(recommendedInternshipsProvider);
    final internships = internshipsAsync.value ?? [];
    final internship =
        internships.where((i) => i.id == app.internshipId).firstOrNull;

    if (internship == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.card,
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              internship.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              internship.company,
              style:
                  const TextStyle(color: AppColors.subtext, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.star, size: 12, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  '${internship.matchScore}% match',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.saved:
        return Colors.blue;
      case ApplicationStatus.applied:
        return Colors.orange;
      case ApplicationStatus.interviewing:
        return Colors.purple;
      case ApplicationStatus.offered:
        return Colors.green;
      case ApplicationStatus.rejected:
        return Colors.red;
    }
  }
}
