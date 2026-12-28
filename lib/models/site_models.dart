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

  String get relativePath => 'projects/$slug';
  String get routePath => '/projects/$slug';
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
  });

  final String slug;
  final String title;
  final String summary;
  final String publishedDate;
  final String readTime;
  final List<String> tags;
  final List<ArticleSection> sections;

  String get relativePath => 'articles/$slug';
  String get routePath => '/articles/$slug';
}

class ArticleSection {
  const ArticleSection({
    required this.heading,
    required this.body,
  });

  final String heading;
  final String body;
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
  final String category; // 'Site Update', 'Personal', 'Milestone'
  final String summary;
  final String details;
  final String? relatedPath;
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
}

class PredefinedQuery {
  const PredefinedQuery({
    required this.question,
    required this.keywords,
    required this.featured,
    required this.mockAnswer,
  });

  final String question;
  final List<String> keywords;
  final bool featured;
  final String mockAnswer;
}

class SubpagePreview {
  const SubpagePreview({
    required this.path,
    required this.title,
    required this.description,
    required this.section,
  });

  final String path; // e.g. 'projects/sentinel-qa-platform'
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
