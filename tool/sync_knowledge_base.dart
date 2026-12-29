import 'dart:convert';
import 'dart:io';

/// Compiles ALL single-source website content under `content/` (profile, links,
/// career, projects + Markdown, articles + Markdown, history, and git commits)
/// into `content/knowledge_base.json` (schema v2.0) and optionally pushes the
/// snapshot to an external Knowledge Base API.
///
/// Usage:
///   dart run tool/sync_knowledge_base.dart [--push] [--dry-run]
///
/// Environment variables (for --push):
///   KB_API_URL  - Target HTTPS endpoint accepting JSON POST payloads
///   KB_API_KEY  - Optional Bearer token for authenticating against KB_API_URL
Future<void> main(List<String> args) async {
  final shouldPush = args.contains('--push') && !args.contains('--dry-run');

  final profile = await _readJson('content/profile.json');
  final linksJson = await _readJson('content/links.json');
  final careerJson = await _readJson('content/career.json');
  final projectsJson = await _readJson('content/projects.json');
  final articlesJson = await _readJson('content/articles.json');
  final historyJson = await _readJson('content/history.json');

  final ownerName = profile['ownerName']?.toString() ?? 'Krzysztof Nowicki';
  final ownerTagline =
      profile['ownerTagline']?.toString() ?? 'QA Tech Lead, problem solver';
  final about = (profile['about'] as Map<String, dynamic>?) ?? const {};

  final links = (linksJson['links'] as List<dynamic>?) ?? const [];
  final careerRoles = (careerJson['roles'] as List<dynamic>?) ?? const [];
  final careerMetrics = (careerJson['metrics'] as List<dynamic>?) ?? const [];
  final projects = (projectsJson['projects'] as List<dynamic>?) ?? const [];
  final articles = (articlesJson['articles'] as List<dynamic>?) ?? const [];
  final historyEntries = (historyJson['entries'] as List<dynamic>?) ?? const [];

  final siteMap = <Map<String, String>>[];
  final documents = <Map<String, dynamic>>[];
  final tagSet = <String>{};

  void addTags(Iterable<String> rawTags) {
    for (final raw in rawTags) {
      final cleaned = raw.trim().toLowerCase();
      if (cleaned.isNotEmpty) {
        tagSet.add(cleaned);
      }
    }
  }

  // 1. About / Profile
  final aboutTitle = about['title']?.toString() ?? 'About $ownerName';
  final aboutSubtitle = about['subtitle']?.toString() ?? ownerTagline;
  final aboutIntro = about['intro']?.toString() ?? '';
  final aboutHighlights = _stringList(about['highlights']);
  final perspectives = (about['perspectives'] as List<dynamic>?) ?? const [];
  final skillGroups = (about['skillGroups'] as List<dynamic>?) ?? const [];
  final languages = _stringList(about['languages']);
  final principleTitle = about['principleTitle']?.toString() ?? '';
  final principleQuote = about['principleQuote']?.toString() ?? '';

  siteMap.add({
    'path': 'about',
    'section': 'About me',
    'title': aboutTitle,
    'description': aboutSubtitle,
  });

  final aboutBodyLines = <String>[
    if (aboutIntro.isNotEmpty) aboutIntro,
    if (aboutHighlights.isNotEmpty)
      'Highlights:\n${aboutHighlights.map((h) => '- $h').join('\n')}',
  ];
  final aboutTags = <String>['about', 'bio', 'profile', 'skills'];
  for (final group in skillGroups) {
    if (group is Map<String, dynamic>) {
      final groupName = group['name']?.toString() ?? '';
      final items = _stringList(group['items']);
      if (groupName.isNotEmpty && items.isNotEmpty) {
        aboutBodyLines.add('$groupName: ${items.join(', ')}');
        aboutTags.add(groupName.toLowerCase());
        aboutTags.addAll(items.map((e) => e.toLowerCase()));
      }
    }
  }
  if (languages.isNotEmpty) {
    aboutBodyLines.add('Languages: ${languages.join(', ')}');
    aboutTags.add('languages');
  }
  if (principleQuote.isNotEmpty) {
    aboutBodyLines.add(
      '${principleTitle.isEmpty ? 'Principle' : principleTitle}: $principleQuote',
    );
  }
  addTags(aboutTags);
  documents.add({
    'id': 'about:overview',
    'path': 'about',
    'section': 'about',
    'title': aboutTitle,
    'summary': aboutSubtitle,
    'body': aboutBodyLines.join('\n\n'),
    'tags': aboutTags.toSet().toList()..sort(),
  });

  // Compile each About perspective as its own searchable KB document
  for (var i = 0; i < perspectives.length; i++) {
    final raw = perspectives[i];
    if (raw is! Map<String, dynamic>) continue;
    final pId = raw['id']?.toString().trim();
    final pTitle = raw['title']?.toString().trim() ?? '';
    final pBody = raw['body']?.toString().trim() ?? '';
    if (pTitle.isEmpty || pBody.isEmpty) continue;
    final pTags = <String>[
      'about',
      ..._stringList(raw['tags']).map((t) => t.toLowerCase()),
    ];
    addTags(pTags);
    documents.add({
      'id': 'about:${(pId != null && pId.isNotEmpty) ? pId : 'perspective-$i'}',
      'path': 'about',
      'section': 'about',
      'title': pTitle,
      'summary': pBody.length > 220 ? '${pBody.substring(0, 217)}...' : pBody,
      'body': pBody,
      'tags': pTags.toSet().toList()..sort(),
    });
  }

  // 2. External Links
  if (links.isNotEmpty) {
    final linkLines = <String>[];
    final linkTags = <String>['links', 'contact', 'profiles', 'social'];
    for (final raw in links) {
      if (raw is Map<String, dynamic>) {
        final title = raw['title']?.toString() ?? '';
        final subtitle = raw['subtitle']?.toString() ?? '';
        final url = raw['url']?.toString() ?? '';
        final category = raw['category']?.toString() ?? '';
        linkLines.add('- $title ($category): $subtitle — $url');
        if (title.isNotEmpty) linkTags.add(title.toLowerCase());
        if (category.isNotEmpty) linkTags.add(category.toLowerCase());
      }
    }
    addTags(linkTags);
    documents.add({
      'id': 'links:directory',
      'path': 'about',
      'section': 'links',
      'title': linksJson['modalTitle']?.toString() ?? 'External Links',
      'summary':
          linksJson['modalSubtitle']?.toString() ?? 'Public profiles and contact links.',
      'body': linkLines.join('\n'),
      'tags': linkTags.toSet().toList()..sort(),
    });
  }

  // 3. Career
  final careerTitle = careerJson['title']?.toString() ?? 'Career & Experience';
  final careerSubtitle = careerJson['subtitle']?.toString() ?? '';
  siteMap.add({
    'path': 'career',
    'section': 'Career',
    'title': careerTitle,
    'description': careerSubtitle,
  });

  if (careerRoles.isNotEmpty) {
    if (careerMetrics.isNotEmpty) {
      final metricsSummary = careerMetrics
          .whereType<Map<String, dynamic>>()
          .map((m) => '${m['value']} ${m['label']}')
          .join(' | ');
      final metricTags = ['career', 'cv', 'resume', 'experience', 'metrics'];
      addTags(metricTags);
      documents.add({
        'id': 'career:summary',
        'path': 'career',
        'section': 'career',
        'title': careerTitle,
        'summary': careerSubtitle,
        'body': 'Key metrics: $metricsSummary',
        'tags': metricTags,
      });
    }

    for (var i = 0; i < careerRoles.length; i++) {
      final raw = careerRoles[i];
      if (raw is! Map<String, dynamic>) continue;
      final role = raw['role']?.toString() ?? '';
      final company = raw['company']?.toString() ?? '';
      final period = raw['period']?.toString() ?? '';
      final location = raw['location']?.toString() ?? '';
      final summary = raw['summary']?.toString() ?? '';
      final achievements = _stringList(raw['achievements']);
      final skills = _stringList(raw['skills']);

      final roleTags = <String>[
        'career',
        'cv',
        'resume',
        'experience',
        ...skills.map((s) => s.toLowerCase()),
      ];
      addTags(roleTags);

      final bodyLines = <String>[
        if (summary.isNotEmpty) summary,
        if (achievements.isNotEmpty)
          'Achievements:\n${achievements.map((a) => '- $a').join('\n')}',
        if (skills.isNotEmpty) 'Skills: ${skills.join(', ')}',
      ];

      final periodWithLocation =
          location.isNotEmpty ? '$period, $location' : period;
      documents.add({
        'id': 'career:role-$i',
        'path': 'career',
        'section': 'career',
        'title': '$role — $company ($periodWithLocation)',
        'summary': summary,
        'body': bodyLines.join('\n\n'),
        'tags': roleTags.toSet().toList()..sort(),
      });
    }
  }

  final educationList = (careerJson['education'] as List<dynamic>?) ?? const [];
  if (educationList.isNotEmpty) {
    final eduLines = educationList.whereType<Map<String, dynamic>>().map((e) {
      final details = e['details']?.toString().trim() ?? '';
      return '- ${e['field']} at ${e['institution']} (${e['period']})${details.isNotEmpty ? ': $details' : ''}';
    }).join('\n');
    final eduTags = ['career', 'education', 'university', 'agh', 'cybersecurity'];
    addTags(eduTags);
    documents.add({
      'id': 'career:education',
      'path': 'career',
      'section': 'career',
      'title': 'Education — AGH University of Science and Technology',
      'summary': 'Cybersecurity and Informatics & Econometrics at AGH University of Science and Technology in Cracow.',
      'body': eduLines,
      'tags': eduTags,
    });
  }

  final certsList =
      (careerJson['certifications'] as List<dynamic>?) ?? const [];
  if (certsList.isNotEmpty) {
    final certLines = certsList.whereType<Map<String, dynamic>>().map((c) {
      final issuer = c['issuer']?.toString().trim() ?? '';
      return '- ${c['title']}${issuer.isNotEmpty ? ' ($issuer)' : ''} — ${c['date']}';
    }).join('\n');
    final certTags = [
      'career',
      'certifications',
      'istqb',
      'scrum',
      'agile',
      'prince2',
    ];
    addTags(certTags);
    documents.add({
      'id': 'career:certifications',
      'path': 'career',
      'section': 'career',
      'title': 'Certifications (ISTQB, Scrum, PRINCE2, AgilePM)',
      'summary':
          'Four ISTQB certifications (including Advanced Agile Technical Tester & Performance Testing), plus Scrum Master, PRINCE2, and AgilePM.',
      'body': certLines,
      'tags': certTags,
    });
  }

  // 4. Projects
  final projectsTitle = projectsJson['title']?.toString() ?? 'Projects';
  final projectsSubtitle = projectsJson['subtitle']?.toString() ?? '';
  siteMap.add({
    'path': 'projects',
    'section': 'Projects',
    'title': projectsTitle,
    'description': projectsSubtitle,
  });

  for (final raw in projects) {
    if (raw is! Map<String, dynamic>) continue;
    final slug = raw['slug']?.toString() ?? '';
    final title = raw['title']?.toString() ?? '';
    final shortDescription = raw['shortDescription']?.toString() ?? '';
    final status = raw['status']?.toString() ?? '';
    final year = raw['year']?.toString() ?? '';
    final techStack = _stringList(raw['techStack']);
    final highlights = _stringList(raw['highlights']);
    final overview = raw['overview']?.toString() ?? '';
    final architectureNotes = raw['architectureNotes']?.toString() ?? '';
    final repoUrl = raw['repoUrl']?.toString() ?? '';
    final mdPath = raw['markdownFile']?.toString().trim() ?? '';
    final mdContent =
        mdPath.isNotEmpty && File(mdPath).existsSync()
            ? (await File(mdPath).readAsString()).trim()
            : '';

    final path = 'projects/$slug';
    siteMap.add({
      'path': path,
      'section': 'Projects',
      'title': title,
      'description': shortDescription,
    });

    final projectTags = <String>[
      'projects',
      slug.toLowerCase(),
      ...techStack.map((t) => t.toLowerCase()),
    ];
    addTags(projectTags);

    final bodyParts = <String>[
      if (overview.isNotEmpty) overview,
      if (highlights.isNotEmpty)
        'Key outcomes:\n${highlights.map((h) => '- $h').join('\n')}',
      if (architectureNotes.isNotEmpty) 'Architecture: $architectureNotes',
      if (mdContent.isNotEmpty) mdContent,
      if (status.isNotEmpty || year.isNotEmpty)
        'Status: ${[status, year].where((s) => s.isNotEmpty).join(' • ')}',
      if (techStack.isNotEmpty) 'Tech stack: ${techStack.join(', ')}',
      if (repoUrl.isNotEmpty) 'Repository: $repoUrl',
    ];

    documents.add({
      'id': 'project:$slug',
      'path': path,
      'section': 'projects',
      'title': title,
      'summary': shortDescription,
      'body': bodyParts.join('\n\n'),
      'tags': projectTags.toSet().toList()..sort(),
    });
  }

  // 5. Articles
  final articlesTitle = articlesJson['title']?.toString() ?? 'Articles';
  final articlesSubtitle = articlesJson['subtitle']?.toString() ?? '';
  siteMap.add({
    'path': 'articles',
    'section': 'Articles',
    'title': articlesTitle,
    'description': articlesSubtitle,
  });

  for (final raw in articles) {
    if (raw is! Map<String, dynamic>) continue;
    final slug = raw['slug']?.toString() ?? '';
    final title = raw['title']?.toString() ?? '';
    final summary = raw['summary']?.toString() ?? '';
    final publishedDate = raw['publishedDate']?.toString() ?? '';
    final readTime = raw['readTime']?.toString() ?? '';
    final tags = _stringList(raw['tags']);
    final mdPath = raw['markdownFile']?.toString().trim() ?? '';
    final mdContent =
        mdPath.isNotEmpty && File(mdPath).existsSync()
            ? (await File(mdPath).readAsString()).trim()
            : '';

    final sections = (raw['sections'] as List<dynamic>?) ?? const [];
    final sectionsText = sections
        .whereType<Map<String, dynamic>>()
        .map((s) => '${s['heading']}\n${s['body']}')
        .join('\n\n');

    final path = 'articles/$slug';
    siteMap.add({
      'path': path,
      'section': 'Articles',
      'title': title,
      'description': summary,
    });

    final articleTags = <String>[
      'articles',
      'writing',
      slug.toLowerCase(),
      ...tags.map((t) => t.toLowerCase()),
    ];
    addTags(articleTags);

    final bodyParts = <String>[
      if (readTime.isNotEmpty) 'Reading time: $readTime',
      if (mdContent.isNotEmpty) mdContent,
      if (sectionsText.isNotEmpty) sectionsText,
    ];

    documents.add({
      'id': 'article:$slug',
      'path': path,
      'section': 'articles',
      'title': title,
      'summary': summary,
      'body': bodyParts.join('\n\n'),
      'tags': articleTags.toSet().toList()..sort(),
      'updatedAt': publishedDate,
    });
  }

  // 6. History
  final historyTitle =
      historyJson['title']?.toString() ?? 'History & Recent Updates';
  final historySubtitle = historyJson['subtitle']?.toString() ?? '';
  siteMap.add({
    'path': 'history',
    'section': 'History',
    'title': historyTitle,
    'description': historySubtitle,
  });

  for (final raw in historyEntries) {
    if (raw is! Map<String, dynamic>) continue;
    final id = raw['id']?.toString() ?? '';
    final date = raw['date']?.toString() ?? '';
    final category = raw['category']?.toString() ?? '';
    final title = raw['title']?.toString() ?? '';
    final summary = raw['summary']?.toString() ?? '';
    final details = raw['details']?.toString() ?? '';
    final relatedPath = raw['relatedPath']?.toString().trim();

    final entryTags = <String>[
      'history',
      'updates',
      if (category.isNotEmpty) category.toLowerCase(),
    ];
    addTags(entryTags);

    final historyHeader = category.isNotEmpty
        ? '$date · $category — $title'
        : '$date — $title';
    documents.add({
      'id': 'history:$id',
      'path': (relatedPath != null && relatedPath.isNotEmpty)
          ? relatedPath
          : 'history',
      'section': 'history',
      'title': historyHeader,
      'summary': summary,
      'body': [
        if (summary.isNotEmpty) summary,
        if (details.isNotEmpty) details,
      ].join('\n\n'),
      'tags': entryTags.toSet().toList()..sort(),
      'updatedAt': date,
    });
  }

  final recentCommits = await _readRecentCommits(limit: 20);
  final commitSha = Platform.environment['GITHUB_SHA'] ??
      (recentCommits.isNotEmpty ? recentCommits.first['sha'] : 'local');
  final repository =
      Platform.environment['GITHUB_REPOSITORY'] ?? 'kjnowicki/kjnowicki-site';

  final sortedTags = tagSet.toList()..sort();

  final payload = <String, dynamic>{
    'schemaVersion': '2.0',
    'generatedAt': DateTime.now().toUtc().toIso8601String(),
    'repository': repository,
    'commitSha': commitSha,
    'owner': ownerName,
    'role': ownerTagline,
    'availableTags': sortedTags,
    'siteMap': siteMap,
    'documents': documents,
    'history': historyEntries,
    'recentCommits': recentCommits,
  };

  final outputFile = File('content/knowledge_base.json');
  const encoder = JsonEncoder.withIndent('  ');
  await outputFile.writeAsString('${encoder.convert(payload)}\n');
  stdout.writeln(
    'Generated ${outputFile.path} (schema v2.0: '
    '${documents.length} documents, '
    '${sortedTags.length} tags, '
    '${siteMap.length} routes, '
    '${historyEntries.length} history entries, '
    '${recentCommits.length} git commits).',
  );

  if (!shouldPush) {
    stdout.writeln('Skipping remote push (run with --push to sync to KB_API_URL).');
    return;
  }

  final apiUrl = (Platform.environment['KB_API_URL'] ?? '').trim();
  final apiKey = (Platform.environment['KB_API_KEY'] ?? '').trim();

  if (apiUrl.isEmpty) {
    stdout.writeln(
      'KB_API_URL secret is not configured yet — completed in dry-run mode. '
      'Add KB_API_URL (and optionally KB_API_KEY) in GitHub repository secrets '
      'to enable live syncing.',
    );
    return;
  }

  final uri = Uri.parse(apiUrl);
  final client = HttpClient();
  try {
    final request = await client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    request.headers.set('Accept', 'application/json');
    if (apiKey.isNotEmpty) {
      request.headers.set('Authorization', 'Bearer $apiKey');
    }
    request.write(jsonEncode(payload));

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode >= 200 && response.statusCode < 300) {
      stdout.writeln(
        'Successfully synced knowledge base to $apiUrl '
        '(HTTP ${response.statusCode}).',
      );
    } else {
      stderr.writeln(
        'Knowledge base sync failed with HTTP ${response.statusCode}: '
        '$responseBody',
      );
      exitCode = 1;
    }
  } finally {
    client.close();
  }
}

Future<Map<String, dynamic>> _readJson(String path) async {
  final file = File(path);
  if (!file.existsSync()) {
    throw StateError('Required content file not found: $path');
  }
  final decoded = jsonDecode(await file.readAsString());
  if (decoded is! Map<String, dynamic>) {
    throw StateError('Content file must be a JSON object: $path');
  }
  return decoded;
}

List<String> _stringList(dynamic value) {
  if (value is! List) return const [];
  return value.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
}

Future<List<Map<String, String>>> _readRecentCommits({int limit = 20}) async {
  try {
    final result = await Process.run(
      'git',
      [
        'log',
        '-n',
        '$limit',
        '--date=iso-strict',
        '--pretty=format:%H%x1f%ad%x1f%s',
      ],
    );

    if (result.exitCode != 0) return [];

    final stdoutText = (result.stdout as String).trim();
    if (stdoutText.isEmpty) return [];

    final commits = <Map<String, String>>[];
    for (final line in stdoutText.split('\n')) {
      final parts = line.split('\x1f');
      if (parts.length >= 3) {
        commits.add({
          'sha': parts[0].trim(),
          'date': parts[1].trim(),
          'message': parts[2].trim(),
        });
      }
    }
    return commits;
  } catch (_) {
    return [];
  }
}
