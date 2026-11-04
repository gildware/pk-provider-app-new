import 'package:panun_kaergar_provider/feature/service_details/model/service_overview_defaults.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ServiceOverviewContent {
  final String? intro;
  final List<ServiceOverviewIconItem> topIcons;
  final List<ServiceOverviewIconItem> cardHighlights;
  final ServiceOverviewSection? serviceProcess;
  final ServiceOverviewSection? perfectFor;
  final ServiceOverviewSection? whatsIncluded;
  final ServiceOverviewSection? whatsNotIncluded;
  final ServiceOverviewSection? goodToKnow;
  final ServiceOverviewSection? termsAndConditions;
  final ServiceOverviewWhyChoose? whyChoose;

  const ServiceOverviewContent({
    this.intro,
    this.topIcons = const [],
    this.cardHighlights = const [],
    this.serviceProcess,
    this.perfectFor,
    this.whatsIncluded,
    this.whatsNotIncluded,
    this.goodToKnow,
    this.termsAndConditions,
    this.whyChoose,
  });

  bool get hasContent =>
      (intro?.trim().isNotEmpty ?? false) ||
      topIcons.isNotEmpty ||
      cardHighlights.isNotEmpty ||
      serviceProcess != null ||
      perfectFor != null ||
      whatsIncluded != null ||
      whatsNotIncluded != null ||
      goodToKnow != null ||
      resolvedTermsAndConditions != null ||
      (whyChoose?.items.isNotEmpty ?? false);

  ServiceOverviewSection? get resolvedTermsAndConditions {
    if (termsAndConditions?.hasItems ?? false) {
      return termsAndConditions;
    }
    return ServiceOverviewDefaults.termsAndConditions;
  }

  factory ServiceOverviewContent.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) {
      return const ServiceOverviewContent();
    }

    return ServiceOverviewContent(
      intro: json['intro']?.toString(),
      topIcons: _parseIconItems(json['top_icons']),
      cardHighlights: _parseCardHighlights(json),
      serviceProcess: ServiceOverviewSection.fromJson(json['service_process']),
      perfectFor: ServiceOverviewSection.fromJson(json['perfect_for']),
      whatsIncluded: ServiceOverviewSection.fromJson(json['whats_included']),
      whatsNotIncluded: ServiceOverviewSection.fromJson(json['whats_not_included']),
      goodToKnow: ServiceOverviewSection.fromJson(json['good_to_know']),
      termsAndConditions: ServiceOverviewSection.fromJson(json['terms_and_conditions']),
      whyChoose: ServiceOverviewWhyChoose.fromJson(json['why_choose']),
    );
  }
}

class ServiceOverviewSection {
  final String title;
  final List<ServiceOverviewItem> items;

  const ServiceOverviewSection({
    required this.title,
    this.items = const [],
  });

  bool get hasItems => items.isNotEmpty;

  static ServiceOverviewSection? fromJson(dynamic json) {
    if (json is! Map) return null;
    final items = _parseItems(json['items']);
    if (items.isEmpty) return null;

    return ServiceOverviewSection(
      title: json['title']?.toString().trim().isNotEmpty == true
          ? json['title'].toString()
          : '',
      items: items,
    );
  }
}

class ServiceOverviewWhyChoose {
  final String title;
  final List<ServiceOverviewWhyItem> items;

  const ServiceOverviewWhyChoose({
    this.title = 'Why Choose Panun Kaergar',
    this.items = const [],
  });

  factory ServiceOverviewWhyChoose.fromJson(dynamic json) {
    if (json is! Map) return const ServiceOverviewWhyChoose();
    final items = <ServiceOverviewWhyItem>[];
    if (json['items'] is List) {
      for (final raw in json['items'] as List) {
        if (raw is Map) {
          final item = ServiceOverviewWhyItem.fromJson(Map<String, dynamic>.from(raw));
          if ((item.title?.trim().isNotEmpty ?? false)) items.add(item);
        }
      }
    }

    return ServiceOverviewWhyChoose(
      title: json['title']?.toString().trim().isNotEmpty == true
          ? json['title'].toString()
          : 'Why Choose Panun Kaergar',
      items: items,
    );
  }
}

class ServiceOverviewItem {
  final String? icon;
  final String? iconImage;
  final String? text;
  final String? title;
  final String? description;
  final String? image;
  final String? color;

