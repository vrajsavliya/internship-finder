import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../models/internship_model.dart';
import '../models/application_model.dart';
import '../providers/application_provider.dart';
import '../screens/ats_analysis_screen.dart';
import 'match_score_widget.dart';

class InternshipCard extends ConsumerWidget {
  final InternshipModel internship;
  final VoidCallback? onTap;

  const InternshipCard({super.key, required this.internship, this.onTap});

  Future<void> _launchUrl(BuildContext context, String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No apply link available for this internship.')),
      );
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid URL: $url')),
      );
      return;
    }
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open: $url')),
        );
      }
    }
  }

  void _showDetails(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(internship: internship, ref: ref),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppColors.card,
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + Score Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    internship.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                MatchScoreWidget(score: internship.matchScore),
              ],
            ),
            const SizedBox(height: 6),

            // Company & Location — fixed interpolation
            Row(
              children: [
                const Icon(Icons.business_outlined, size: 14, color: AppColors.subtext),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    internship.company,
                    style: const TextStyle(color: AppColors.subtext, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text('•', style: TextStyle(color: AppColors.subtext)),
                ),
                const Icon(Icons.location_on_outlined, size: 14, color: AppColors.subtext),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    internship.location,
                    style: const TextStyle(color: AppColors.subtext, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Badges row
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (internship.remote) _buildBadge('Remote', Icons.wifi, AppColors.primary),
                if (internship.stipend.isNotEmpty)
                  _buildBadge(internship.stipend, Icons.payments_outlined, Colors.green),
                if (internship.deadline.isNotEmpty)
                  _buildBadge(internship.deadline, Icons.calendar_today_outlined, Colors.orange),
              ],
            ),
            const SizedBox(height: 16),

            // Skills chips (first 4)
            if (internship.skillsRequired.isNotEmpty) ...[
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: internship.skillsRequired
                    .take(4)
                    .map((s) => Chip(
                          label: Text(s, style: const TextStyle(fontSize: 11)),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppColors.background,
                          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Action buttons — Save | Apply Now | View Details
            Row(
              children: [
                // Save
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.bookmark_border, size: 16),
                    label: const Text('Save'),
                    onPressed: () {
                      final newApp = ApplicationModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        internshipId: internship.id,
                        userId: 'guest_user',
                        status: ApplicationStatus.saved,
                        appliedAt: DateTime.now(),
                      );
                      ref.read(applicationsProvider.notifier).addApplication(newApp);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saved to Tracker!')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),

                // Apply Now — opens URL
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Apply'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _launchUrl(context, internship.applyUrl),
                  ),
                ),
                const SizedBox(width: 8),

                // View Details — opens bottom sheet
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.info_outline, size: 16),
                    label: const Text('Details'),
                    onPressed: () => _showDetails(context, ref),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ── Detail Bottom Sheet ──────────────────────────────────────────────────────

class _DetailSheet extends StatelessWidget {
  final InternshipModel internship;
  final WidgetRef ref;

  const _DetailSheet({required this.internship, required this.ref});

  Future<void> _launchUrl(BuildContext context, String url) async {
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            const SizedBox(height: 12),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.subtext.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  // Title + score
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          internship.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      MatchScoreWidget(score: internship.matchScore),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Company & location
                  Row(children: [
                    const Icon(Icons.business_outlined, size: 16, color: AppColors.subtext),
                    const SizedBox(width: 6),
                    Text(internship.company, style: const TextStyle(color: AppColors.subtext, fontSize: 14)),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('•', style: TextStyle(color: AppColors.subtext))),
                    const Icon(Icons.location_on_outlined, size: 16, color: AppColors.subtext),
                    const SizedBox(width: 4),
                    Expanded(child: Text(internship.location, style: const TextStyle(color: AppColors.subtext, fontSize: 14), overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 20),

                  // AI Match Reason
                  if (internship.reason.isNotEmpty) ...[
                    _sectionTitle(context, '🤖 AI Match Reason'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                      ),
                      child: Text(internship.reason, style: const TextStyle(fontSize: 14, height: 1.5)),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Skills Required
                  if (internship.skillsRequired.isNotEmpty) ...[
                    _sectionTitle(context, '🛠 Skills Required'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8, runSpacing: 6,
                      children: internship.skillsRequired
                          .map((s) => Chip(
                                label: Text(s, style: const TextStyle(fontSize: 12)),
                                backgroundColor: AppColors.card,
                                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Missing Skills
                  if (internship.missingSkills.isNotEmpty) ...[
                    _sectionTitle(context, '⚠️ Skills You\'re Missing'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8, runSpacing: 6,
                      children: internship.missingSkills
                          .map((s) => Chip(
                                label: Text(s, style: const TextStyle(fontSize: 12, color: Colors.orange)),
                                backgroundColor: Colors.orange.withValues(alpha: 0.1),
                                side: BorderSide(color: Colors.orange.withValues(alpha: 0.3)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 28),
                  ],

                  // CTA buttons
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.analytics_outlined),
                      label: const Text('Deep ATS Analysis (AI)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        // Close bottom sheet
                        Navigator.pop(context);
                        // Navigate to full screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AtsAnalysisScreen(internship: internship),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Apply Now'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _launchUrl(context, internship.applyUrl),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.bookmark_border),
                      label: const Text('Save to Tracker'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        final newApp = ApplicationModel(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          internshipId: internship.id,
                          userId: 'guest_user',
                          status: ApplicationStatus.saved,
                          appliedAt: DateTime.now(),
                        );
                        ref.read(applicationsProvider.notifier).addApplication(newApp);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Saved to Tracker!')),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}
