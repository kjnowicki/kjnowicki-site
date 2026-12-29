import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kjnowicki_site/data/site_content_repository.dart';
import 'package:kjnowicki_site/services/chat_api_service.dart';
import 'package:kjnowicki_site/services/local_kb_search_service.dart';

void main() {
  late SiteContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await SiteContentRepository.loadFromAssets();
  });

  group('LocalKbSearchService', () {
    test('returns grounded PredictBall project result with valid subpage link',
        () {
      final service = LocalKbSearchService(content);
      final answer =
          service.answer('Tell me about PredictBall and its E2E pipeline');

      expect(answer, contains('projects/predictball'));
      expect(answer.toLowerCase(), isNot(contains('mock')));
    });

    test('returns real IBM & JUnit 5 experience when asked about IBM career',
        () {
      final service = LocalKbSearchService(content);
      final answer = service.answer('Show me your IBM experience and JUnit 5');

      expect(answer, contains('IBM'));
      expect(answer, contains('(career)'));
    });

    test('returns real pressure perspective when asked about working under pressure',
        () {
      final service = LocalKbSearchService(content);
      final answer = service.answer('How do you work under pressure?');

      expect(answer, contains('JMeter'));
      expect(answer, contains('(about)'));
    });

    test('responds honestly when queried about an out-of-scope topic', () {
      final service = LocalKbSearchService(content);
      final answer = service.answer('What is the weather on Mars tomorrow?');

      expect(answer, contains('could not find specific details'));
      expect(answer, contains('[About me](about)'));
    });

    test('handles empty sections honestly without fabricating data', () {
      final service = LocalKbSearchService(content);
      if (content.articles.isEmpty) {
        final answer = service.answer('What articles have you written?');
        expect(answer, contains(content.articlesData.emptyMessage));
      }
    });
  });

  group('ChatApiService', () {
    test('uses Site KB when no external endpoint is configured', () async {
      final service = ChatApiService(
        content: content,
        endpointUrl: '',
        streamChunkDelay: Duration.zero,
      );

      final result = await service.fetchResponse('Tell me about Membedder');
      expect(result.source, ChatResponseSource.localKb);
      expect(result.fromExternalApi, isFalse);
      expect(result.text, contains('projects/membedder'));
    });

    test('posts clean payload with zero auth header to external endpoint',
        () async {
      late Map<String, String> capturedHeaders;
      late Map<String, dynamic> capturedBody;

      final mockClient = MockClient((request) async {
        capturedHeaders = request.headers;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'answer': 'Grounded answer referencing [PredictBall](projects/predictball).',
            'citations': ['projects/predictball'],
            'matched_tags': ['projects', 'predictball'],
            'grounded': true,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = ChatApiService(
        content: content,
        endpointUrl: 'https://api.example.com/public/kjnowicki-chat',
        client: mockClient,
        streamChunkDelay: Duration.zero,
      );

      final result = await service.fetchResponse('Tell me about PredictBall');
      expect(capturedHeaders.containsKey('Authorization'), isFalse);
      expect(capturedBody['input'], 'Tell me about PredictBall');
      expect(capturedBody['client'], 'kjnowicki-site');
      expect(result.source, ChatResponseSource.liveApi);
      expect(result.fromExternalApi, isTrue);
      expect(result.citations, ['projects/predictball']);
      expect(result.matchedTags, ['projects', 'predictball']);
      expect(result.text, contains('[PredictBall](projects/predictball)'));
    });

    test('falls back cleanly to Site KB on HTTP 503 queue busy', () async {
      final mockClient = MockClient(
        (_) async => http.Response('{"detail":"queue full"}', 503),
      );

      final service = ChatApiService(
        content: content,
        endpointUrl: 'https://api.example.com/public/kjnowicki-chat',
        client: mockClient,
        streamChunkDelay: Duration.zero,
      );

      final result = await service.fetchResponse('Tell me about Snowball');
      expect(result.source, ChatResponseSource.localKbFallback);
      expect(result.fromExternalApi, isFalse);
      expect(result.text, contains('projects/snowball-lol-challenges'));
    });
  });
}
