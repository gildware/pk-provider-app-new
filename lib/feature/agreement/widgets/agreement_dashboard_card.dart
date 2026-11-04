import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

/// Dashboard prompt when the provider has not signed the Service Provider Agreement.
class AgreementDashboardCard extends StatefulWidget {
  const AgreementDashboardCard({super.key});

  @override
  State<AgreementDashboardCard> createState() => _AgreementDashboardCardState();
}

class _AgreementDashboardCardState extends State<AgreementDashboardCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = Get.find<AgreementController>();
      final content = Get.isRegistered<UserProfileController>()
          ? Get.find<UserProfileController>().providerModel?.content
          : null;
      final overviewSigned = content?.hasSignedAgreement == true;
      c.applyOverviewStatus(
        hasSigned: overviewSigned,
        signedPdfUrl: content?.agreementSignedPdfUrl,
        signatureUrl: content?.agreementSignatureUrl,
        templatePdfUrl: content?.agreementTemplatePdfUrl,
      );
      if (!overviewSigned) {
        c.loadStatus();
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _openAgreement() {
    Get.toNamed(RouteHelper.getAgreementRoute());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AgreementController>(builder: (controller) {
      return GetBuilder<UserProfileController>(builder: (profile) {
        final overviewSigned = profile.providerModel?.content?.hasSignedAgreement == true;
        final showCard = !overviewSigned && controller.showDashboardPrompt;
        if (!showCard) {
          return const SizedBox.shrink();
        }

        const accent = Color(0xFF0B5F4B);
        const onAccent = Colors.white;

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 10 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(
              Dimensions.paddingSizeDefault,
              Dimensions.paddingSizeSmall,
              Dimensions.paddingSizeDefault,
              Dimensions.paddingSizeSmall,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
              child: InkWell(
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
                onTap: _openAgreement,
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accent,
                        Color.lerp(accent, const Color(0xFF083D32), 0.35) ?? accent,
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -18,
                        top: -22,
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: onAccent.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AnimatedBuilder(
                              animation: _pulse,
                              builder: (context, child) {
                                final scale = 1 + (_pulse.value * 0.04);
                                return Transform.scale(scale: scale, child: child);
                              },
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: onAccent.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: onAccent.withValues(alpha: 0.22),
                                  ),
                                ),
                                child: Icon(
                                  Icons.draw_rounded,
                                  color: onAccent,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trLabel('agreement_dashboard_title'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: robotoBold.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: onAccent,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    trLabel('agreement_dashboard_subtitle'),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: onAccent.withValues(alpha: 0.88),
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                              decoration: BoxDecoration(
                                color: onAccent,
                                borderRadius: BorderRadius.circular(Dimensions.radiusSmall + 2),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    trLabel('agreement_sign_now'),
                                    style: robotoMedium.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 15,
                                    color: accent,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      });
    });
  }
}
