import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';
import '../providers/internship_provider.dart';
import '../widgets/internship_card.dart';

class InternshipDiscoveryScreen extends ConsumerWidget {
  const InternshipDiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final internshipsAsync = ref.watch(recommendedInternshipsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Internships'),
      ),
      body: internshipsAsync.when(
        data: (internships) {
          if (internships.isEmpty) {
            return const Center(
              child: Text(
                'No internships found.\nPlease upload a resume first.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.subtext, fontSize: 16),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: internships.length,
            itemBuilder: (context, index) {
              final internship = internships[index];
              return InternshipCard(
                internship: internship,
                onTap: () {
                  // View Details
                },
              );
            },
          );
        },
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          itemBuilder: (context, index) {
            return Shimmer.fromColors(
              baseColor: AppColors.card,
              highlightColor: AppColors.card.withValues(alpha: 0.5),
              child: Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: AppColors.card,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(width: 150, height: 24, color: Colors.white),
                          Container(width: 80, height: 24, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(width: 200, height: 16, color: Colors.white),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(width: 60, height: 20, color: Colors.white),
                          const SizedBox(width: 8),
                          Container(width: 80, height: 20, color: Colors.white),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(width: double.infinity, height: 48, color: Colors.white),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Error: $err', style: const TextStyle(color: AppColors.danger)),
          ),
        ),
      ),
    );
  }
}
