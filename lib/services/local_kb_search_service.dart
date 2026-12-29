import 'dart:math' as math;
import '../data/site_content_repository.dart';
import '../models/site_models.dart';

class KbSearchMatch {
  const KbSearchMatch({
    required this.document,
    required this.score,
  });

  final KnowledgeDocument document;
  final double score;
}

/// Deterministic, strictly grounded IDF-weighted search over the bundled real
/// `content/knowledge_base.json` documents. Powers the Home chat cleanly
/// before an external LLM API is enabled, and serves as an instant fallback
/// if the external API is temporarily busy or unreachable.
class LocalKbSearchService {
  const LocalKbSearchService(this.content);

  final SiteContentRepository content;

  static const Set<String> _stopWords = {
    'a',
    'about',
    'also',
    'an',
    'and',
    'any',
    'are',
    'as',
    'at',
    'be',
    'been',
    'being',
    'between',
    'by',
    'can',
    'do',
    'does',
    'for',
    'from',
    'get',
    'have',
    'he',
    'his',
    'how',
    'i',
    'in',
    'into',
    'is',
    'it',
    'its',
    'just',
    'like',
    'make',
    'me',
    'more',
    'most',
    'my',
    'of',
    'on',
    'or',
    'over',
    'right',
    'show',
    'some',
    'tell',
    'that',
    'the',
    'this',
    'through',
    'to',
    'under',
    'very',
    'what',
    'where',
    'which',
    'who',
    'with',
    'you',
    'your',
  };

  static const Map<String, String> _sectionAliases = {
    'project': 'projects',
    'projects': 'projects',
    'portfolio': 'projects',
    'building': 'projects',
    'cv': 'career',
    'resume': 'career',
    'career': 'career',
    'experience': 'career',
    'roles': 'career',
    'jobs': 'career',
    'article': 'articles',
    'articles': 'articles',
    'blog': 'articles',
    'writing': 'articles',
    'posts': 'articles',
    'essays': 'articles',
    'history': 'history',
    'updates': 'history',
    'changelog': 'history',
    'recent': 'history',
    'new': 'history',
    'link': 'links',
    'links': 'links',
    'github': 'links',
    'linkedin': 'links',
    'contact': 'links',
    'email': 'links',
    'profiles': 'links',
    'social': 'links',
    'bio': 'about',
    'approach': 'about',
    'skills': 'about',
    'krzysztof': 'about',
  };

  /// Scores and returns the top matching [KnowledgeDocument] entries using
  /// word-level IDF weighting and path deduplication.
  List<KbSearchMatch> search(String query, {int limit = 3}) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return const [];

    final tokens = _tokenize(normalizedQuery);
    if (tokens.isEmpty) return const [];

    final docs = content.knowledgeBase.documents;
    if (docs.isEmpty) return const [];

    final intentSections = <String>{
      for (final t in tokens)
        if (_sectionAliases.containsKey(t)) _sectionAliases[t]!,
    };

    // Precompute token sets per document for accurate IDF weighting.
    final docWordSets = <Set<String>>[
      for (final doc in docs)
        {
          ..._rawWords(doc.title),
          ..._rawWords(doc.summary),
          ..._rawWords(doc.body),
          for (final tag in doc.tags) ..._rawWords(tag),
        },
    ];

    final tokenIdf = <String, double>{};
    for (final token in tokens) {
      var df = 0;
      for (final words in docWordSets) {
        if (words.any((w) => _tokenMatchesWord(token, w))) {
          df++;
        }
      }
      tokenIdf[token] = 1.0 + math.log((docs.length + 1) / (df + 1));
    }

    final matches = <KbSearchMatch>[];

    for (var i = 0; i < docs.length; i++) {
      final doc = docs[i];
      var score = 0.0;

      final titleWords = _rawWords(doc.title);
      final summaryWords = _rawWords(doc.summary);
      final bodyWords = _rawWords(doc.body);
      final tagWords = {
        for (final tag in doc.tags) ..._rawWords(tag),
      };
      final tagsLower = doc.tags.map((t) => t.toLowerCase()).toSet();
      final sectionLower = doc.section.toLowerCase();

      if (doc.title.toLowerCase().contains(normalizedQuery) ||
          doc.path.toLowerCase() == normalizedQuery) {
        score += 14.0;
      }

      if (intentSections.contains(sectionLower)) {
        score += 4.5;
      }

      for (final token in tokens) {
        final idf = tokenIdf[token] ?? 1.0;

        if (titleWords.any((w) => _tokenMatchesWord(token, w))) {
          score += 5.5 * idf;
        }
        if (tagsLower.contains(token) ||
            tagWords.any((w) => _tokenMatchesWord(token, w))) {
          score += 5.0 * idf;
        }
        if (sectionLower == token) {
          score += 3.5;
        }
        if (summaryWords.any((w) => _tokenMatchesWord(token, w))) {
          score += 3.0 * idf;
        }
        if (bodyWords.any((w) => _tokenMatchesWord(token, w))) {
          score += 1.5 * idf;
        }
      }

      if (score >= 4.5) {
        matches.add(KbSearchMatch(document: doc, score: score));
      }
    }

    matches.sort((a, b) => b.score.compareTo(a.score));

