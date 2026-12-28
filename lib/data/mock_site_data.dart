import 'package:flutter/material.dart';
import '../models/site_models.dart';

class MockSiteData {
  MockSiteData._();

  static const String ownerName = 'Krzysztof Nowicki';
  static const String ownerTagline = 'QA Tech Lead, problem solver';

  static const List<ExternalLinkItem> externalLinks = [
    ExternalLinkItem(
      title: 'GitHub',
      subtitle: 'Open-source QA tooling, test harnesses & side projects',
      url: 'https://github.com/kjnowicki',
      icon: Icons.code_rounded,
      category: 'Code',
    ),
    ExternalLinkItem(
      title: 'LinkedIn',
      subtitle: 'Professional profile, recommendations & QA leadership',
      url: 'https://www.linkedin.com/in/kjnowicki',
      icon: Icons.work_outline_rounded,
      category: 'Network',
    ),
    ExternalLinkItem(
      title: 'X / Twitter',
      subtitle: 'Short notes on quality engineering, CI speed & debugging',
      url: 'https://x.com/kjnowicki',
      icon: Icons.alternate_email_rounded,
      category: 'Social',
    ),
    ExternalLinkItem(
      title: 'Dev.to / Medium',
      subtitle: 'Cross-posted essays on test architecture and team rituals',
      url: 'https://dev.to/kjnowicki',
      icon: Icons.article_outlined,
      category: 'Writing',
    ),
    ExternalLinkItem(
      title: 'Email',
      subtitle: 'hello@kjnowicki.dev — direct contact for consulting or talks',
      url: 'mailto:hello@kjnowicki.dev',
      icon: Icons.mail_outline_rounded,
      category: 'Direct',
    ),
  ];

  static const List<ProjectItem> projects = [
    ProjectItem(
      slug: 'sentinel-qa-platform',
      title: 'Sentinel QA Platform',
      shortDescription:
          'Unified quality gate dashboard aggregating E2E, contract, and performance test signals across microservices in real time.',
      status: 'Active',
      year: '2026',
      techStack: ['Flutter Web', 'Dart', 'Go', 'Playwright', 'PostgreSQL', 'GitHub Actions'],
      highlights: [
        'Cut release sign-off cycle from 4 hours to 18 minutes across 14 services.',
        'Correlates test failures directly with recent commits and OpenTelemetry traces.',
        'Self-service flakiness quarantine with automated Jira & Slack notifications.',
      ],
      overview:
          'Sentinel QA Platform started as an internal painkiller for distributed release trains where engineers had to inspect five separate CI pipelines before shipping. It ingests JUnit/Allure/k6 artifacts over webhooks and turns raw logs into actionable release confidence scores.',
      architectureNotes:
          'Built around an event-driven ingestion worker in Go, storing normalized test run fingerprints in PostgreSQL with materialized flakiness windows. The web console streams live run status updates over WebSockets.',
      repoUrl: 'https://github.com/kjnowicki/sentinel-qa-platform',
    ),
    ProjectItem(
      slug: 'flaky-test-radar',
      title: 'Flaky Test Radar',
      shortDescription:
          'CLI and GitHub Action that fingerprints nondeterministic UI & API tests, isolates root causes, and tracks stability SLOs.',
      status: 'Active',
      year: '2025–2026',
      techStack: ['TypeScript', 'Node.js', 'GitHub Actions', 'Playwright', 'SQLite'],
      highlights: [
        'Reduced CI retry noise by 68% within the first 6 weeks of rollout.',
        'Detects race conditions, shared-state pollution, and timing-sensitive selectors.',
        'Posts concise PR summaries only when a newly introduced test shows variance.',
      ],
      overview:
          'Flaky tests silently erode developer trust in automation. Flaky Test Radar runs targeted stress-reruns on changed specs in PRs, clusters stack traces by failure signature, and tracks team-level stability budgets.',
      architectureNotes:
          'Uses AST inspection to link test titles to owning CODEOWNERS and pushes nightly stability snapshots into an embedded SQLite analytics ledger.',
      repoUrl: 'https://github.com/kjnowicki/flaky-test-radar',
    ),
    ProjectItem(
      slug: 'api-contract-guardian',
      title: 'API Contract Guardian',
      shortDescription:
          'Schema diffing and consumer-driven contract verifier preventing breaking HTTP & gRPC changes before merge.',
      status: 'Maintained',
      year: '2025',
      techStack: ['Python', 'OpenAPI 3.1', 'Pact', 'Docker', 'FastAPI'],
      highlights: [
        'Eliminated cross-team staging regressions caused by unannounced payload changes.',
        'Spins up ephemeral mock providers for frontend & mobile teams in under 10 seconds.',
        'Generates human-readable breaking-change impact tables right in pull requests.',
      ],
      overview:
          'When mobile, web, and backend teams ship on independent cadences, full-stack staging environments become a permanent bottleneck. API Contract Guardian enforces consumer contracts at PR time while auto-generating deterministic sandboxes.',
      architectureNotes:
          'Combines OpenAPI structural diffing with replayable consumer contract packs packaged as OCI artifacts.',
      repoUrl: 'https://github.com/kjnowicki/api-contract-guardian',
    ),
    ProjectItem(
      slug: 'kjnowicki-site',
      title: 'kjnowicki.dev Interactive Hub',
      shortDescription:
          'This very Flutter Web personal site featuring a query-assisted chat interface, radial ambient theming, and an automated knowledge-base workflow.',
      status: 'In Progress',
      year: '2026',
      techStack: ['Flutter Web', 'GoRouter', 'GitHub Actions', 'Knowledge Base API'],
      highlights: [
        'Custom dark-ambient theme with graceful radial color transitions per section.',
        'Expandable 4-quadrant bottom navigation hub supporting desktop hover and mobile tap.',
        'Automated GitHub Actions workflow syncing History and site content to the chat knowledge base.',
      ],
      overview:
          'Designed to feel less like a static resume PDF and more like a calm, focused command center. Visitors can browse by section or ask quick questions directly from the home chat box.',
      architectureNotes:
          'Single-shell Flutter Web application powered by GoRouter ShellRoute, custom Canvas semicircular navigation controls, and a decoupled Chat API client.',
      repoUrl: 'https://github.com/kjnowicki/kjnowicki-site',
    ),
  ];

