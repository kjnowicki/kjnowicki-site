import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum SiteSection {
  home,
  about,
  career,
  projects,
  articles,
  history,
}

extension SiteSectionStyle on SiteSection {
  String get label {
    switch (this) {
      case SiteSection.home:
        return 'Home';
      case SiteSection.about:
        return 'About me';
      case SiteSection.career:
        return 'Career';
      case SiteSection.projects:
        return 'Projects';
      case SiteSection.articles:
        return 'Articles';
      case SiteSection.history:
        return 'History';
    }
  }

  String get routePath {
    switch (this) {
      case SiteSection.home:
        return '/';
      case SiteSection.about:
        return '/about';
      case SiteSection.career:
        return '/career';
      case SiteSection.projects:
        return '/projects';
      case SiteSection.articles:
        return '/articles';
      case SiteSection.history:
        return '/history';
    }
  }

  Color get fillColor {
    switch (this) {
      case SiteSection.home:
        return AppColors.surface;
      case SiteSection.about:
        return AppColors.blueDark;
      case SiteSection.career:
        return AppColors.brownDark;
      case SiteSection.projects:
        return AppColors.redDark;
      case SiteSection.articles:
        return AppColors.greenDark;
      case SiteSection.history:
        return AppColors.historyDark;
    }
  }

  Color get borderColor {
    switch (this) {
      case SiteSection.home:
        return AppColors.borderBright;
      case SiteSection.about:
        return AppColors.blueBorder;
      case SiteSection.career:
        return AppColors.brownBorder;
      case SiteSection.projects:
        return AppColors.redBorder;
      case SiteSection.articles:
        return AppColors.greenBorder;
      case SiteSection.history:
        return AppColors.historyBorder;
    }
  }

  Color get glowColor {
    switch (this) {
      case SiteSection.home:
        return Colors.transparent;
      case SiteSection.about:
        return AppColors.blueGlow;
      case SiteSection.career:
        return AppColors.brownGlow;
      case SiteSection.projects:
        return AppColors.redGlow;
      case SiteSection.articles:
        return AppColors.greenGlow;
      case SiteSection.history:
        return AppColors.historyGlow;
    }
  }

  static SiteSection fromLocation(String location) {
    final normalized = location.toLowerCase();
    if (normalized.startsWith('/about')) return SiteSection.about;
    if (normalized.startsWith('/career')) return SiteSection.career;
    if (normalized.startsWith('/projects')) return SiteSection.projects;
    if (normalized.startsWith('/articles')) return SiteSection.articles;
    if (normalized.startsWith('/history') || normalized.startsWith('/blog')) {
      return SiteSection.history;
    }
    return SiteSection.home;
  }
}

class SkillGroup {
  const SkillGroup({
    required this.name,
    required this.items,
  });

  final String name;
  final List<String> items;

  factory SkillGroup.fromJson(Map<String, dynamic> json) {
    return SkillGroup(
      name: _str(json['name']),
      items: _strList(json['items']),
    );
  }
}

class ProfilePerspective {
  const ProfilePerspective({
    required this.id,
    required this.title,
    required this.body,
    required this.tags,
  });

  final String id;
  final String title;
  final String body;
  final List<String> tags;

  factory ProfilePerspective.fromJson(Map<String, dynamic> json) {
    return ProfilePerspective(
      id: _str(json['id']),
      title: _str(json['title']),
      body: _str(json['body']),
      tags: _strList(json['tags']),
    );
  }
}

class ProfileData {
  const ProfileData({
    required this.ownerName,
    required this.ownerTagline,
    required this.siteTitle,
    required this.metaDescription,
    required this.aboutTitle,
    required this.aboutSubtitle,
    required this.aboutHeading,
    required this.aboutIntro,
    required this.aboutHighlights,
    required this.perspectives,
    required this.skillGroups,
    required this.languages,
    this.principleTitle = '',
    this.principleQuote = '',
  });

