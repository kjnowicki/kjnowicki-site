import 'dart:convert';
import 'dart:io';

/// Compiles website knowledge (History updates, site map & subpage metadata,
/// and recent git commit activity) into `content/knowledge_base.json` and
/// optionally pushes the snapshot to the external Knowledge Base API.
///
/// Usage:
///   dart run tool/sync_knowledge_base.dart [--push] [--dry-run]
///
/// Environment variables (for --push):
///   KB_API_URL  - Target HTTPS endpoint accepting JSON POST payloads
///   KB_API_KEY  - Optional Bearer token for authenticating against KB_API_URL
Future<void> main(List<String> args) async {
  final shouldPush = args.contains('--push') && !args.contains('--dry-run');
  final historyFile = File('content/history.json');

  if (!historyFile.existsSync()) {
    stderr.writeln('Error: content/history.json not found.');
    exitCode = 1;
    return;
  }

  final historyData =
      jsonDecode(await historyFile.readAsString()) as Map<String, dynamic>;

  final recentCommits = await _readRecentCommits(limit: 20);
  final commitSha = Platform.environment['GITHUB_SHA'] ??
      (recentCommits.isNotEmpty ? recentCommits.first['sha'] : 'local');
  final repository =
      Platform.environment['GITHUB_REPOSITORY'] ?? 'kjnowicki/kjnowicki-site';

  final payload = <String, dynamic>{
    'schemaVersion': '1.0',
    'generatedAt': DateTime.now().toUtc().toIso8601String(),
    'repository': repository,
    'commitSha': commitSha,
    'owner': historyData['owner'] ?? 'Krzysztof Nowicki',
    'role': historyData['role'] ?? 'QA Tech Lead, problem solver',
    'siteMap': _siteRoutesSnapshot(),
    'history': historyData['entries'] ?? <dynamic>[],
    'recentCommits': recentCommits,
  };

  final outputFile = File('content/knowledge_base.json');
  const encoder = JsonEncoder.withIndent('  ');
  await outputFile.writeAsString('${encoder.convert(payload)}\n');
  stdout.writeln(
    'Generated ${outputFile.path} '
    '(${(payload['history'] as List).length} history entries, '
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

List<Map<String, String>> _siteRoutesSnapshot() {
  return const [
    {
      'path': 'about',
      'section': 'About me',
      'description':
          'Background, QA philosophy, problem-solving principles, and core toolbox.',
    },
    {
      'path': 'career',
      'section': 'Career',
      'description':
          'Interactive CV timeline across QA Engineering, Automation, and QA Tech Leadership.',
    },
    {
      'path': 'projects',
      'section': 'Projects',
      'description': 'Selected QA engineering tools and platforms with dedicated subpages.',
    },
    {
      'path': 'projects/sentinel-qa-platform',
      'section': 'Projects',
      'description':
          'Unified quality gate dashboard aggregating E2E, contract, and performance signals.',
    },
    {
      'path': 'projects/flaky-test-radar',
      'section': 'Projects',
      'description':
          'CLI and GitHub Action fingerprinting nondeterministic tests and tracking stability SLOs.',
    },
    {
      'path': 'projects/api-contract-guardian',
      'section': 'Projects',
      'description':
          'OpenAPI diffing and consumer-driven contract verifier preventing breaking changes.',
    },
    {
      'path': 'projects/kjnowicki-site',
      'section': 'Projects',
      'description':
          'Flutter Web personal site with radial section theming and chat knowledge base.',
    },
    {
      'path': 'articles',
      'section': 'Articles',
      'description': 'Technical articles and essays on quality engineering.',
    },
    {
      'path': 'articles/taming-flaky-e2e-suites',
      'section': 'Articles',
      'description':
          'Practical framework for classifying nondeterminism and setting quarantine SLAs.',
    },
    {
      'path': 'articles/qa-tech-lead-playbook',
      'section': 'Articles',
      'description':
          'Shifting quality upstream through architecture reviews, risk-based testing, and metrics.',
    },
    {
      'path': 'articles/shift-left-without-burnout',
      'section': 'Articles',
      'description':
          'Balancing developer-owned automation with specialized exploratory testing.',
    },
    {
      'path': 'articles/observability-in-test-pipelines',
      'section': 'Articles',
      'description':
          'Applying traces, structured logs, and SLOs to CI/CD test infrastructure.',
    },
    {
      'path': 'history',
      'section': 'History',
      'description': 'Recent updates about this website, talks, milestones, and personal news.',
    },
  ];
}