  static const List<ArticleItem> articles = [
    ArticleItem(
      slug: 'taming-flaky-e2e-suites',
      title: 'Taming Flaky E2E Suites Without Freezing Feature Delivery',
      summary:
          'A practical framework for classifying nondeterminism, setting quarantine SLAs, and rebuilding engineer trust in automated checks.',
      publishedDate: '2026-11-14',
      readTime: '7 min read',
      tags: ['E2E Testing', 'Reliability', 'CI/CD'],
      sections: [
        ArticleSection(
          heading: 'Why retries mask the real cost',
          body:
              'Adding three blind retries to every browser test makes red builds look green on paper while silently multiplying CI wait times and masking genuine race conditions in production code. The first rule of stabilizing a suite is measuring first-attempt pass rate separately from final pass rate.',
        ),
        ArticleSection(
          heading: 'The 48-hour quarantine rule',
          body:
              'When a test flakes twice in 24 hours without an underlying product outage, move it immediately out of the blocking PR gate into a nightly diagnostic lane—with a mandatory owner and expiration date. Unowned quarantine buckets become test graveyards; time-boxed quarantine forces real root-cause fixes.',
        ),
        ArticleSection(
          heading: 'Designing deterministic test boundaries',
          body:
              'Replace arbitrary sleeps with explicit network/state assertions, isolate test tenants per worker, and push heavy permutation coverage down to fast API and component tests so your browser suite stays lean, surgical, and trustworthy.',
        ),
      ],
    ),
    ArticleItem(
      slug: 'qa-tech-lead-playbook',
      title: 'The QA Tech Lead Playbook: From Bug Finder to Force Multiplier',
      summary:
          'How QA Tech Leads shift quality upstream through architecture reviews, risk-based testing, and pragmatic metrics.',
      publishedDate: '2026-09-02',
      readTime: '9 min read',
      tags: ['Leadership', 'Quality Strategy', 'Engineering Culture'],
      sections: [
        ArticleSection(
          heading: 'Quality is an architectural property',
          body:
              'The cheapest bugs are the ones prevented during RFC review—when you ask what happens if a webhook arrives twice, or how a schema migration behaves during rolling deploys. A QA Tech Lead belongs at the design table before the first line of code is written.',
        ),
        ArticleSection(
          heading: 'Metrics that help vs. metrics that backfire',
          body:
              'Counting bugs filed per QA engineer incentivizes noise. Measuring change failure rate, mean time to diagnose a regression, and PR feedback latency aligns QA and development around the same outcome: shipping valuable software confidently.',
        ),
        ArticleSection(
          heading: 'Coaching over gatekeeping',
          body:
              'Build crisp test helpers, fixtures, and local sandbox scripts so developers genuinely enjoy writing tests. When good tooling lowers friction, quality stops being a bottleneck at the end of the sprint.',
        ),
      ],
    ),
    ArticleItem(
      slug: 'shift-left-without-burnout',
      title: 'Shift-Left Testing Without Burning Out Your Engineers',
      summary:
          'Balancing developer-owned automation with specialized exploratory testing, observability, and smart test pyramids.',
      publishedDate: '2026-06-19',
      readTime: '6 min read',
      tags: ['Shift-Left', 'Testing Pyramid', 'DevEx'],
      sections: [
        ArticleSection(
          heading: 'Shift-left does not mean dumping everything on devs',
          body:
              'Teams fail at shift-left when leadership removes QA support and simply adds test checklists to every ticket. True shift-left pairs developers with QA specialists who build the test infrastructure, define risk models, and tackle deep exploratory testing.',
        ),
        ArticleSection(
          heading: 'Fast feedback loops win',
          body:
              'If a pull request check takes 35 minutes, developers context-switch and quality suffers. Keep PR checks under 8 minutes by combining targeted unit, contract, and smoke tests, while scheduling exhaustive cross-browser and load matrices asynchronously.',
        ),
      ],
    ),
    ArticleItem(
      slug: 'observability-in-test-pipelines',
      title: 'Treating Test Pipelines Like Production Systems',
      summary:
          'Applying traces, structured logs, and SLOs to CI/CD test infrastructure so debugging failures takes seconds, not hours.',
      publishedDate: '2026-03-28',
      readTime: '8 min read',
      tags: ['Observability', 'OpenTelemetry', 'DevOps'],
      sections: [
        ArticleSection(
          heading: 'Every failing test should tell a complete story',
          body:
              'A bare assertion error like "expected 200, got 500" wastes hours of investigation. Propagate a unique test-run correlation ID in every HTTP header so failing tests link directly to backend traces, database queries, and browser network HARs.',
        ),
        ArticleSection(
          heading: 'Monitoring test infrastructure health',
          body:
              'Track container startup latency, fixture seeding duration, and browser crash rates with the same discipline you apply to production services. Fast, reliable CI is a superpower for every engineer in the organization.',
        ),
      ],
    ),
  ];