  final String ownerName;
  final String ownerTagline;
  final String siteTitle;
  final String metaDescription;
  final String aboutTitle;
  final String aboutSubtitle;
  final String aboutHeading;
  final String aboutIntro;
  final List<String> aboutHighlights;
  final List<ProfilePerspective> perspectives;
  final List<SkillGroup> skillGroups;
  final List<String> languages;
  final String principleTitle;
  final String principleQuote;

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    final about = (json['about'] as Map<String, dynamic>?) ?? const {};
    final rawGroups = (about['skillGroups'] as List<dynamic>?) ?? const [];
    final rawPerspectives =
        (about['perspectives'] as List<dynamic>?) ?? const [];

    return ProfileData(
      ownerName: _str(json['ownerName'], fallback: 'Krzysztof Nowicki'),
      ownerTagline: _str(json['ownerTagline']),
      siteTitle: _str(
        json['siteTitle'],
        fallback: _str(json['ownerName'], fallback: 'Krzysztof Nowicki'),
      ),
      metaDescription: _str(json['metaDescription']),
      aboutTitle: _str(about['title'], fallback: 'About'),
      aboutSubtitle: _str(about['subtitle']),
      aboutHeading: _str(about['heading']),
      aboutIntro: _str(about['intro']),
      aboutHighlights: _strList(about['highlights']),
      perspectives: rawPerspectives
          .whereType<Map<String, dynamic>>()
          .map(ProfilePerspective.fromJson)
          .where((p) => p.title.isNotEmpty && p.body.isNotEmpty)
          .toList(),
      skillGroups: rawGroups
          .whereType<Map<String, dynamic>>()
          .map(SkillGroup.fromJson)
          .where((g) => g.name.isNotEmpty && g.items.isNotEmpty)
          .toList(),
      languages: _strList(about['languages']),
      principleTitle: _str(about['principleTitle']),
      principleQuote: _str(about['principleQuote']),
    );
  }
}

class ExternalLinkItem {
  const ExternalLinkItem({
    required this.title,
    required this.subtitle,
    required this.url,
    required this.icon,
    required this.category,
  });

  final String title;
  final String subtitle;
  final String url;
  final IconData icon;
  final String category;

  factory ExternalLinkItem.fromJson(Map<String, dynamic> json) {
    return ExternalLinkItem(
      title: _str(json['title']),
      subtitle: _str(json['subtitle']),
      url: _str(json['url']),
      icon: _iconFromKey(_str(json['icon'])),
      category: _str(json['category'], fallback: 'Link'),
    );
  }

  static IconData _iconFromKey(String key) {
    switch (key.toLowerCase()) {
      case 'code':
      case 'github':
        return Icons.code_rounded;
      case 'work':
      case 'linkedin':
        return Icons.work_outline_rounded;
      case 'mail':
      case 'email':
        return Icons.mail_outline_rounded;
      case 'article':
      case 'writing':
      case 'blog':
        return Icons.article_outlined;
      case 'social':
      case 'at':
      case 'x':
        return Icons.alternate_email_rounded;
      case 'globe':
      case 'web':
        return Icons.public_rounded;
      default:
        return Icons.link_rounded;
    }
  }
}

class LinksDirectoryData {
  const LinksDirectoryData({
    required this.modalTitle,
    required this.modalSubtitle,
    required this.links,
  });

  final String modalTitle;
  final String modalSubtitle;
  final List<ExternalLinkItem> links;

  factory LinksDirectoryData.fromJson(Map<String, dynamic> json) {
    final rawLinks = (json['links'] as List<dynamic>?) ?? const [];
    return LinksDirectoryData(
      modalTitle: _str(json['modalTitle'], fallback: 'External Links'),
      modalSubtitle: _str(json['modalSubtitle']),
      links: rawLinks
          .whereType<Map<String, dynamic>>()
          .map(ExternalLinkItem.fromJson)
          .toList(),
    );
  }
}

