import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/mock_site_data.dart';

class ChatResponseResult {
  const ChatResponseResult({
    required this.text,
    required this.fromExternalApi,
  });

  final String text;
  final bool fromExternalApi;
}

/// Handles submitting user queries to the configured external API endpoint
/// (`--dart-define=CHAT_API_URL=https://...`) and gracefully falls back to
/// structured mock responses with subpage references during local/mock runs.
class ChatApiService {
  ChatApiService({
    String? endpointUrl,
    String? apiKey,
    http.Client? client,
  })  : endpointUrl = endpointUrl ??
            const String.fromEnvironment('CHAT_API_URL', defaultValue: ''),
        apiKey = apiKey ??
            const String.fromEnvironment('CHAT_API_KEY', defaultValue: ''),
        _client = client ?? http.Client();

  final String endpointUrl;
  final String apiKey;
  final http.Client _client;

  bool get hasExternalEndpoint => endpointUrl.trim().isNotEmpty;

  /// Fetches a response from the external endpoint if configured, otherwise
  /// resolves a realistic mocked response linked to site subpages.
  Future<ChatResponseResult> fetchResponse(String query) async {
    if (hasExternalEndpoint) {
      try {
        final uri = Uri.parse(endpointUrl);
        final headers = <String, String>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
        };

        final response = await _client
            .post(
              uri,
              headers: headers,
              body: jsonEncode({
                'query': query,
                'source': 'kjnowicki-site',
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            final answer = (decoded['answer'] ??
                    decoded['response'] ??
                    decoded['message'] ??
                    decoded['text'])
                ?.toString();
            if (answer != null && answer.trim().isNotEmpty) {
              return ChatResponseResult(
                text: answer.trim(),
                fromExternalApi: true,
              );
            }
          } else if (decoded is String && decoded.trim().isNotEmpty) {
            return ChatResponseResult(
              text: decoded.trim(),
              fromExternalApi: true,
            );
          }
        }
      } catch (_) {
        // Fall back to mock response so UI remains responsive when API is offline.
      }
    }

    // Small network latency simulation for natural feedback
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return ChatResponseResult(
      text: _resolveMockAnswer(query),
      fromExternalApi: false,
    );
  }

  /// Streams the resolved response progressively so the chat "writes" the
  /// answer smoothly as described in requirement 3a.
  Stream<ChatResponseResult> streamResponse(String query) async* {
    final full = await fetchResponse(query);
    final words = full.text.split(RegExp(r'(?<=\s)'));
    final buffer = StringBuffer();

    for (var i = 0; i < words.length; i++) {
      buffer.write(words[i]);
      yield ChatResponseResult(
        text: buffer.toString(),
        fromExternalApi: full.fromExternalApi,
      );
      await Future<void>.delayed(const Duration(milliseconds: 22));
    }
  }

  String _resolveMockAnswer(String query) {
    final normalized = query.trim().toLowerCase();

    // Exact or close match against predefined queries
    for (final item in MockSiteData.predefinedQueries) {
      if (item.question.toLowerCase() == normalized) {
        return item.mockAnswer;
      }
    }

    final suggestions = MockSiteData.suggestQueries(query);
    if (suggestions.isNotEmpty) {
      return suggestions.first.mockAnswer;
    }

    // Check direct mentions of projects or articles
    for (final project in MockSiteData.projects) {
      if (normalized.contains(project.slug) ||
          normalized.contains(project.title.toLowerCase())) {
        return '${project.title} (${project.status}, ${project.year}): '
            '${project.shortDescription}\n\n'
            'Inspect details via [${project.title}](${project.relativePath}).';
      }
    }

    for (final article in MockSiteData.articles) {
      if (normalized.contains(article.slug) ||
          normalized.contains(article.title.toLowerCase())) {
        return '${article.title} (${article.readTime}): ${article.summary}\n\n'
            'Preview and open it here: [${article.title}](${article.relativePath}).';
      }
    }

    return 'Thanks for asking about "$query"! Once connected to the external Knowledge Base API, '
        'I will answer this using live site and history data.\n\n'
        'In the meantime, you might find these pages useful:\n'
        '• [Sentinel QA Platform](projects/sentinel-qa-platform)\n'
        '• [Taming Flaky E2E Suites](articles/taming-flaky-e2e-suites)\n'
        '• [History & Recent Updates](history)\n'
        '• [Career & CV](career)';
  }

  void dispose() {
    _client.close();
  }
}