  static const List<HistoryEntry> historyEntries = [
    HistoryEntry(
      id: '2026-12-22-site-launch',
      date: '2026-12-22',
      title: 'Initialized new Flutter Web personal site & interactive chat shell',
      category: 'Site Update',
      summary:
          'Launched the new dark-theme concept with radial subpage lighting, semicircular 4-section navigation, and query-assisted chat.',
      details:
          'Rebuilt kjnowicki.dev from scratch in Flutter Web. Added the persistent bottom navigation fan (About me, Career, Projects, Articles), subpage link preview tooltips in chat responses, and a GitHub Actions pipeline to sync site updates into the external knowledge base.',
      relatedPath: 'projects/kjnowicki-site',
    ),
    HistoryEntry(
      id: '2026-11-14-flaky-article',
      date: '2026-11-14',
      title: 'Published guide on taming flaky E2E test suites',
      category: 'Personal',
      summary:
          'Wrote up the 48-hour quarantine model and first-attempt reliability tracking used across our release pipelines.',
      details:
          'After mentoring three product squads through CI reliability turnarounds this autumn, I distilled the exact practices that stuck into a concise field guide.',
      relatedPath: 'articles/taming-flaky-e2e-suites',
    ),
    HistoryEntry(
      id: '2026-10-03-sentinel-v2',
      date: '2026-10-03',
      title: 'Sentinel QA Platform v2.0 rolled out to 14 microservices',
      category: 'Milestone',
      summary:
          'Introduced live OpenTelemetry trace correlation and automated release readiness scoring.',
      details:
          'Release sign-off dropped to under 20 minutes and cross-team incident triage now jumps straight from a failing assertion to the exact backend span.',
      relatedPath: 'projects/sentinel-qa-platform',
    ),
    HistoryEntry(
      id: '2026-08-18-qa-conference-talk',
      date: '2026-08-18',
      title: 'Spoke at Quality Engineering Summit on pragmatic QA leadership',
      category: 'Personal',
      summary:
          'Shared lessons on coaching engineering teams, risk-based testing, and staying calm during high-stakes releases.',
      details:
          'Presented live demos of contract verification and flakiness budgeting, followed by a Q&A on growing from Senior QA Engineer to QA Tech Lead.',
      relatedPath: 'articles/qa-tech-lead-playbook',
    ),
    HistoryEntry(
      id: '2026-05-10-kb-pipeline-design',
      date: '2026-05-10',
      title: 'Designed automated Knowledge Base sync workflow for this site',
      category: 'Site Update',
      summary:
          'Defined how repository history and site content compile into a structured knowledge snapshot for the chat backend.',
      details:
          'Every time History entries, projects, or articles change on main, GitHub Actions packages a normalized JSON knowledge base and syncs it to the external Q&A service.',
    ),
  ];

