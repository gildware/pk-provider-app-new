import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ReviewLinearChart extends StatelessWidget {
  final Rating rating;
  const ReviewLinearChart({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    double fiveStar = 0.0, fourStar = 0.0, threeStar = 0.0, twoStar = 0.0, oneStar = 0.0;
    final ratingCount = rating.ratingCount ?? 0;
    final groups = rating.ratingGroupCount ?? [];

    for (final group in groups) {
      final groupTotal = group.total ?? 0;
      final fraction = ratingCount > 0 ? groupTotal / ratingCount : 0.0;
      final stars = group.reviewRating?.round();
      switch (stars) {
        case 1:
          oneStar = fraction;
        case 2:
          twoStar = fraction;
        case 3:
          threeStar = fraction;
        case 4:
          fourStar = fraction;
        case 5:
          fiveStar = fraction;
      }
    }

    return Column(
      children: [
        ProgressBar(
          title: 'excellent'.tr,
          color: const Color(0xFF69B469),
          percent: fiveStar,
          compact: true,
        ),
        ProgressBar(
          title: 'good'.tr,
          color: const Color(0xFFB0DC4B),
          percent: fourStar,
          compact: true,
        ),
        ProgressBar(
          title: 'average'.tr,
          color: const Color(0xFFFFC700),
          percent: threeStar,
          compact: true,
        ),
        ProgressBar(
          title: 'below_average'.tr,
          color: const Color(0xFFF7A41E),
          percent: twoStar,
          compact: true,
        ),
        ProgressBar(
          title: 'poor'.tr,
          color: const Color(0xFFFF2828),
          percent: oneStar,
          compact: true,
        ),
      ],
    );
  }
}
