import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/internship_model.dart';
import '../models/resume_model.dart';
import '../services/tavily_service.dart';
import '../services/grok_service.dart';

class ResumeNotifier extends Notifier<ResumeModel?> {
  @override
  ResumeModel? build() => null;

  void setResume(ResumeModel resume) {
    state = resume;
  }
}

final resumeProvider = NotifierProvider<ResumeNotifier, ResumeModel?>(() {
  return ResumeNotifier();
});

final recommendedInternshipsProvider = FutureProvider<List<InternshipModel>>((ref) async {
  final resume = ref.watch(resumeProvider);
  if (resume == null) return [];

  final tavilyService = ref.read(tavilyServiceProvider);
  final grokService = ref.read(grokServiceProvider);

  // Step 1: Build queries from resume preferred roles + skills
  List<String> queries = resume.preferredRoles
      .take(3)
      .map((role) => '$role internship')
      .toList();

  if (queries.isEmpty && resume.skills.isNotEmpty) {
    final topSkills = resume.skills.take(2).join(' ');
    queries = ['$topSkills internship', 'software engineering internship'];
  }
  if (queries.isEmpty) {
    queries = ['software engineering internship 2025', 'AI ML internship 2025'];
  }

  debugPrint('[Pipeline] Searching Tavily with queries: $queries');

  // Step 2: Fetch raw snippets from Tavily
  final rawResults = await tavilyService.searchRaw(queries);
  debugPrint('[Pipeline] Got ${rawResults.length} raw results from Tavily');

  if (rawResults.isEmpty) return [];

  // Step 3: Heuristic baseline parse (instant, no API call)
  List<InternshipModel> internships = tavilyService.parseRawResults(rawResults);

  // Step 4: Groq batch enrichment — extract real company/location/stipend/skills
  // Process in chunks of 8 to avoid token limits
  const chunkSize = 8;
  for (int start = 0; start < rawResults.length; start += chunkSize) {
    final chunk = rawResults.sublist(
      start,
      (start + chunkSize).clamp(0, rawResults.length),
    );
    final enriched = await grokService.batchEnrichInternships(chunk);

    for (int j = 0; j < enriched.length && (start + j) < internships.length; j++) {
      final data = enriched[j];
      final base = internships[start + j];
      internships[start + j] = InternshipModel(
        id: base.id,
        title: (data['title'] as String?)?.isNotEmpty == true
            ? data['title'] as String
            : base.title,
        company: (data['company'] as String?)?.isNotEmpty == true
            ? data['company'] as String
            : base.company,
        location: (data['location'] as String?)?.isNotEmpty == true
            ? data['location'] as String
            : base.location,
        remote: data['remote'] as bool? ?? base.remote,
        stipend: (data['stipend'] as String?)?.isNotEmpty == true
            ? data['stipend'] as String
            : base.stipend,
        skillsRequired: (data['skillsRequired'] as List?)
                ?.cast<String>()
                .isNotEmpty == true
            ? List<String>.from(data['skillsRequired'] as List)
            : base.skillsRequired,
        applyUrl: base.applyUrl,
        deadline: (data['deadline'] as String?)?.isNotEmpty == true
            ? data['deadline'] as String
            : base.deadline,
        matchScore: 0,
        reason: '',
        missingSkills: [],
      );
    }
  }

  // Step 4b: Final dedup after enrichment (Groq may have normalized titles)
  {
    final Set<String> seen = {};
    internships = internships.where((i) {
      final key = '${i.title.toLowerCase().trim()}|${i.company.toLowerCase().trim()}';
      if (seen.contains(key)) {
        debugPrint('[Pipeline] Post-enrichment dedup: removing "${i.title}" @ "${i.company}"');
        return false;
      }
      seen.add(key);
      return true;
    }).toList();
  }

  debugPrint('[Pipeline] Batch enrichment done. Scoring ${internships.length} internships...');

  // Step 5: Score each internship against resume with Groq
  for (var i = 0; i < internships.length; i++) {
    try {
      final scoreData = await grokService.scoreInternship(resume, internships[i]);
      internships[i] = InternshipModel(
        id: internships[i].id,
        title: internships[i].title,
        company: internships[i].company,
        location: internships[i].location,
        remote: internships[i].remote,
        stipend: internships[i].stipend,
        skillsRequired: internships[i].skillsRequired,
        applyUrl: internships[i].applyUrl,
        deadline: internships[i].deadline,
        matchScore: (scoreData['matchScore'] as num?)?.toInt() ?? 0,
        reason: scoreData['reason'] as String? ?? '',
        missingSkills: List<String>.from(scoreData['missingSkills'] ?? []),
      );
    } catch (e) {
      debugPrint('[Pipeline] Scoring failed for "${internships[i].title}": $e');
    }
  }

  // Step 6: Sort by match score descending
  internships.sort((a, b) => b.matchScore.compareTo(a.matchScore));

  debugPrint('[Pipeline] Final: ${internships.length} internships, top score: ${internships.isNotEmpty ? internships.first.matchScore : 0}');

  return internships;
});