  static const List<CareerRole> careerRoles = [
    CareerRole(
      role: 'QA Tech Lead',
      company: 'Nordic FinTech Systems (Mock)',
      period: '2023 — Present',
      location: 'Warsaw / Hybrid',
      summary:
          'Leading quality architecture and a chapter of 8 QA automation engineers across payments, ledger, and merchant onboarding squads.',
      achievements: [
        'Architected unified quality gates (Sentinel QA Platform) reducing release sign-off time by 85%.',
        'Cut production escape rate by 54% YoY via consumer-driven contract testing and risk-based exploratory charters.',
        'Established CI reliability SLOs (>98.5% first-pass stability) and mentored 4 mid-level QAs into senior roles.',
      ],
      skills: ['Quality Architecture', 'Playwright', 'Go / Dart', 'CI/CD', 'OpenTelemetry', 'Mentorship'],
    ),
    CareerRole(
      role: 'Senior QA Automation Engineer',
      company: 'CloudScale Commerce (Mock)',
      period: '2020 — 2023',
      location: 'Remote',
      summary:
          'Owned end-to-end test automation strategy, API contract verification, and performance load testing for a high-throughput e-commerce platform.',
      achievements: [
        'Migrated legacy Selenium suite to parallelized Playwright + API setup fixtures, shrinking run time from 65m to 9m.',
        'Built k6 peak-traffic simulations validating Black Friday readiness at 12,000 RPS.',
        'Partnered with backend leads to introduce ephemeral PR preview environments.',
      ],
      skills: ['Playwright', 'TypeScript', 'k6 Performance', 'Docker', 'REST & GraphQL', 'GitHub Actions'],
    ),
    CareerRole(
      role: 'QA Engineer',
      company: 'PixelCraft Software House (Mock)',
      period: '2017 — 2020',
      location: 'Gdańsk, Poland',
      summary:
          'Delivered exploratory, API, and mobile/web automated testing across fintech, healthcare, and logistics client engagements.',
      achievements: [
        'Introduced structured API test suites and automated smoke checks for 6 client products.',
        'Created internal bug-triage and root-cause analysis guidelines adopted company-wide.',
      ],
      skills: ['Exploratory Testing', 'Postman / Newman', 'Python', 'SQL', 'Agile QA'],
    ),
  ];

  static const List<String> aboutHighlights = [
    '9+ years helping software teams ship resilient products without sacrificing engineering velocity.',
    'Specializes in turning chaotic, slow, flaky test suites into fast, high-signal quality systems.',
    'Approaches QA as an engineering & systems-thinking discipline: design reviews, observability, automation, and human curiosity.',
    'Calm under production pressure—focused on clear triage, blast-radius containment, and blameless postmortems.',
  ];

  static const List<MapEntry<String, List<String>>> skillGroups = [
    MapEntry('Quality & Strategy', [
      'Risk-Based Testing',
      'Shift-Left Architecture',
      'Exploratory Testing',
      'Release Quality Gates',
      'Incident Triage & Postmortems',
    ]),
    MapEntry('Automation & Tooling', [
      'Playwright / WebDriver',
      'API & Contract Testing (OpenAPI, Pact)',
      'Performance Testing (k6)',
      'Flutter / Dart',
      'TypeScript & Python',
    ]),
    MapEntry('Infrastructure & DevEx', [
      'GitHub Actions / CI Pipelines',
      'Docker & Ephemeral Environments',
      'OpenTelemetry & Observability',
      'PostgreSQL & SQL Debugging',
      'Test Data Isolation',
    ]),
  ];

