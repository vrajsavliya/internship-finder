import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../models/resume_model.dart';
import '../models/internship_model.dart';
import '../models/ats_analysis_model.dart';

final grokServiceProvider = Provider((ref) => GrokService());

class GrokService {
  final Dio _dio = Dio();
  
  String get _apiKey {
    try {
      final key = dotenv.env['GROK_API_KEY'] ?? '';
      if (key.isEmpty) throw Exception('GROK_API_KEY is missing in .env file');
      return key;
    } catch (e) {
      throw Exception('API key error: $e');
    }
  }

  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.3-70b-versatile';

  // Truncate text to avoid hitting token limits (400 errors)
  static const int _maxChars = 8000;

  Future<ResumeModel> analyzeResume(String rawText, String uid) async {
    final truncated = rawText.length > _maxChars
        ? rawText.substring(0, _maxChars)
        : rawText;

    final prompt = '''
Analyze this resume and return ONLY valid JSON with no markdown, no explanation.
Extract exactly this structure:
{
  "name": "",
  "email": "",
  "phone": "",
  "education": [],
  "skills": [],
  "projects": [],
  "certifications": [],
  "experience": [],
  "preferredRoles": [],
  "technologies": [],
  "github": "",
  "linkedin": ""
}
Resume Text:
$truncated
''';

    try {
      final response = await _dio.post(
        _baseUrl,
        options: Options(
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {'role': 'system', 'content': 'You are a JSON-only API. Return valid JSON only, no markdown, no backticks.'},
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.1,
        },
      );

      String content = response.data['choices'][0]['message']['content'];
      content = content.replaceAll('```json', '').replaceAll('```', '').trim();
      final Map<String, dynamic> json = jsonDecode(content);
      json['uid'] = uid;
      return ResumeModel.fromJson(json);
    } on DioException catch (e) {
      final body = e.response?.data?.toString() ?? 'no response body';
      throw Exception('Grok API error ${e.response?.statusCode}: $body');
    } catch (e) {
      throw Exception('Failed to analyze resume via Grok: $e');
    }
  }

  Future<Map<String, dynamic>> scoreInternship(ResumeModel resume, InternshipModel internship) async {
    final skills = resume.skills.take(20).join(', ');
    final tech = resume.technologies.take(15).join(', ');
    final exp = resume.experience.take(3).join(' | ');

    final prompt = '''
Score this internship match. Return ONLY valid JSON, no markdown.
Resume Skills: $skills
Resume Technologies: $tech
Resume Experience: $exp
Internship Title: ${internship.title}
Internship Required Skills: ${internship.skillsRequired.join(', ')}

Return exactly:
{"matchScore": 85, "reason": "...", "missingSkills": [...]}
''';

    try {
      final response = await _dio.post(
        _baseUrl,
        options: Options(
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {'role': 'system', 'content': 'You are a JSON-only API. Return valid JSON only, no markdown, no backticks.'},
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.2,
        },
      );

      String content = response.data['choices'][0]['message']['content'];
      content = content.replaceAll('```json', '').replaceAll('```', '').trim();
      return jsonDecode(content);
    } on DioException catch (e) {
      final body = e.response?.data?.toString() ?? 'no response body';
      throw Exception('Grok score error ${e.response?.statusCode}: $body');
    } catch (e) {
      throw Exception('Failed to score internship via Grok: $e');
    }
  }

