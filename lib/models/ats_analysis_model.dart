class ATSAnalysisModel {
  final int overallScore;
  final int atsScore;
  final int technicalScore;
  final int projectsScore;
  final int experienceScore;
  final int educationScore;

  final List<String> matchingSkills;
  final List<String> partiallyMatchedSkills;
  final List<String> missingSkills;
  final List<String> missingKeywords;

  final List<ImprovementSuggestion> improvementSuggestions;

  final String readinessClassification;
  final bool applyImmediately;
  final String chancesOfShortlisting;
  final List<String> resumeStrengths;
  final List<String> resumeWeaknesses;
  final List<String> top5Improvements;

  final OptimizedResume optimizedResume;
  final SkillGapRoadmap skillGapRoadmap;
  final FinalRecommendation finalRecommendation;

  ATSAnalysisModel({
    required this.overallScore,
    required this.atsScore,
    required this.technicalScore,
    required this.projectsScore,
    required this.experienceScore,
    required this.educationScore,
    required this.matchingSkills,
    required this.partiallyMatchedSkills,
    required this.missingSkills,
    required this.missingKeywords,
    required this.improvementSuggestions,
    required this.readinessClassification,
    required this.applyImmediately,
    required this.chancesOfShortlisting,
    required this.resumeStrengths,
    required this.resumeWeaknesses,
    required this.top5Improvements,
    required this.optimizedResume,
    required this.skillGapRoadmap,
    required this.finalRecommendation,
  });

  factory ATSAnalysisModel.fromJson(Map<String, dynamic> json) {
    return ATSAnalysisModel(
      overallScore: json['overallScore'] as int? ?? 0,
      atsScore: json['atsScore'] as int? ?? 0,
      technicalScore: json['technicalScore'] as int? ?? 0,
      projectsScore: json['projectsScore'] as int? ?? 0,
      experienceScore: json['experienceScore'] as int? ?? 0,
      educationScore: json['educationScore'] as int? ?? 0,
      
      matchingSkills: List<String>.from(json['matchingSkills'] ?? []),
      partiallyMatchedSkills: List<String>.from(json['partiallyMatchedSkills'] ?? []),
      missingSkills: List<String>.from(json['missingSkills'] ?? []),
      missingKeywords: List<String>.from(json['missingKeywords'] ?? []),
      
      improvementSuggestions: (json['improvementSuggestions'] as List? ?? [])
          .map((e) => ImprovementSuggestion.fromJson(e))
          .toList(),
          
      readinessClassification: json['readinessClassification'] as String? ?? '',
      applyImmediately: json['applyImmediately'] as bool? ?? false,
      chancesOfShortlisting: json['chancesOfShortlisting'] as String? ?? '',
      resumeStrengths: List<String>.from(json['resumeStrengths'] ?? []),
      resumeWeaknesses: List<String>.from(json['resumeWeaknesses'] ?? []),
      top5Improvements: List<String>.from(json['top5Improvements'] ?? []),
      
      optimizedResume: OptimizedResume.fromJson(json['optimizedResume'] ?? {}),
      skillGapRoadmap: SkillGapRoadmap.fromJson(json['skillGapRoadmap'] ?? {}),
      finalRecommendation: FinalRecommendation.fromJson(json['finalRecommendation'] ?? {}),
    );
  }
}

class ImprovementSuggestion {
  final String missingRequirement;
  final String whyImportant;
  final String resumeContent;
  final String projectIdea;
  final String learningResource;

  ImprovementSuggestion({
    required this.missingRequirement,
    required this.whyImportant,
    required this.resumeContent,
    required this.projectIdea,
    required this.learningResource,
  });

  factory ImprovementSuggestion.fromJson(Map<String, dynamic> json) {
    return ImprovementSuggestion(
      missingRequirement: json['missingRequirement'] as String? ?? '',
      whyImportant: json['whyImportant'] as String? ?? '',
      resumeContent: json['resumeContent'] as String? ?? '',
      projectIdea: json['projectIdea'] as String? ?? '',
      learningResource: json['learningResource'] as String? ?? '',
    );
  }
}

class OptimizedResume {
  final String professionalSummary;
  final List<String> skillsSection;
  final List<String> projectTitles;
  final List<String> projectDescriptions;

  OptimizedResume({
    required this.professionalSummary,
    required this.skillsSection,
    required this.projectTitles,
    required this.projectDescriptions,
  });

  factory OptimizedResume.fromJson(Map<String, dynamic> json) {
    return OptimizedResume(
      professionalSummary: json['professionalSummary'] as String? ?? '',
      skillsSection: List<String>.from(json['skillsSection'] ?? []),
      projectTitles: List<String>.from(json['projectTitles'] ?? []),
      projectDescriptions: List<String>.from(json['projectDescriptions'] ?? []),
    );
  }
}

class SkillGapRoadmap {
  final List<RoadmapItem> immediate;
  final List<RoadmapItem> shortTerm;
  final List<RoadmapItem> mediumTerm;

  SkillGapRoadmap({
    required this.immediate,
    required this.shortTerm,
    required this.mediumTerm,
  });

  factory SkillGapRoadmap.fromJson(Map<String, dynamic> json) {
    return SkillGapRoadmap(
      immediate: (json['immediate'] as List? ?? []).map((e) => RoadmapItem.fromJson(e)).toList(),
      shortTerm: (json['shortTerm'] as List? ?? []).map((e) => RoadmapItem.fromJson(e)).toList(),
      mediumTerm: (json['mediumTerm'] as List? ?? []).map((e) => RoadmapItem.fromJson(e)).toList(),
    );
  }
}

class RoadmapItem {
  final String action;
  final int pointsGained;

  RoadmapItem({required this.action, required this.pointsGained});

  factory RoadmapItem.fromJson(Map<String, dynamic> json) {
    return RoadmapItem(
      action: json['action'] as String? ?? '',
      pointsGained: json['pointsGained'] as int? ?? 0,
    );
  }
}

class FinalRecommendation {
  final int currentScore;
  final int potentialScore;
  final int missingSkillsCount;
  final int missingKeywordsCount;
  final List<String> bestNextActions;

  FinalRecommendation({
    required this.currentScore,
    required this.potentialScore,
    required this.missingSkillsCount,
    required this.missingKeywordsCount,
    required this.bestNextActions,
  });

  factory FinalRecommendation.fromJson(Map<String, dynamic> json) {
    return FinalRecommendation(
      currentScore: json['currentScore'] as int? ?? 0,
      potentialScore: json['potentialScore'] as int? ?? 0,
      missingSkillsCount: json['missingSkillsCount'] as int? ?? 0,
      missingKeywordsCount: json['missingKeywordsCount'] as int? ?? 0,
      bestNextActions: List<String>.from(json['bestNextActions'] ?? []),
    );
  }
}
