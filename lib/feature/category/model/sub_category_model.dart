import 'package:panun_kaergar_provider/feature/service_details/model/service_details_model.dart';
import 'package:panun_kaergar_provider/helper/category_image_helper.dart';
import 'package:panun_kaergar_provider/helper/string_case_extension.dart';
import 'package:panun_kaergar_provider/helper/sub_category_image_registry.dart';

class ServiceSubCategoryModel {
  String? id;
  String? parentId;
  String? name;
  String? slug;
  String? image;
  String? imageFullPath;
  String? imageDark;
  String? imageDarkFullPath;
  int? position;
  String? description;
  int? isActive;
  String? createdAt;
  String? updatedAt;
  int? isSubscribed;
  int? subscriptionPending;
  String? pendingSubscriptionAction;
  List<ServiceModel>? services;
  int? servicesCount;

  ServiceSubCategoryModel(
      {String? id,
        String? parentId,
        String? name,
        String? slug,
        String? image,
        String? imageFullPath,
        String? imageDark,
        String? imageDarkFullPath,
        int? position,
        String? description,
        int? isActive,
        String? createdAt,
        String? updatedAt,
        int? isSubscribed,
        int? subscriptionPending,
        String? pendingSubscriptionAction,
        List<ServiceModel>? services,
        int? servicesCount,
      }) {
    if (id != null) {
      id = id;
    }
    if (parentId != null) {
      parentId = parentId;
    }
    if (name != null) {
      name = name;
    }
    if (slug != null) {
      slug = slug;
    }
    if (image != null) {
      image = image;
    }
    if (imageFullPath != null) {
      imageFullPath = imageFullPath;
    }
    if (imageDark != null) {
      imageDark = imageDark;
    }
    if (imageDarkFullPath != null) {
      imageDarkFullPath = imageDarkFullPath;
    }
    if (position != null) {
      position = position;
    }
    if (description != null) {
      description = description;
    }
    if (isActive != null) {
      isActive = isActive;
    }
    if (createdAt != null) {
      createdAt = createdAt;
    }
    if (updatedAt != null) {
      updatedAt = updatedAt;
    }
    if (isSubscribed != null) {
      isSubscribed = isSubscribed;
    }
    if (subscriptionPending != null) {
      subscriptionPending = subscriptionPending;
    }
    if (pendingSubscriptionAction != null) {
      pendingSubscriptionAction = pendingSubscriptionAction;
    }
    if (services != null) {
      services = services;
    }
    if (servicesCount != null) {
      servicesCount = servicesCount;
    }
  }

  ServiceSubCategoryModel.fromJson(Map<String, dynamic> json, {bool parseEmbeddedServices = false}) {
    id = json['id'];
    parentId = json['parent_id'];
    name = titleCaseFromJson(json['name']);
    slug = json['slug']?.toString();
    image = json['image'];
    imageFullPath = json['image_full_path'];
    imageDark = json['image_dark'];
    imageDarkFullPath = json['image_dark_full_path'];
    position = int.tryParse(json['position']?.toString() ?? '0') ?? 0;
    description = json['description'];
    isActive = int.tryParse(json['is_active']?.toString() ?? '1') ?? 1;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    isSubscribed = json['is_subscribed'];
    subscriptionPending = int.tryParse(json['subscription_pending']?.toString() ?? '0');
    pendingSubscriptionAction = json['pending_subscription_action']?.toString();
    servicesCount = int.tryParse(json['services_count']?.toString() ?? '');
    if (servicesCount == null && json['services'] is List) {
      servicesCount = _activeServiceCountFromRaw(json['services'] as List);
    }
    if (parseEmbeddedServices && json['services'] is List) {
      services = <ServiceModel>[];
      for (final service in json['services'] as List) {
        if (service is Map) {
          services!.add(ServiceModel.fromJson(Map<String, dynamic>.from(service)));
        }
      }
      servicesCount ??= services?.where((service) => service.isActive == 1).length;
    }
  }

  static int _activeServiceCountFromRaw(List<dynamic> rawServices) {
    var count = 0;
    for (final service in rawServices) {
      if (service is Map && int.tryParse(service['is_active']?.toString() ?? '') == 1) {
        count++;
      }
    }
    return count;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['parent_id'] = parentId;
    data['name'] = name;
    data['slug'] = slug;
    data['image'] = image;
    data['image_full_path'] = imageFullPath;
    data['image_dark'] = imageDark;
    data['image_dark_full_path'] = imageDarkFullPath;
    data['position'] = position;
    data['description'] = description;
    data['is_active'] = isActive;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['is_subscribed'] = isSubscribed;
    data['subscription_pending'] = subscriptionPending;
    data['pending_subscription_action'] = pendingSubscriptionAction;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    data['services_count'] = servicesCount;
    return data;
  }

  String get resolvedImageUrl {
    final cached = SubCategoryImageRegistry.find(id);
    return resolveCategoryImageUrl(
      slug: SubCategoryImageRegistry.firstNonEmpty(slug, cached?.slug, id),
      id: id,
      name: name ?? cached?.name,
      image: image ?? cached?.image,
      imageFullPath: imageFullPath ?? cached?.imageFullPath,
      imageDark: imageDark ?? cached?.imageDark,
      imageDarkFullPath: imageDarkFullPath ?? cached?.imageDarkFullPath,
    );
  }
}