  Future<ATSAnalysisModel> generateDetailedATSAnalysis(ResumeModel resume, InternshipModel internship) async {
    final resumeText = '''
Skills: ${resume.skills.join(', ')}
Technologies: ${resume.technologies.join(', ')}
Experience: ${resume.experience.join('\\n')}
Projects: ${resume.projects.join('\\n')}
Education: ${resume.education.join('\\n')}
''';

    final prompt = '''
You are an expert ATS system, recruiter, resume reviewer, and internship career advisor.
Your task is to compare a student's resume against a specific internship posting and generate a detailed compatibility analysis.

Internship Title: ${internship.title}
Company: ${internship.company}
Required Skills: ${internship.skillsRequired.join(', ')}

Resume Information:
$resumeText

Return ONLY a valid JSON object exactly matching this structure (no markdown, no backticks):
{
  "overallScore": 85,
  "atsScore": 80,
  "technicalScore": 90,
  "projectsScore": 85,
  "experienceScore": 70,
  "educationScore": 100,
  "matchingSkills": ["..."],
  "partiallyMatchedSkills": ["..."],
  "missingSkills": ["..."],
  "missingKeywords": ["..."],
  "improvementSuggestions": [
    {
      "missingRequirement": "React",
      "whyImportant": "Frontend required",
      "resumeContent": "Developed ...",
      "projectIdea": "AI Resume Analyzer",
      "learningResource": "React docs"
    }
  ],
  "readinessClassification": "Strong Match",
  "applyImmediately": true,
  "chancesOfShortlisting": "High",
  "resumeStrengths": ["..."],
  "resumeWeaknesses": ["..."],
  "top5Improvements": ["..."],
  "optimizedResume": {
    "professionalSummary": "...",
    "skillsSection": ["..."],
    "projectTitles": ["..."],
    "projectDescriptions": ["..."]
  },
  "skillGapRoadmap": {
    "immediate": [{"action": "...", "pointsGained": 5}],
    "shortTerm": [{"action": "...", "pointsGained": 10}],
    "mediumTerm": [{"action": "...", "pointsGained": 15}]
  },
  "finalRecommendation": {
    "currentScore": 85,
    "potentialScore": 95,
    "missingSkillsCount": 2,
    "missingKeywordsCount": 3,
    "bestNextActions": ["..."]
  }
}
''';

    try {
      final response = await _dio.post(
        _baseUrl,
        options: Options(
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {'role': 'system', 'content': 'You are a JSON-only API. Return valid JSON only, no markdown, no backticks.'},
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.2,
          'max_tokens': 4000,
        },
      );

      String content = response.data['choices'][0]['message']['content'];
      content = content.replaceAll('```json', '').replaceAll('```', '').trim();
      final Map<String, dynamic> json = jsonDecode(content);
      return ATSAnalysisModel.fromJson(json);
    } catch (e) {
      throw Exception('Failed to generate detailed ATS analysis: $e');
    }
  }

  /// Batch-enrich up to 10 internships from Tavily snippets in one Groq call.
  /// Returns a list of enriched maps with company, location, stipend, skills, deadline.
  Future<List<Map<String, dynamic>>> batchEnrichInternships(
      List<Map<String, String>> rawResults) async {
    if (rawResults.isEmpty) return [];

    final numbered = rawResults.asMap().entries.map((e) {
      final i = e.key + 1;
      final r = e.value;
      return '$i. Title: ${r['title']}\nContent: ${(r['content'] ?? '').substring(0, (r['content'] ?? '').length.clamp(0, 400))}\nURL: ${r['url']}';
    }).join('\n\n');

    final prompt = '''
Extract structured internship info from each listing below and return ONLY a valid JSON array.
For each internship extract: title, company, location (city/country or "Remote"), remote (boolean),
stipend (string, e.g. "\$2000/month" or "Unpaid" or "Not Specified"), 
skillsRequired (array of strings), deadline (string or "Rolling").

Listings:
$numbered

Return ONLY a JSON array of ${rawResults.length} objects, one per listing:
[{"title":"...","company":"...","location":"...","remote":true,"stipend":"...","skillsRequired":[],"deadline":"..."}]
''';

    try {
      final response = await _dio.post(
        _baseUrl,
        options: Options(
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {'role': 'system', 'content': 'You are a JSON-only API. Return a valid JSON array only, no markdown.'},
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.1,
          'max_tokens': 2000,
        },
      );

      String content = response.data['choices'][0]['message']['content'];
      content = content.replaceAll('```json', '').replaceAll('```', '').trim();
      final List<dynamic> parsed = jsonDecode(content);
      return parsed.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('Batch enrich failed ${e.response?.statusCode}: ${e.response?.data}');
      return [];
    } catch (e) {
      debugPrint('Batch enrich parse error: $e');
      return [];
    }
  }
}