class CareerMetric {
  const CareerMetric({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  factory CareerMetric.fromJson(Map<String, dynamic> json) {
    return CareerMetric(
      value: _str(json['value']),
      label: _str(json['label']),
    );
  }
}

class CareerRole {
  const CareerRole({
    required this.role,
    required this.company,
    required this.period,
    required this.location,
    required this.summary,
    required this.achievements,
    required this.skills,
  });

  final String role;
  final String company;
  final String period;
  final String location;
  final String summary;
  final List<String> achievements;
  final List<String> skills;

  factory CareerRole.fromJson(Map<String, dynamic> json) {
    return CareerRole(
      role: _str(json['role']),
      company: _str(json['company']),
      period: _str(json['period']),
      location: _str(json['location']),
      summary: _str(json['summary']),
      achievements: _strList(json['achievements']),
      skills: _strList(json['skills']),
    );
  }
}

class EducationItem {
  const EducationItem({
    required this.period,
    required this.field,
    required this.institution,
    required this.details,
  });

  final String period;
  final String field;
  final String institution;
  final String details;

  factory EducationItem.fromJson(Map<String, dynamic> json) {
    return EducationItem(
      period: _str(json['period']),
      field: _str(json['field']),
      institution: _str(json['institution']),
      details: _str(json['details']),
    );
  }
}

class CertificationItem {
  const CertificationItem({
    required this.date,
    required this.title,
    required this.issuer,
  });

  final String date;
  final String title;
  final String issuer;

  factory CertificationItem.fromJson(Map<String, dynamic> json) {
    return CertificationItem(
      date: _str(json['date']),
      title: _str(json['title']),
      issuer: _str(json['issuer']),
    );
  }
}

class CareerData {
  const CareerData({
    required this.title,
    required this.subtitle,
    required this.emptyMessage,
    required this.metrics,
    required this.roles,
    required this.education,
    required this.certifications,
  });

  final String title;
  final String subtitle;
  final String emptyMessage;
  final List<CareerMetric> metrics;
  final List<CareerRole> roles;
  final List<EducationItem> education;
  final List<CertificationItem> certifications;

  factory CareerData.fromJson(Map<String, dynamic> json) {
    final rawMetrics = (json['metrics'] as List<dynamic>?) ?? const [];
    final rawRoles = (json['roles'] as List<dynamic>?) ?? const [];
    final rawEducation = (json['education'] as List<dynamic>?) ?? const [];
    final rawCerts = (json['certifications'] as List<dynamic>?) ?? const [];
    return CareerData(
      title: _str(json['title'], fallback: 'Career & Experience'),
      subtitle: _str(json['subtitle']),
      emptyMessage: _str(
        json['emptyMessage'],
        fallback: 'Career details are currently being updated.',
      ),
      metrics: rawMetrics
          .whereType<Map<String, dynamic>>()
          .map(CareerMetric.fromJson)
          .where((m) => m.value.isNotEmpty && m.label.isNotEmpty)
          .toList(),
      roles: rawRoles
          .whereType<Map<String, dynamic>>()
          .map(CareerRole.fromJson)
          .toList(),
      education: rawEducation
          .whereType<Map<String, dynamic>>()
          .map(EducationItem.fromJson)
          .where((e) => e.field.isNotEmpty)
          .toList(),
      certifications: rawCerts
          .whereType<Map<String, dynamic>>()
          .map(CertificationItem.fromJson)
          .where((c) => c.title.isNotEmpty)
          .toList(),
    );
  }
}

class ProjectItem {
  const ProjectItem({
    required this.slug,
    required this.title,
    required this.shortDescription,
    required this.status,
    required this.year,
    required this.techStack,
    required this.highlights,
    required this.overview,
    required this.architectureNotes,
    this.repoUrl,
    this.liveUrl,
    this.markdownFile,
    this.markdownBody,
  });

  final String slug;
  final String title;
  final String shortDescription;
  final String status;
  final String year;
  final List<String> techStack;
  final List<String> highlights;
  final String overview;
  final String architectureNotes;
  final String? repoUrl;
  final String? liveUrl;
  final String? markdownFile;
  final String? markdownBody;

  String get relativePath => 'projects/$slug';
  String get routePath => '/projects/$slug';

  factory ProjectItem.fromJson(
    Map<String, dynamic> json, {
    String? markdownBody,
  }) {
    return ProjectItem(
      slug: _str(json['slug']),
      title: _str(json['title']),
      shortDescription: _str(json['shortDescription']),
      status: _str(json['status']),
      year: _str(json['year']),
      techStack: _strList(json['techStack']),
      highlights: _strList(json['highlights']),
      overview: _str(json['overview']),
      architectureNotes: _str(json['architectureNotes']),
      repoUrl: _nullableStr(json['repoUrl']),
      liveUrl: _nullableStr(json['liveUrl']),
      markdownFile: _nullableStr(json['markdownFile']),
      markdownBody: markdownBody,
    );
  }
}

class ProjectsData {
  const ProjectsData({
    required this.title,
    required this.subtitle,
    required this.emptyMessage,
    required this.projects,
  });

  final String title;
  final String subtitle;
  final String emptyMessage;
  final List<ProjectItem> projects;
}

class ArticleSection {
  const ArticleSection({
    required this.heading,
    required this.body,
  });

  final String heading;
  final String body;

  factory ArticleSection.fromJson(Map<String, dynamic> json) {
    return ArticleSection(
      heading: _str(json['heading']),
      body: _str(json['body']),
    );
  }
}

class ArticleItem {
  const ArticleItem({
    required this.slug,
    required this.title,
    required this.summary,
    required this.publishedDate,
    required this.readTime,
    required this.tags,
    required this.sections,
    this.markdownFile,
    this.markdownBody,
  });

  final String slug;
  final String title;
  final String summary;
  final String publishedDate;
  final String readTime;
  final List<String> tags;
  final List<ArticleSection> sections;
  final String? markdownFile;
  final String? markdownBody;

  String get relativePath => 'articles/$slug';
  String get routePath => '/articles/$slug';

  factory ArticleItem.fromJson(
    Map<String, dynamic> json, {
    String? markdownBody,
  }) {
    final rawSections = (json['sections'] as List<dynamic>?) ?? const [];
    return ArticleItem(
      slug: _str(json['slug']),
      title: _str(json['title']),
      summary: _str(json['summary']),
      publishedDate: _str(json['publishedDate']),
      readTime: _str(json['readTime']),
      tags: _strList(json['tags']),
      sections: rawSections
          .whereType<Map<String, dynamic>>()
          .map(ArticleSection.fromJson)
          .toList(),
      markdownFile: _nullableStr(json['markdownFile']),
      markdownBody: markdownBody,
    );
  }
}

class ArticlesData {
  const ArticlesData({
    required this.title,
    required this.subtitle,
    required this.emptyMessage,
    required this.articles,
  });

  final String title;
  final String subtitle;
  final String emptyMessage;
  final List<ArticleItem> articles;
}

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.date,
    required this.title,
    required this.category,
    required this.summary,
    required this.details,
    this.relatedPath,
  });

  final String id;
  final String date;
  final String title;
  final String category;
  final String summary;
  final String details;
  final String? relatedPath;

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: _str(json['id']),
      date: _str(json['date']),
      title: _str(json['title']),
      category: _str(json['category'], fallback: 'Update'),
      summary: _str(json['summary']),
      details: _str(json['details']),
      relatedPath: _nullableStr(json['relatedPath']),
    );
  }
}

