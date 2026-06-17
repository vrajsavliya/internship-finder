import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/internship_model.dart';
import '../models/ats_analysis_model.dart';
import '../providers/internship_provider.dart';
import '../services/grok_service.dart';
import '../theme/app_colors.dart';

final atsAnalysisProvider = FutureProvider.family<ATSAnalysisModel, InternshipModel>((ref, internship) async {
  final resume = ref.read(resumeProvider);
  if (resume == null) throw Exception("No resume profile found.");
  final grokService = ref.read(grokServiceProvider);
  return await grokService.generateDetailedATSAnalysis(resume, internship);
});

class AtsAnalysisScreen extends ConsumerWidget {
  final InternshipModel internship;

  const AtsAnalysisScreen({super.key, required this.internship});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisAsync = ref.watch(atsAnalysisProvider(internship));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deep ATS Analysis'),
      ),
      body: analysisAsync.when(
        data: (analysis) => _buildReport(context, analysis),
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Running Deep ATS Analysis...',
                style: TextStyle(color: AppColors.subtext),
              ),
            ],
          ),
        ),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error analyzing resume:\\n\$err',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReport(BuildContext context, ATSAnalysisModel analysis) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHeader(context, analysis),
        const SizedBox(height: 24),
        _buildScoreBreakdown(context, analysis),
        const SizedBox(height: 24),
        _buildReadiness(context, analysis),
        const SizedBox(height: 24),
        _buildSkillsAnalysis(context, analysis),
        const SizedBox(height: 24),
        if (analysis.improvementSuggestions.isNotEmpty) ...[
          _buildImprovementSuggestions(context, analysis),
          const SizedBox(height: 24),
        ],
        _buildOptimizedResume(context, analysis),
        const SizedBox(height: 24),
        _buildRoadmap(context, analysis),
        const SizedBox(height: 24),
        _buildRecommendation(context, analysis),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, ATSAnalysisModel analysis) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            'Overall Match Score',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '\${analysis.overallScore}%',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            analysis.readinessClassification,
            style: TextStyle(
              color: analysis.overallScore >= 75 ? AppColors.success : AppColors.warning,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBreakdown(BuildContext context, ATSAnalysisModel analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Score Breakdown'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _scoreCard('ATS', analysis.atsScore),
            _scoreCard('Technical', analysis.technicalScore),
            _scoreCard('Projects', analysis.projectsScore),
            _scoreCard('Experience', analysis.experienceScore),
            _scoreCard('Education', analysis.educationScore),
          ],
        ),
      ],
    );
  }

  Widget _scoreCard(String title, int score) {
    Color color = score >= 80 ? AppColors.success : (score >= 60 ? AppColors.warning : Colors.red);
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(
            '\$score%',
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: AppColors.subtext),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReadiness(BuildContext context, ATSAnalysisModel analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Internship Readiness'),
        const SizedBox(height: 12),
        Card(
          color: AppColors.card,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flash_on, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Apply Immediately? \${analysis.applyImmediately ? "Yes" : "No"}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Chances: \${analysis.chancesOfShortlisting}'),
                const Divider(height: 24),
                const Text('Strengths:', style: TextStyle(fontWeight: FontWeight.w600)),
                ...analysis.resumeStrengths.map((s) => Text('• \$s', style: const TextStyle(color: AppColors.success))),
                const SizedBox(height: 8),
                const Text('Weaknesses:', style: TextStyle(fontWeight: FontWeight.w600)),
                ...analysis.resumeWeaknesses.map((s) => Text('• \$s', style: const TextStyle(color: Colors.redAccent))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkillsAnalysis(BuildContext context, ATSAnalysisModel analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Skills Match Analysis'),
        const SizedBox(height: 12),
        if (analysis.matchingSkills.isNotEmpty) ...[
          const Text('✅ Matching', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.success)),
          Wrap(
            spacing: 8,
            children: analysis.matchingSkills.map((s) => Chip(label: Text(s), backgroundColor: AppColors.success.withValues(alpha: 0.1))).toList(),
          ),
          const SizedBox(height: 12),
        ],
        if (analysis.missingSkills.isNotEmpty) ...[
          const Text('❌ Missing Skills', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.redAccent)),
          Wrap(
            spacing: 8,
            children: analysis.missingSkills.map((s) => Chip(label: Text(s), backgroundColor: Colors.redAccent.withValues(alpha: 0.1))).toList(),
          ),
          const SizedBox(height: 12),
        ],
        if (analysis.missingKeywords.isNotEmpty) ...[
          const Text('⚠️ Missing ATS Keywords', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.warning)),
          Wrap(
            spacing: 8,
            children: analysis.missingKeywords.map((s) => Chip(label: Text(s), backgroundColor: AppColors.warning.withValues(alpha: 0.1))).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildImprovementSuggestions(BuildContext context, ATSAnalysisModel analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Actionable Improvements'),
        const SizedBox(height: 12),
        ...analysis.improvementSuggestions.map((s) => Card(
              color: AppColors.card,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Missing: \${s.missingRequirement}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('Why Important: \${s.whyImportant}', style: const TextStyle(color: AppColors.subtext)),
                    const Divider(height: 24),
                    const Text('Suggested Project:', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(s.projectIdea, style: const TextStyle(color: AppColors.primary)),
                    const SizedBox(height: 8),
                    const Text('Add to Resume:', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('"\${s.resumeContent}"', style: const TextStyle(fontStyle: FontStyle.italic)),
                    const SizedBox(height: 8),
                    if (s.learningResource.isNotEmpty)
                      Text('Learn: \${s.learningResource}', style: const TextStyle(color: Colors.blue)),
                  ],
                ),
              ),
            ))
      ],
    );
  }

  Widget _buildOptimizedResume(BuildContext context, ATSAnalysisModel analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, '✨ AI Optimized Resume'),
        const SizedBox(height: 12),
        Card(
          color: AppColors.card,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Summary', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 4),
                Text(analysis.optimizedResume.professionalSummary, style: const TextStyle(fontStyle: FontStyle.italic)),
                const Divider(height: 24),
                
                const Text('Skills Section', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: analysis.optimizedResume.skillsSection.map((s) => Chip(
                    label: Text(s, style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                  )).toList(),
                ),
                const Divider(height: 24),

                const Text('Projects', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 4),
                for (int i = 0; i < analysis.optimizedResume.projectTitles.length; i++) ...[
                  Text(analysis.optimizedResume.projectTitles[i], style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (i < analysis.optimizedResume.projectDescriptions.length)
                    Text('• \${analysis.optimizedResume.projectDescriptions[i]}', style: const TextStyle(fontSize: 12, color: AppColors.subtext)),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoadmap(BuildContext context, ATSAnalysisModel analysis) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Skill Gap Roadmap'),
        const SizedBox(height: 12),
        Card(
          color: AppColors.card,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _roadmapSection('Immediate (1 Day)', analysis.skillGapRoadmap.immediate),
                const SizedBox(height: 12),
                _roadmapSection('Short Term (1 Week)', analysis.skillGapRoadmap.shortTerm),
                const SizedBox(height: 12),
                _roadmapSection('Medium Term (1 Month)', analysis.skillGapRoadmap.mediumTerm),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _roadmapSection(String title, List<RoadmapItem> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 4),
        ...items.map((i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.arrow_right, size: 16, color: AppColors.subtext),
                  Expanded(child: Text(i.action)),
                  Text('+\${i.pointsGained} pts', style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildRecommendation(BuildContext context, ATSAnalysisModel analysis) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Final Recommendation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          Text('Potential Score after improvements: \${analysis.finalRecommendation.potentialScore}%', 
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.success)),
          const SizedBox(height: 12),
          const Text('Best Next Actions:'),
          ...analysis.finalRecommendation.bestNextActions.map((a) => Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                Expanded(child: Text(a)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}
