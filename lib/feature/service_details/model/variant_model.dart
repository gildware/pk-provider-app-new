class VariantModel {
  String variantName;
  double price;
  String? description;
  String? imageFullPath;

  VariantModel({
    required this.variantName,
    required this.price,
    this.description,
    this.imageFullPath,
  });

  String get displayImage => (imageFullPath ?? '').trim();
}
