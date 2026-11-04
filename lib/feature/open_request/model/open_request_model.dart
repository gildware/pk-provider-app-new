class OpenRequestFilterOption {
  final String id;
  final String name;
  final String? categoryId;

  OpenRequestFilterOption({
    required this.id,
    required this.name,
    this.categoryId,
  });

  factory OpenRequestFilterOption.fromJson(Map<String, dynamic> json) {
    return OpenRequestFilterOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      categoryId: json['category_id']?.toString(),
    );
  }
}

class OpenRequestModel {
  final int id;
  final String jobText;
  final String serviceName;
  final String categoryId;
  final String categoryName;
  final String subcategoryId;
  final String subcategoryName;
  final String areaId;
  final String areaName;
  final String zoneName;
  final String? estimatedAt;
  final String? estimatedLabel;
  final double? estimatedValue;
  final String? estimatedValueLabel;
  final double? distanceKm;
  final bool interested;

  OpenRequestModel({
    required this.id,
    required this.jobText,
    this.serviceName = '',
    this.categoryId = '',
    required this.categoryName,
    this.subcategoryId = '',
    required this.subcategoryName,
    this.areaId = '',
    required this.areaName,
    required this.zoneName,
    this.estimatedAt,
    this.estimatedLabel,
    this.estimatedValue,
    this.estimatedValueLabel,
    this.distanceKm,
    this.interested = false,
  });

  bool get _hasServiceName {
    final name = serviceName.trim();
    return name.isNotEmpty && name != '—';
  }

  String get title {
    if (_hasServiceName) {
      return serviceName.trim();
    }
    if (subcategoryName.trim().isNotEmpty && subcategoryName != '—') {
      return subcategoryName.trim();
    }
    return jobText.trim().isNotEmpty ? jobText.trim() : '—';
  }

  String? get additionalDetails {
    final details = jobText.trim();
    if (details.isEmpty || details == '—' || details == title) {
      return null;
    }
    return details;
  }

  factory OpenRequestModel.fromJson(Map<String, dynamic> json) {
    return OpenRequestModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      jobText: json['job_text']?.toString() ?? '',
      serviceName: json['service_name']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ?? '',
      subcategoryId: json['subcategory_id']?.toString() ?? '',
      subcategoryName: json['subcategory_name']?.toString() ?? '',
      areaId: json['area_id']?.toString() ?? '',
      areaName: json['area_name']?.toString() ?? '',
      zoneName: json['zone_name']?.toString() ?? '',
      estimatedAt: json['estimated_at']?.toString(),
      estimatedLabel: json['estimated_label']?.toString(),
      estimatedValue: json['estimated_value'] == null
          ? null
          : double.tryParse(json['estimated_value'].toString()),
      estimatedValueLabel: json['estimated_value_label']?.toString(),
      distanceKm: json['distance_km'] == null
          ? null
          : double.tryParse(json['distance_km'].toString()),
      interested: json['interested'] == true || json['interested'] == 1,
    );
  }

  OpenRequestModel copyWith({bool? interested}) {
    return OpenRequestModel(
      id: id,
      jobText: jobText,
      serviceName: serviceName,
      categoryId: categoryId,
      categoryName: categoryName,
      subcategoryId: subcategoryId,
      subcategoryName: subcategoryName,
      areaId: areaId,
      areaName: areaName,
      zoneName: zoneName,
      estimatedAt: estimatedAt,
      estimatedLabel: estimatedLabel,
      estimatedValue: estimatedValue,
      estimatedValueLabel: estimatedValueLabel,
      distanceKm: distanceKm,
      interested: interested ?? this.interested,
    );
  }
}
