import 'package:panun_kaergar_provider/util/core_export.dart';

class NotificationAvatar extends StatelessWidget {
  final String? senderImageFullPath;
  final String? senderType;
  final String? coverImageFullPath;
  final double size;

  const NotificationAvatar({
    super.key,
    this.senderImageFullPath,
    this.senderType,
    this.coverImageFullPath,
    this.size = 30,
  });

  bool get _isAdminTransactional {
    final hasCoverImage = coverImageFullPath?.trim().isNotEmpty == true;
    return senderType?.toLowerCase().trim() == 'admin' && !hasCoverImage;
  }

  String? get _imageUrl {
    final senderImage = senderImageFullPath?.trim();
    if (senderImage != null && senderImage.isNotEmpty) {
      return senderImage;
    }

    final coverImage = coverImageFullPath?.trim();
    if (coverImage != null && coverImage.isNotEmpty) {
      return coverImage;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_isAdminTransactional) {
      return SizedBox(
        height: size,
        width: size,
        child: AdminChatBrandingHelper.supportAvatar(size: size),
      );
    }

    final imageUrl = _imageUrl;
    if (imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: CustomImage(
          image: imageUrl,
          height: size,
          width: size,
          fit: BoxFit.cover,
          placeholder: AdminChatBrandingHelper.logoPlaceholder,
        ),
      );
    }

    return SizedBox(
      height: size,
      width: size,
      child: AdminChatBrandingHelper.supportAvatar(size: size),
    );
  }
}
