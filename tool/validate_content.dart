import 'dart:convert';
import 'dart:io';

/// Validates all single-source portfolio content under `content/`.
///
/// Checks:
/// - Valid JSON syntax and required keys across all content files
/// - Unique, URL-safe slugs for projects and articles
/// - Referenced Markdown files exist on disk
/// - External URLs are valid `https://`, `http://`, or `mailto:` links
/// - History `relatedPath` references resolve to real routes/slugs
/// - Zero-Mock Guard: fails if forbidden placeholder strings appear anywhere in `content/`
///
/// Usage:
///   dart run tool/validate_content.dart
Future<void> main(List<String> args) async {
  final errors = <String>[];
  final warnings = <String>[];

  const requiredFiles = [
    'content/profile.json',
    'content/links.json',
    'content/career.json',
    'content/projects.json',
    'content/articles.json',
    'content/history.json',
    'content/suggestions.json',
  ];

  final parsed = <String, Map<String, dynamic>>{};

  for (final path in requiredFiles) {
    final file = File(path);
    if (!file.existsSync()) {
      errors.add('Missing required content file: $path');
      continue;
    }

    final raw = await file.readAsString();
    _checkForbiddenStrings(path, raw, errors);

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        errors.add('$path must decode to a JSON object.');
      } else {
        parsed[path] = decoded;
      }
    } catch (e) {
      errors.add('Invalid JSON in $path: $e');
    }
  }

  // Validate profile.json
  final profile = parsed['content/profile.json'];
  if (profile != null) {
    _requireNonEmptyString(profile, 'ownerName', 'content/profile.json', errors);
    _requireNonEmptyString(
      profile,
      'ownerTagline',
      'content/profile.json',
      errors,
    );
    final about = profile['about'];
    if (about is! Map<String, dynamic>) {
      errors.add('content/profile.json: "about" must be an object.');
    } else {
      _requireNonEmptyString(about, 'title', 'content/profile.json (about)', errors);
      _requireNonEmptyString(
        about,
        'subtitle',
        'content/profile.json (about)',
        errors,
      );
      _requireNonEmptyString(about, 'intro', 'content/profile.json (about)', errors);
    }
  }

  // Validate links.json
  final linksJson = parsed['content/links.json'];
  if (linksJson != null) {
    final links = linksJson['links'];
    if (links is! List) {
      errors.add('content/links.json: "links" must be a list.');
    } else {
      for (var i = 0; i < links.length; i++) {
        final item = links[i];
        if (item is! Map<String, dynamic>) {
          errors.add('content/links.json: links[$i] must be an object.');
          continue;
        }
        _requireNonEmptyString(item, 'title', 'links[$i]', errors);
        _requireNonEmptyString(item, 'subtitle', 'links[$i]', errors);
        final url = item['url']?.toString().trim() ?? '';
        final uri = Uri.tryParse(url);
        if (uri == null ||
            !(uri.scheme == 'https' ||
                uri.scheme == 'http' ||
                uri.scheme == 'mailto')) {
          errors.add(
            'content/links.json: links[$i] has invalid URL "$url" '
            '(must be https://, http://, or mailto:).',
          );
        }
      }
    }
  }

  // Validate projects.json
  final projectSlugs = <String>{};
  final projectsJson = parsed['content/projects.json'];
  if (projectsJson != null) {
    final projects = projectsJson['projects'];
    if (projects is! List) {
      errors.add('content/projects.json: "projects" must be a list.');
    } else {
      for (var i = 0; i < projects.length; i++) {
        final item = projects[i];
        if (item is! Map<String, dynamic>) {
          errors.add('content/projects.json: projects[$i] must be an object.');
          continue;
        }
        final slug = item['slug']?.toString().trim() ?? '';
        if (!_slugRegex.hasMatch(slug)) {
          errors.add(
            'content/projects.json: projects[$i] has invalid slug "$slug".',
          );
        } else if (!projectSlugs.add(slug)) {
          errors.add('content/projects.json: duplicate project slug "$slug".');
        }
        _requireNonEmptyString(item, 'title', 'projects[$i]', errors);
        _requireNonEmptyString(item, 'shortDescription', 'projects[$i]', errors);
        _requireNonEmptyString(item, 'status', 'projects[$i]', errors);
        _requireNonEmptyString(item, 'year', 'projects[$i]', errors);

        final repoUrl = item['repoUrl']?.toString().trim();
        if (repoUrl != null && repoUrl.isNotEmpty) {
          final uri = Uri.tryParse(repoUrl);
          if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
            errors.add(
              'content/projects.json: projects[$i] has invalid repoUrl "$repoUrl".',
            );
          }
        }

        final mdPath = item['markdownFile']?.toString().trim();
        if (mdPath != null && mdPath.isNotEmpty) {
          final mdFile = File(mdPath);
          if (!mdFile.existsSync()) {
            errors.add(
              'content/projects.json: projects[$i] references missing markdownFile "$mdPath".',
            );
          } else {
            _checkForbiddenStrings(mdPath, await mdFile.readAsString(), errors);
          }
        }
      }
    }
  }

  // Validate articles.json
  final articleSlugs = <String>{};
  final articlesJson = parsed['content/articles.json'];
  if (articlesJson != null) {
    final articles = articlesJson['articles'];
    if (articles is! List) {
      errors.add('content/articles.json: "articles" must be a list.');
    } else {
      for (var i = 0; i < articles.length; i++) {
        final item = articles[i];
        if (item is! Map<String, dynamic>) {
          errors.add('content/articles.json: articles[$i] must be an object.');
          continue;
        }
        final slug = item['slug']?.toString().trim() ?? '';
        if (!_slugRegex.hasMatch(slug)) {
          errors.add(
            'content/articles.json: articles[$i] has invalid slug "$slug".',
          );
        } else if (!articleSlugs.add(slug)) {
          errors.add('content/articles.json: duplicate article slug "$slug".');
        }
        _requireNonEmptyString(item, 'title', 'articles[$i]', errors);
        _requireNonEmptyString(item, 'summary', 'articles[$i]', errors);
        _requireNonEmptyString(item, 'publishedDate', 'articles[$i]', errors);
        _requireNonEmptyString(item, 'readTime', 'articles[$i]', errors);

        final mdPath = item['markdownFile']?.toString().trim();
        final sections = item['sections'];
        final hasMd = mdPath != null && mdPath.isNotEmpty;
        final hasSections = sections is List && sections.isNotEmpty;
        if (!hasMd && !hasSections) {
          errors.add(
            'content/articles.json: articles[$i] ("$slug") must provide either "markdownFile" or non-empty "sections".',
          );
        }
        if (hasMd) {
          final mdFile = File(mdPath);
          if (!mdFile.existsSync()) {
            errors.add(
              'content/articles.json: articles[$i] references missing markdownFile "$mdPath".',
            );
          } else {
            _checkForbiddenStrings(mdPath, await mdFile.readAsString(), errors);
          }
        }
      }
    }
  }

  // Validate career.json
  final careerJson = parsed['content/career.json'];
  if (careerJson != null) {
    final roles = careerJson['roles'];
    if (roles is! List) {
      errors.add('content/career.json: "roles" must be a list.');
    } else {
      if (roles.isEmpty) {
        warnings.add('content/career.json has 0 roles (empty state will be shown).');
      }
      for (var i = 0; i < roles.length; i++) {
        final item = roles[i];
        if (item is! Map<String, dynamic>) {
          errors.add('content/career.json: roles[$i] must be an object.');
          continue;
        }
        _requireNonEmptyString(item, 'role', 'roles[$i]', errors);
        _requireNonEmptyString(item, 'company', 'roles[$i]', errors);
        _requireNonEmptyString(item, 'period', 'roles[$i]', errors);
        _requireNonEmptyString(item, 'summary', 'roles[$i]', errors);
      }
    }
  }

  // Validate history.json & relatedPath integrity
  final validStaticPaths = {'about', 'career', 'projects', 'articles', 'history'};
  final historyJson = parsed['content/history.json'];
  if (historyJson != null) {
    final entries = historyJson['entries'];
    if (entries is! List) {
      errors.add('content/history.json: "entries" must be a list.');
    } else {
      final seenIds = <String>{};
      for (var i = 0; i < entries.length; i++) {
        final item = entries[i];
        if (item is! Map<String, dynamic>) {
          errors.add('content/history.json: entries[$i] must be an object.');
          continue;
        }
        final id = item['id']?.toString().trim() ?? '';
        if (id.isEmpty) {
          errors.add('content/history.json: entries[$i] missing "id".');
        } else if (!seenIds.add(id)) {
          errors.add('content/history.json: duplicate entry id "$id".');
        }
        _requireNonEmptyString(item, 'date', 'entries[$i]', errors);
        _requireNonEmptyString(item, 'title', 'entries[$i]', errors);
        _requireNonEmptyString(item, 'category', 'entries[$i]', errors);
        _requireNonEmptyString(item, 'summary', 'entries[$i]', errors);

        final relatedPath = item['relatedPath']?.toString().trim();
        if (relatedPath != null && relatedPath.isNotEmpty) {
          final normalized = relatedPath.replaceFirst(RegExp(r'^/+'), '');
          final isStatic = validStaticPaths.contains(normalized);
          final isProject = normalized.startsWith('projects/') &&
              projectSlugs.contains(normalized.substring('projects/'.length));
          final isArticle = normalized.startsWith('articles/') &&
              articleSlugs.contains(normalized.substring('articles/'.length));
          if (!isStatic && !isProject && !isArticle) {
            errors.add(
              'content/history.json: entries[$i] ("$id") has broken relatedPath "$relatedPath".',
            );
          }
        }
      }
    }
  }

  // Validate suggestions.json
  final suggestionsJson = parsed['content/suggestions.json'];
  if (suggestionsJson != null) {
    final queries = suggestionsJson['queries'];
    if (queries is! List) {
      errors.add('content/suggestions.json: "queries" must be a list.');
    } else {
      for (var i = 0; i < queries.length; i++) {
        final item = queries[i];
        if (item is! Map<String, dynamic>) {
          errors.add('content/suggestions.json: queries[$i] must be an object.');
          continue;
        }
        _requireNonEmptyString(item, 'question', 'queries[$i]', errors);
        if (item.containsKey('mockAnswer')) {
          errors.add(
            'content/suggestions.json: queries[$i] must not contain legacy "mockAnswer".',
          );
        }
      }
    }
  }

  for (final warning in warnings) {
    stdout.writeln('WARN: $warning');
  }

  if (errors.isNotEmpty) {
    stderr.writeln('Content validation FAILED (${errors.length} error(s)):');
    for (final error in errors) {
      stderr.writeln('  - $error');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln(
    'Content validation PASSED '
    '(${projectSlugs.length} project(s), ${articleSlugs.length} article(s)).',
  );
}

final RegExp _slugRegex = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');

/// Forbidden mock/placeholder tokens that must never ship in production content.
final List<RegExp> _forbiddenPatterns = [
  RegExp(r'\(Mock\)', caseSensitive: false),
  RegExp(r'Nordic FinTech', caseSensitive: false),
  RegExp(r'CloudScale Commerce', caseSensitive: false),
  RegExp(r'PixelCraft Software', caseSensitive: false),
  RegExp(r'Sentinel QA Platform', caseSensitive: false),
  RegExp(r'Flaky Test Radar', caseSensitive: false),
  RegExp(r'API Contract Guardian', caseSensitive: false),
  RegExp(r'hello@kjnowicki\.dev', caseSensitive: false),
  RegExp(r'\bTODO\b'),
  RegExp(r'\bTBD\b'),
  RegExp(r'Lorem ipsum', caseSensitive: false),
];

void _checkForbiddenStrings(String path, String content, List<String> errors) {
  for (final pattern in _forbiddenPatterns) {
    final match = pattern.firstMatch(content);
    if (match != null) {
      errors.add(
        'Zero-Mock Guard triggered in $path: found forbidden text "${match.group(0)}".',
      );
    }
  }
}

void _requireNonEmptyString(
  Map<String, dynamic> map,
  String key,
  String context,
  List<String> errors,
) {
  final value = map[key];
  if (value is! String || value.trim().isEmpty) {
    errors.add('$context: "$key" must be a non-empty string.');
  }
}