  const ServiceOverviewItem({
    this.icon,
    this.iconImage,
    this.text,
    this.title,
    this.description,
    this.image,
    this.color,
  });

  factory ServiceOverviewItem.fromJson(Map<String, dynamic> json) {
    return ServiceOverviewItem(
      icon: json['icon']?.toString(),
      iconImage: json['icon_image']?.toString(),
      text: json['text']?.toString(),
      title: json['title']?.toString(),
      description: json['description']?.toString(),
      image: json['image']?.toString(),
      color: json['color']?.toString(),
    );
  }
}

class ServiceOverviewIconItem extends ServiceOverviewItem {
  const ServiceOverviewIconItem({
    super.icon,
    super.iconImage,
    super.text,
    super.color,
  });

  factory ServiceOverviewIconItem.fromJson(Map<String, dynamic> json) {
    return ServiceOverviewIconItem(
      icon: json['icon']?.toString(),
      iconImage: json['icon_image']?.toString(),
      text: json['text']?.toString(),
      color: json['color']?.toString(),
    );
  }
}

class ServiceOverviewWhyItem extends ServiceOverviewItem {
  const ServiceOverviewWhyItem({
    super.icon,
    super.title,
    super.description,
    super.color,
  });

  factory ServiceOverviewWhyItem.fromJson(Map<String, dynamic> json) {
    return ServiceOverviewWhyItem(
      icon: json['icon']?.toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      color: json['color']?.toString(),
    );
  }
}

List<ServiceOverviewIconItem> _parseCardHighlights(Map<String, dynamic> json) {
  final cardHighlights = _parseIconItems(json['card_highlights']);
  if (cardHighlights.isNotEmpty) {
    return cardHighlights;
  }

  // Backward compatibility: card highlights were previously stored in top_icons.
  final overrideTopIcons = json['override_top_icons'] == true ||
      json['override_top_icons'] == 1 ||
      json['override_top_icons']?.toString() == 'true';
  if (overrideTopIcons) {
    return _parseIconItems(json['top_icons']);
  }

  return const [];
}

List<ServiceOverviewIconItem> _parseIconItems(dynamic raw) {
  if (raw is! List) return [];
  return raw
      .whereType<Map>()
      .map((e) => ServiceOverviewIconItem.fromJson(Map<String, dynamic>.from(e)))
      .where((e) => (e.text?.trim().isNotEmpty ?? false))
      .toList();
}

List<ServiceOverviewItem> _parseItems(dynamic raw) {
  if (raw is! List) return [];
  return raw
      .whereType<Map>()
      .map((e) => ServiceOverviewItem.fromJson(Map<String, dynamic>.from(e)))
      .where((e) =>
          (e.text?.trim().isNotEmpty ?? false) ||
          (e.title?.trim().isNotEmpty ?? false))
      .toList();
}

IconData serviceOverviewIconData(String? key) {
  switch (key) {
    case 'verified':
      return Icons.verified_rounded;
    case 'home':
      return Icons.home_rounded;
    case 'sparkle':
      return Icons.auto_awesome_rounded;
    case 'warranty':
      return Icons.verified_user_rounded;
    case 'calendar':
      return Icons.calendar_month_rounded;
    case 'location':
      return Icons.location_on_rounded;
    case 'tools':
      return Icons.build_rounded;
    case 'check':
      return Icons.check_circle_rounded;
    case 'door':
      return Icons.door_front_door_rounded;
    case 'building':
      return Icons.apartment_rounded;
    case 'shop':
      return Icons.storefront_rounded;
    case 'wood':
      return Icons.forest_rounded;
    case 'quality':
      return Icons.workspace_premium_rounded;
    case 'pricing':
      return Icons.payments_rounded;
    case 'support':
      return Icons.support_agent_rounded;
    default:
      return Icons.circle_outlined;
  }
}

Color serviceOverviewAccentColor(String? color, Color fallback) {
  switch (color) {
    case 'green':
      return const Color(0xFF22C55E);
    case 'blue':
      return const Color(0xFF3B82F6);
    case 'purple':
      return const Color(0xFF8B5CF6);
    case 'orange':
      return const Color(0xFFF97316);
    default:
      return fallback;
  }
}