class HistoryData {
  const HistoryData({
    required this.title,
    required this.subtitle,
    required this.emptyMessage,
    required this.entries,
  });

  final String title;
  final String subtitle;
  final String emptyMessage;
  final List<HistoryEntry> entries;

  factory HistoryData.fromJson(Map<String, dynamic> json) {
    final rawEntries = (json['entries'] as List<dynamic>?) ?? const [];
    return HistoryData(
      title: _str(json['title'], fallback: 'History & Recent Updates'),
      subtitle: _str(json['subtitle']),
      emptyMessage: _str(
        json['emptyMessage'],
        fallback: 'No updates logged yet.',
      ),
      entries: rawEntries
          .whereType<Map<String, dynamic>>()
          .map(HistoryEntry.fromJson)
          .toList(),
    );
  }
}

class PredefinedQuery {
  const PredefinedQuery({
    required this.question,
    required this.keywords,
    required this.tags,
    required this.featured,
    this.requiresSection,
  });

  final String question;
  final List<String> keywords;
  final List<String> tags;
  final bool featured;
  final String? requiresSection;

  factory PredefinedQuery.fromJson(Map<String, dynamic> json) {
    return PredefinedQuery(
      question: _str(json['question']),
      keywords: _strList(json['keywords']),
      tags: _strList(json['tags']),
      featured: json['featured'] == true,
      requiresSection: _nullableStr(json['requiresSection']),
    );
  }
}

