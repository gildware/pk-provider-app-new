import 'dart:convert';
import 'package:panun_kaergar_provider/helper/category_image_helper.dart';
import 'package:panun_kaergar_provider/helper/string_case_extension.dart';
ServiceCategoryModel serviceCategoryModelFromJson(String str) => ServiceCategoryModel.fromJson(json.decode(str));
String serviceCategoryModelToJson(ServiceCategoryModel data) => json.encode(data.toJson());

class ServiceCategoryModel {
  ServiceCategoryModel({
    this.id,
    this.parentId,
    this.name,
    this.slug,
    this.image,
    this.imageFullPath,
    this.imageDark,
    this.imageDarkFullPath,
    this.position,
    this.description,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });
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
  DateTime? createdAt;
  DateTime? updatedAt;
  factory ServiceCategoryModel.fromJson(Map<String, dynamic> json) => ServiceCategoryModel(
    id: json["id"],
    parentId: json["parent_id"],
    name: titleCaseFromJson(json["name"]),
    slug: json["slug"]?.toString(),
    image: json["image"],
    imageFullPath : json["image_full_path"],
    imageDark: json["image_dark"],
    imageDarkFullPath: json["image_dark_full_path"],
    position: int.parse(json["position"].toString()),
    description: json["description"],
    isActive: int.parse(json["is_active"].toString()),
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );
  Map<String, dynamic> toJson() => {
    "id": id,
    "parent_id": parentId,
    "name": name,
    "slug": slug,
    "image": image,
    "image_full_path": imageFullPath,
    "image_dark": imageDark,
    "image_dark_full_path": imageDarkFullPath,
    "position": position,
    "description": description,
    "is_active": isActive,
    "created_at": createdAt!.toIso8601String(),
    "updated_at": updatedAt!.toIso8601String(),
  };

  String get resolvedImageUrl => resolveCategoryImageUrl(
        slug: slug ?? id,
        id: id,
        name: name,
        image: image,
        imageFullPath: imageFullPath,
        imageDark: imageDark,
        imageDarkFullPath: imageDarkFullPath,
      );
}