    // Deduplicate by target route path so the same subpage isn't repeated.
    final seenPaths = <String>{};
    final unique = <KbSearchMatch>[];
    for (final match in matches) {
      final normalizedPath = match.document.path.toLowerCase();
      if (seenPaths.add(normalizedPath)) {
        unique.add(match);
        if (unique.length >= limit) break;
      }
    }
    return unique;
  }

  /// Generates a concise, strictly factual answer synthesized solely from real
  /// site content and compiled knowledge-base documents.
  String answer(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    final tokens = _tokenize(normalizedQuery);
    final intentSections = <String>{
      for (final t in tokens)
        if (_sectionAliases.containsKey(t)) _sectionAliases[t]!,
    };

    // Handle explicit queries about currently empty sections honestly
    if (intentSections.contains('career') && content.career.roles.isEmpty) {
      return '${content.career.emptyMessage}\n\n'
          'In the meantime, you can check ${_availableSectionLinks()}.';
    }
    if (intentSections.contains('articles') && content.articles.isEmpty) {
      return '${content.articlesData.emptyMessage}\n\n'
          'In the meantime, you can check ${_availableSectionLinks()}.';
    }

    // Handle explicit external links queries directly from verified links.json
    if (intentSections.contains('links') && content.externalLinks.isNotEmpty) {
      final linkBullets = content.externalLinks
          .map((l) => '• ${l.title} (${l.category}): ${l.subtitle} — ${l.url}')
          .join('\n');
      return 'Here are the verified public profiles and links listed on this site:\n\n'
          '$linkBullets\n\n'
          'You can also open the LINKS modal from Home or read more on [About me](about).';
    }

    final matches = search(query, limit: 3);
    if (matches.isEmpty) {
      return 'I could not find specific details matching "$query" in the current site knowledge base.\n\n'
          'Here is what is currently published and available to explore:\n'
          '${_availableSectionBullets()}';
    }

    // If the top match clearly dominates the runner-up, present it in full
    // rather than diluting it with loosely related entries.
    final isDominantSingle = matches.length == 1 ||
        matches.first.score >= matches[1].score * 1.55;

    final buffer = StringBuffer();
    if (isDominantSingle) {
      buffer.writeln(_formatSingleDocument(matches.first.document));
    } else {
      buffer.writeln('Here is what I found in the site knowledge base:\n');
      for (var i = 0; i < matches.length; i++) {
        final doc = matches[i].document;
        final link = _formatDocLink(doc);
        final summary = doc.summary.isNotEmpty
            ? doc.summary
            : _firstSentence(doc.body);
        buffer.writeln('${i + 1}. $link — $summary');
      }
    }

    buffer.writeln();
    buffer.write(
      'Click any highlighted link above to preview the page and open it.',
    );
    return buffer.toString().trim();
  }

  String _formatSingleDocument(KnowledgeDocument doc) {
    final preview = content.findSubpagePreview(doc.path);
    final linkLabel = preview?.title ?? doc.title;
    final linkPath = preview?.path ?? doc.path;
    final link = '[$linkLabel]($linkPath)';

    if (doc.title.toLowerCase() != linkLabel.toLowerCase()) {
      final cleanBody = doc.body.trim();
      return '${doc.title}\n\n$cleanBody\n\nRelated section: $link';
    }

    final excerpt = doc.summary.isNotEmpty
        ? doc.summary
        : _firstSentence(doc.body);
    final extraLines = doc.body
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && l != excerpt && !l.startsWith('#'))
        .take(3)
        .join('\n');

    if (extraLines.isNotEmpty && extraLines != excerpt) {
      return '$link — $excerpt\n\n$extraLines';
    }
    return '$link — $excerpt';
  }

  String _formatDocLink(KnowledgeDocument doc) {
    final preview = content.findSubpagePreview(doc.path);
    final label = preview?.title ?? doc.title;
    final path = preview?.path ?? doc.path;
    return '[$label]($path)';
  }

  String _availableSectionLinks() {
    final parts = <String>[
      '[About me](about)',
      if (content.projects.isNotEmpty) '[Projects](projects)',
      if (content.career.roles.isNotEmpty) '[Career](career)',
      if (content.articles.isNotEmpty) '[Articles](articles)',
      if (content.historyEntries.isNotEmpty) '[History](history)',
    ];
    return parts.join(', ');
  }

  String _availableSectionBullets() {
    final bullets = <String>[
      '• [About me](about) — ${content.profile.aboutSubtitle}',
      if (content.projects.isNotEmpty)
        '• [Projects](projects) — ${content.projects.length} real project(s) listed',
      if (content.career.roles.isNotEmpty)
        '• [Career](career) — ${content.career.roles.length} experience role(s)',
      if (content.articles.isNotEmpty)
        '• [Articles](articles) — ${content.articles.length} published article(s)',
      if (content.historyEntries.isNotEmpty)
        '• [History](history) — recent site and milestone updates',
    ];
    return bullets.join('\n');
  }

  List<String> _tokenize(String input) {
    return input
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.length >= 2 && !_stopWords.contains(t))
        .toList();
  }

  Set<String> _rawWords(String text) {
    return text
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.length >= 2)
        .toSet();
  }

  bool _tokenMatchesWord(String token, String word) {
    if (word == token) return true;
    if (token.length >= 4 && word.startsWith(token)) return true;
    if (word.length >= 4 && token.startsWith(word)) return true;
    return false;
  }

  String _firstSentence(String text) {
    final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.length <= 180) return cleaned;
    return '${cleaned.substring(0, 177)}...';
  }
}