class KnowledgeDocument {
  const KnowledgeDocument({
    required this.id,
    required this.path,
    required this.section,
    required this.title,
    required this.summary,
    required this.body,
    required this.tags,
    this.updatedAt,
  });

  final String id;
  final String path;
  final String section;
  final String title;
  final String summary;
  final String body;
  final List<String> tags;
  final String? updatedAt;

  factory KnowledgeDocument.fromJson(Map<String, dynamic> json) {
    return KnowledgeDocument(
      id: _str(json['id']),
      path: _str(json['path']),
      section: _str(json['section']),
      title: _str(json['title']),
      summary: _str(json['summary']),
      body: _str(json['body']),
      tags: _strList(json['tags']),
      updatedAt: _nullableStr(json['updatedAt']),
    );
  }
}

class KnowledgeBaseSnapshot {
  const KnowledgeBaseSnapshot({
    required this.schemaVersion,
    required this.owner,
    required this.role,
    required this.availableTags,
    required this.documents,
  });

  final String schemaVersion;
  final String owner;
  final String role;
  final List<String> availableTags;
  final List<KnowledgeDocument> documents;

  factory KnowledgeBaseSnapshot.fromJson(Map<String, dynamic> json) {
    final rawDocs = (json['documents'] as List<dynamic>?) ?? const [];
    return KnowledgeBaseSnapshot(
      schemaVersion: _str(json['schemaVersion'], fallback: '2.0'),
      owner: _str(json['owner']),
      role: _str(json['role']),
      availableTags: _strList(json['availableTags']),
      documents: rawDocs
          .whereType<Map<String, dynamic>>()
          .map(KnowledgeDocument.fromJson)
          .toList(),
    );
  }
}

class SubpagePreview {
  const SubpagePreview({
    required this.path,
    required this.title,
    required this.description,
    required this.section,
  });

  final String path; // e.g. 'projects/kjnowicki-site'
  final String title;
  final String description;
  final SiteSection section;

  String get routePath => path.startsWith('/') ? path : '/$path';
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.isStreaming = false,
    this.sourceLabel,
  });

  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final bool isStreaming;
  final String? sourceLabel;

  ChatMessage copyWith({
    String? text,
    bool? isStreaming,
    String? sourceLabel,
  }) {
    return ChatMessage(
      id: id,
      isUser: isUser,
      text: text ?? this.text,
      timestamp: timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
      sourceLabel: sourceLabel ?? this.sourceLabel,
    );
  }
}

String _str(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final s = value.toString().trim();
  return s.isEmpty ? fallback : s;
}

String? _nullableStr(dynamic value) {
  if (value == null) return null;
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}

List<String> _strList(dynamic value) {
  if (value is! List) return const [];
  return value
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList();
}