  /// Predefined queries suggested as the user types (no AI involved in suggestions).
  /// First 4 match the concept screenshot verbatim.
  static const List<PredefinedQuery> predefinedQueries = [
    PredefinedQuery(
      question: 'What projects are you working on right now?',
      keywords: ['projects', 'working', 'building', 'current', 'now', 'portfolio', 'code'],
      featured: true,
      mockAnswer:
          'Right now I am focused on two main initiatives:\n\n'
          '1. [Sentinel QA Platform](projects/sentinel-qa-platform) — a unified quality gate dashboard that aggregates E2E, contract, and performance test signals with live trace correlation.\n'
          '2. [kjnowicki.dev Interactive Hub](projects/kjnowicki-site) — this Flutter Web site and its automated knowledge-base sync workflow.\n\n'
          'I also actively maintain [Flaky Test Radar](projects/flaky-test-radar) for stabilizing CI pipelines. Click any project link above to preview it and open it in a new page.',
    ),
    PredefinedQuery(
      question: 'Show me your CV',
      keywords: ['cv', 'resume', 'career', 'experience', 'work', 'jobs', 'history', 'roles'],
      featured: true,
      mockAnswer:
          'I have 9+ years in Quality Engineering and currently work as a QA Tech Lead overseeing quality architecture and an 8-person QA chapter.\n\n'
          'Key highlights:\n'
          '• QA Tech Lead (2023–Present): Built [Sentinel QA Platform](projects/sentinel-qa-platform), cutting release sign-off time by 85%.\n'
          '• Senior QA Automation Engineer (2020–2023): Parallelized E2E suites (65m -> 9m) and led 12k RPS load testing.\n'
          '• QA Engineer (2017–2020): Exploratory, API, and mobile/web testing across fintech & healthcare.\n\n'
          'You can explore the full interactive timeline on the [Career page](career) or read my [QA Tech Lead Playbook](articles/qa-tech-lead-playbook).',
    ),
    PredefinedQuery(
      question: 'Tell me something interesting about you',
      keywords: ['interesting', 'about', 'fun', 'personal', 'who', 'hobby', 'yourself', 'bio'],
      featured: true,
      mockAnswer:
          'I treat software debugging a lot like detective work—nothing beats tracing a subtle race condition across three microservices and a browser event loop down to a single missing idempotency key.\n\n'
          'Outside of engineering, I love simplifying messy systems, mentoring engineers into tech leadership, and tinkering with developer experience tools like [Flaky Test Radar](projects/flaky-test-radar).\n\n'
          'Learn more on the [About me](about) page or check recent personal updates in [History](history).',
    ),
    PredefinedQuery(
      question: 'How do you work under pressure?',
      keywords: ['pressure', 'stress', 'incident', 'deadline', 'crisis', 'outage', 'calm', 'production'],
      featured: true,
      mockAnswer:
          'Under pressure—like a critical release blocker or production incident—I slow the room down and structure the problem into three steps:\n\n'
          '1. Contain blast radius first (feature flag, rollback, or mitigation) before hunting for perfection.\n'
          '2. Separate confirmed facts from hypotheses using logs, traces, and reproducible checks.\n'
          '3. Communicate clear status & next checkpoint intervals so stakeholders stay aligned without interrupting debugging.\n\n'
          'Afterwards, I turn the incident into durable guardrails—covered in [Treating Test Pipelines Like Production Systems](articles/observability-in-test-pipelines) and [Shift-Left Testing Without Burnout](articles/shift-left-without-burnout).',
    ),
    PredefinedQuery(
      question: 'How do you handle flaky tests in CI?',
      keywords: ['flaky', 'ci', 'tests', 'e2e', 'playwright', 'automation', 'stability', 'pipeline'],
      featured: false,
      mockAnswer:
          'I track first-attempt pass rates separately from retry pass rates, enforce a strict 48-hour owner-backed quarantine policy, and isolate test state per worker.\n\n'
          'Check out my dedicated article [Taming Flaky E2E Suites](articles/taming-flaky-e2e-suites) and the companion tooling in [Flaky Test Radar](projects/flaky-test-radar).',
    ),
    PredefinedQuery(
      question: 'What articles have you written recently?',
      keywords: ['articles', 'blog', 'writing', 'posts', 'read', 'essays'],
      featured: false,
      mockAnswer:
          'Here are a few recent engineering articles:\n\n'
          '• [Taming Flaky E2E Suites](articles/taming-flaky-e2e-suites)\n'
          '• [The QA Tech Lead Playbook](articles/qa-tech-lead-playbook)\n'
          '• [Shift-Left Testing Without Burnout](articles/shift-left-without-burnout)\n'
          '• [Treating Test Pipelines Like Production Systems](articles/observability-in-test-pipelines)\n\n'
          'Click any title to inspect its description and open it in a new page.',
    ),
    PredefinedQuery(
      question: 'How do you prevent breaking API changes across teams?',
      keywords: ['api', 'contract', 'breaking', 'microservices', 'schema', 'openapi', 'pact'],
      featured: false,
      mockAnswer:
          'By moving compatibility checks from fragile shared staging environments to pull-request time using OpenAPI diffing and consumer-driven contracts.\n\n'
          'You can inspect the full approach in [API Contract Guardian](projects/api-contract-guardian).',
    ),
    PredefinedQuery(
      question: 'What is new on this website?',
      keywords: ['new', 'updates', 'history', 'changelog', 'recent', 'website', 'site'],
      featured: false,
      mockAnswer:
          'The site was just rebuilt in Flutter Web with radial ambient section themes, a hover/tap expandable bottom navigation hub, and an automated GitHub Actions pipeline that keeps this chat knowledge base up to date.\n\n'
          'See all recent site & personal milestones on the [History page](history) or inspect [kjnowicki.dev Interactive Hub](projects/kjnowicki-site).',
    ),
  ];

