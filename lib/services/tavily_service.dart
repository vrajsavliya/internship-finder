import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/internship_model.dart';

final tavilyServiceProvider = Provider((ref) => TavilyService());

class TavilyService {
  final Dio _dio = Dio();

  String get _apiKey {
    try {
      return dotenv.env['TAVILY_API_KEY'] ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Search Tavily for each query and return raw result snippets.
  /// Returns a list of maps containing title, url, and content snippet.
  Future<List<Map<String, String>>> searchRaw(List<String> queries) async {
    final List<Map<String, String>> rawResults = [];
    final Set<String> seenUrls = {};

    for (final query in queries) {
      try {
        final response = await _dio.post(
          'https://api.tavily.com/search',
          data: {
            'api_key': _apiKey,
            'query': '$query 2024 2025 apply internship',
            'search_depth': 'advanced',
            'include_answer': false,
            'include_raw_content': false,
            'max_results': 5,
          },
        );

        final List<dynamic> results = response.data['results'] ?? [];
        for (final item in results) {
          final url = item['url']?.toString() ?? '';
          // Skip duplicate URLs across queries
          final normalizedUrl = url.toLowerCase().replaceAll(RegExp(r'[/\\?#]+$'), '');
          if (normalizedUrl.isNotEmpty && seenUrls.contains(normalizedUrl)) {
            debugPrint('[Tavily] Skipping duplicate URL: $url');
            continue;
          }
          seenUrls.add(normalizedUrl);
          rawResults.add({
            'title': item['title']?.toString() ?? '',
            'url': url,
            'content': item['content']?.toString() ?? '',
          });
        }
      } catch (e) {
        debugPrint('Tavily search failed for "$query": $e');
      }
    }

    return rawResults;
  }

  /// Parse raw Tavily results into InternshipModels using a basic heuristic.
  /// The caller (provider) can optionally enrich these with Groq batch parsing.
  List<InternshipModel> parseRawResults(List<Map<String, String>> rawResults) {
    final Set<String> seenKeys = {};
    final List<InternshipModel> results = [];

    for (final item in rawResults) {
      final title = item['title'] ?? '';
      final url = item['url'] ?? '';
      final content = item['content'] ?? '';

      final cleanedTitle = _cleanTitle(title);
      final company = _extractCompany(title, content);

      // Secondary dedup: skip if same title+company (case-insensitive)
      final dedupKey = '${cleanedTitle.toLowerCase().trim()}|${company.toLowerCase().trim()}';
      if (seenKeys.contains(dedupKey)) {
        debugPrint('[Parse] Skipping duplicate: $cleanedTitle @ $company');
        continue;
      }
      seenKeys.add(dedupKey);

      results.add(InternshipModel(
        id: url.hashCode.toString(),
        title: cleanedTitle,
        company: company,
        location: _extractLocation(content),
        remote: _isRemote(title, content),
        stipend: _extractStipend(content),
        skillsRequired: _extractSkills(content),
        applyUrl: url,
        deadline: _extractDeadline(content),
        matchScore: 0,
        reason: '',
        missingSkills: [],
      ));
    }

    return results;
  }

  // ── Heuristic extraction helpers ────────────────────────────────────────────

  String _cleanTitle(String title) {
    // Remove site suffixes like " | LinkedIn", " - Glassdoor", " at Google"
    for (final sep in [' | ', ' - ', ' — ', ' – ']) {
      final parts = title.split(sep);
      if (parts.length > 1 && parts[0].length > 5) {
        return parts[0].trim();
      }
    }
    return title.trim();
  }

  String _extractCompany(String title, String content) {
    // "Software Engineer Intern at Google" → "Google"
    final atMatch = RegExp(r'\bat\s+([A-Z][A-Za-z0-9\s&.,]+)').firstMatch(title);
    if (atMatch != null) return atMatch.group(1)!.trim();

    // Try from content: "Company: Stripe" or "Employer: Stripe"
    final labelMatch = RegExp(r'(?:Company|Employer|Organization):\s*([A-Z][A-Za-z0-9\s&.,]+)')
        .firstMatch(content);
    if (labelMatch != null) return labelMatch.group(1)!.trim();

    // Fallback: grab capitalized words from beginning of title
    final words = title.split(' ');
    final caps = words.where((w) => w.isNotEmpty && w[0] == w[0].toUpperCase()).take(2).join(' ');
    return caps.isNotEmpty ? caps : 'Unknown Company';
  }

  String _extractLocation(String content) {
    // "Location: San Francisco, CA" or "Remote | New York"
    final labelMatch = RegExp(r'(?:Location|Based in|Office):\s*([A-Za-z\s,]+)')
        .firstMatch(content);
    if (labelMatch != null) return labelMatch.group(1)!.trim().split('\n').first;

    // US city patterns
    final cityMatch = RegExp(
            r'\b(Remote|New York|San Francisco|Seattle|Austin|Boston|Chicago|London|Bangalore|Hyderabad|Mumbai)\b',
            caseSensitive: false)
        .firstMatch(content);
    if (cityMatch != null) return cityMatch.group(1)!;

    return 'Location Not Specified';
  }

  bool _isRemote(String title, String content) {
    final combined = '${title.toLowerCase()} ${content.toLowerCase()}';
    return combined.contains('remote') || combined.contains('work from home') || combined.contains('wfh');
  }

  String _extractStipend(String content) {
    // "\$2000/month", "₹25,000/month", "Unpaid", "Stipend: \$1500"
    final match = RegExp(
            r'(?:stipend|salary|pay|compensation)[:\s]*([₹\$€£]?[\d,]+(?:k|K)?(?:\s*/\s*(?:month|mo|year|yr|week))?)',
            caseSensitive: false)
        .firstMatch(content);
    if (match != null) return match.group(1)!.trim();

    if (content.toLowerCase().contains('unpaid')) return 'Unpaid';
    if (content.toLowerCase().contains('paid')) return 'Paid (amount unspecified)';

    return 'Not Specified';
  }

  List<String> _extractSkills(String content) {
    final knownSkills = [
      'Python', 'JavaScript', 'TypeScript', 'Flutter', 'Dart', 'React', 'Node.js',
      'Java', 'Kotlin', 'Swift', 'C++', 'C#', 'Go', 'Rust', 'SQL', 'MongoDB',
      'Firebase', 'AWS', 'GCP', 'Azure', 'Docker', 'Kubernetes', 'TensorFlow',
      'PyTorch', 'Machine Learning', 'Deep Learning', 'NLP', 'Computer Vision',
      'Git', 'REST API', 'GraphQL', 'HTML', 'CSS', 'Excel', 'Figma', 'UI/UX',
    ];
    return knownSkills.where((skill) => content.contains(skill)).toList();
  }

  String _extractDeadline(String content) {
    // "Apply by January 31" or "Deadline: Feb 15, 2025"
    final match = RegExp(
            r'(?:deadline|apply by|closing date|last date)[:\s]*([A-Za-z]+ \d{1,2},?\s*\d{0,4})',
            caseSensitive: false)
        .firstMatch(content);
    if (match != null) return match.group(1)!.trim();

    // Look for date patterns
    final dateMatch = RegExp(r'\b(\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4})\b').firstMatch(content);
    if (dateMatch != null) return dateMatch.group(1)!;

    return 'Rolling / Not Specified';
  }
}
