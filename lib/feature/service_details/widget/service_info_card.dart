import 'package:panun_kaergar_provider/feature/service_details/model/service_details_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/model/service_overview_content_model.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceInformationCard extends StatelessWidget {
  final Discount? discount;
  final ServiceModel service;
  final double lowestPrice;

  const ServiceInformationCard({
    super.key,
    required this.discount,
    required this.service,
    required this.lowestPrice,
  });

  @override
  Widget build(BuildContext context) {
    final showDiscountedPrice =
        discount?.minPurchase != null && discount!.minPurchase! <= lowestPrice;
    final cardHighlights = (service.overviewContent?.cardHighlights ?? const [])
        .where((item) => item.text?.trim().isNotEmpty ?? false)
        .take(3)
        .toList();

    return Center(
      child: Container(
        width: Dimensions.webMaxWidth,
        margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? Theme.of(context).cardColor
              : Theme.of(context).cardColor,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Get.isDarkMode
              ? Border.all(color: Theme.of(context).dividerColor)
              : null,
          boxShadow: Get.find<ThemeController>().darkTheme
              ? null
              : context.customThemeColors.cardShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTopSection(context, showDiscountedPrice),
            if (cardHighlights.isNotEmpty) ...[
              const SizedBox(height: 6),
              _buildFeatureBar(context, cardHighlights),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopSection(BuildContext context, bool showDiscountedPrice) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildThumbnail(context),
          const SizedBox(width: 8),
          Expanded(child: _buildInfoColumn(context)),
          const SizedBox(width: 8),
          Container(
            width: 1,
            color: Theme.of(context).dividerColor.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 8),
          _buildPriceColumn(context, showDiscountedPrice),
        ],
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    return Stack(
      children: [
        ClipOval(
          child: CustomImage(
            image: service.thumbnailFullPath ?? '',
            fit: BoxFit.cover,
            placeholder: Images.servicePlaceholder,
            height: 48,
            width: 48,
          ),
        ),
        if ((discount?.discountAmount ?? 0) > 0)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                PriceConverter.percentageCalculation(
                  '',
                  discount!.discountAmount.toString(),
                  discount!.discountAmountType.toString(),
                ),
                style: robotoMedium.copyWith(
                  fontSize: 8,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoColumn(BuildContext context) {
    final introLine = _overviewIntroLine();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          service.name ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            height: 1.2,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        if (introLine != null) ...[
          const SizedBox(height: 4),
          Text(
            introLine,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeExtraSmall,
              height: 1.25,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
        const SizedBox(height: 4),
        _buildRatingRow(context),
      ],
    );
  }

  String? _overviewIntroLine() {
    final intro = service.overviewContent?.intro?.trim();
    if (intro?.isNotEmpty ?? false) {
      return intro;
    }

    final shortDescription = service.shortDescription?.trim();
    if (shortDescription?.isNotEmpty ?? false) {
      return shortDescription;
    }

    return null;
  }

  Widget _buildRatingRow(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image(image: AssetImage(Images.starIcon), height: 11, width: 11),
        const SizedBox(width: 3),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '${(service.avgRating ?? 0).toStringAsFixed(1)} (${service.ratingCount ?? 0} ${'reviews'.tr})',
            style: robotoRegular.copyWith(
              fontSize: 9,
              color: Theme.of(context).hintColor,
              decoration: TextDecoration.underline,
              decorationColor: Theme.of(context).hintColor.withValues(alpha: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceColumn(BuildContext context, bool showDiscountedPrice) {
    return SizedBox(
      width: ResponsiveHelper.isDesktop(context) ? 112 : 78,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'start_form'.tr,
            style: robotoRegular.copyWith(
              fontSize: 9,
              color: Theme.of(context).hintColor,
            ),
          ),
          if (showDiscountedPrice)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                PriceConverter.convertPrice(lowestPrice, isShowLongPrice: true),
                style: robotoRegular.copyWith(
                  fontSize: 9,
                  decoration: TextDecoration.lineThrough,
                  color: Theme.of(context).colorScheme.error.withValues(alpha: .8),
                ),
              ),
            ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              _priceText(showDiscountedPrice),
              style: robotoBold.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                height: 1.1,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _priceText(bool showDiscountedPrice) {
    if (showDiscountedPrice) {
      return PriceConverter.convertPrice(
        lowestPrice,
        discount: (discount?.discountAmount ?? 0).toDouble(),
        discountType: discount?.discountAmountType,
        isShowLongPrice: true,
      );
    }
    return PriceConverter.convertPrice(lowestPrice);
  }

  Widget _buildFeatureBar(
    BuildContext context,
    List<ServiceOverviewIconItem> highlights,
  ) {
    final backgroundColor = Get.isDarkMode
        ? Theme.of(context).primaryColor.withValues(alpha: 0.08)
        : const Color(0xFFF3F4FB);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (var i = 0; i < highlights.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
              ),
            Expanded(child: _buildFeatureItem(context, highlights[i])),
          ],
        ],
      ),
    );
  }

  Widget _buildFeatureItem(BuildContext context, ServiceOverviewIconItem item) {
    final accent = serviceOverviewAccentColor(
      item.color,
      Theme.of(context).primaryColor,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          serviceOverviewIconData(item.icon),
          size: 13,
          color: accent,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            item.text?.trim() ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: robotoMedium.copyWith(
              fontSize: 9,
              height: 1.1,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
        ),
      ],
    );
  }
}