  /// Registry mapping relative/route subpage paths (e.g. `projects/sentinel-qa-platform`)
  /// to their preview metadata for chat link tooltips.
  static SubpagePreview? findSubpagePreview(String rawPath) {
    final clean = rawPath.trim().replaceFirst(RegExp(r'^/+'), '').toLowerCase();

    for (final p in projects) {
      if (p.relativePath.toLowerCase() == clean) {
        return SubpagePreview(
          path: p.relativePath,
          title: p.title,
          description: p.shortDescription,
          section: SiteSection.projects,
        );
      }
    }

    for (final a in articles) {
      if (a.relativePath.toLowerCase() == clean) {
        return SubpagePreview(
          path: a.relativePath,
          title: a.title,
          description: a.summary,
          section: SiteSection.articles,
        );
      }
    }

    switch (clean) {
      case 'about':
        return const SubpagePreview(
          path: 'about',
          title: 'About Krzysztof Nowicki',
          description:
              'QA Tech Lead & problem solver focused on resilient test architecture, calm incident leadership, and practical engineering craft.',
          section: SiteSection.about,
        );
      case 'career':
        return const SubpagePreview(
          path: 'career',
          title: 'Career & CV',
          description:
              '9+ years across QA Engineering, Senior Test Automation, and QA Tech Leadership with measurable impact on release speed and reliability.',
          section: SiteSection.career,
        );
      case 'projects':
        return const SubpagePreview(
          path: 'projects',
          title: 'Projects',
          description:
              'Selected engineering tools, QA platforms, and open-source projects built to make shipping quality software faster.',
          section: SiteSection.projects,
        );
      case 'articles':
        return const SubpagePreview(
          path: 'articles',
          title: 'Articles',
          description:
              'Field notes and technical guides on E2E stability, QA leadership, shift-left testing, and CI observability.',
          section: SiteSection.articles,
        );
      case 'history':
      case 'blog':
        return const SubpagePreview(
          path: 'history',
          title: 'History & Recent Updates',
          description:
              'Chronological feed of recent website changes, technical milestones, talks, and personal updates.',
          section: SiteSection.history,
        );
      default:
        return null;
    }
  }

  static ProjectItem? findProjectBySlug(String slug) {
    for (final p in projects) {
      if (p.slug == slug) return p;
    }
    return null;
  }

  static ArticleItem? findArticleBySlug(String slug) {
    for (final a in articles) {
      if (a.slug == slug) return a;
    }
    return null;
  }

  /// Filters predefined queries based on user input without AI.
  static List<PredefinedQuery> suggestQueries(String input) {
    final query = input.trim().toLowerCase();
    if (query.isEmpty) {
      return predefinedQueries.where((q) => q.featured).toList();
    }

    final tokens = query
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final scored = <(PredefinedQuery, int)>[];
    for (final item in predefinedQueries) {
      var score = 0;
      final qLower = item.question.toLowerCase();
      if (qLower.contains(query)) {
        score += 10;
      }
      for (final token in tokens) {
        if (qLower.contains(token)) score += 4;
        for (final kw in item.keywords) {
          if (kw == token) {
            score += 6;
          } else if (kw.contains(token) || token.contains(kw)) {
            score += 3;
          }
        }
      }
      if (score > 0) {
        scored.add((item, score));
      }
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.map((e) => e.$1).take(5).toList();
  }
}
