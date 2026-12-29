import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/site_content_repository.dart';
import 'local_kb_search_service.dart';

enum ChatResponseSource {
  liveApi,
  localKb,
  localKbFallback,
}

extension ChatResponseSourceLabel on ChatResponseSource {
  String get badgeLabel {
    switch (this) {
      case ChatResponseSource.liveApi:
        return 'Live AI';
      case ChatResponseSource.localKb:
        return 'Site KB';
      case ChatResponseSource.localKbFallback:
        return 'Site KB (fallback)';
    }
  }
}

class ChatResponseResult {
  const ChatResponseResult({
    required this.text,
    required this.source,
    this.citations = const [],
    this.matchedTags = const [],
    this.grounded = true,
  });

  final String text;
  final ChatResponseSource source;
  final List<String> citations;
  final List<String> matchedTags;
  final bool grounded;

  bool get fromExternalApi => source == ChatResponseSource.liveApi;
}

/// Handles submitting user queries to a scoped public external endpoint
/// (`--dart-define=CHAT_API_URL=https://...`, with zero client-side secrets)
/// and falls back seamlessly to [LocalKbSearchService] over the bundled real
/// `content/knowledge_base.json`.
class ChatApiService {
  ChatApiService({
    required SiteContentRepository content,
    String? endpointUrl,
    http.Client? client,
    LocalKbSearchService? localSearch,
    this.streamChunkDelay = const Duration(milliseconds: 18),
  })  : _localSearch = localSearch ?? LocalKbSearchService(content),
        endpointUrl = endpointUrl ??
            const String.fromEnvironment('CHAT_API_URL', defaultValue: ''),
        _client = client ?? http.Client();

  final LocalKbSearchService _localSearch;
  final String endpointUrl;
  final http.Client _client;
  final Duration streamChunkDelay;

  bool get hasExternalEndpoint => endpointUrl.trim().isNotEmpty;

  /// Fetches a response from the scoped public endpoint if configured,
  /// otherwise resolves a strictly factual answer from [LocalKbSearchService].
  Future<ChatResponseResult> fetchResponse(String query) async {
    var attemptedExternal = false;

    if (hasExternalEndpoint) {
      attemptedExternal = true;
      try {
        final uri = Uri.parse(endpointUrl);
        final response = await _client
            .post(
              uri,
              headers: const {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode({
                'input': query,
                'client': 'kjnowicki-site',
              }),
            )
            .timeout(const Duration(seconds: 20));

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
                source: ChatResponseSource.liveApi,
                citations: _stringList(decoded['citations']),
                matchedTags: _stringList(decoded['matched_tags']),
                grounded: decoded['grounded'] != false,
              );
            }
          } else if (decoded is String && decoded.trim().isNotEmpty) {
            return ChatResponseResult(
              text: decoded.trim(),
              source: ChatResponseSource.liveApi,
            );
          }
        }
      } catch (_) {
        // Fall back cleanly to LocalKbSearchService if API is offline, rate-limited,
        // or returns HTTP 503 while local inference queue is saturated.
      }
    }

    if (streamChunkDelay > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 160));
    }

    return ChatResponseResult(
      text: _localSearch.answer(query),
      source: attemptedExternal
          ? ChatResponseSource.localKbFallback
          : ChatResponseSource.localKb,
    );
  }

  /// Streams the resolved response progressively for smooth visual feedback.
  Stream<ChatResponseResult> streamResponse(String query) async* {
    final full = await fetchResponse(query);
    final words = full.text.split(RegExp(r'(?<=\s)'));
    final buffer = StringBuffer();

    for (var i = 0; i < words.length; i++) {
      buffer.write(words[i]);
      yield ChatResponseResult(
        text: buffer.toString(),
        source: full.source,
        citations: full.citations,
        matchedTags: full.matchedTags,
        grounded: full.grounded,
      );
      if (streamChunkDelay > Duration.zero) {
        await Future<void>.delayed(streamChunkDelay);
      }
    }
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  void dispose() {
    _client.close();
  }
}
