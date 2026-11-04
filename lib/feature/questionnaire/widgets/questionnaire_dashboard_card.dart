import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

/// Compact dashboard prompt when the provider has not filled the questionnaire.
class QuestionnaireDashboardCard extends StatefulWidget {
  const QuestionnaireDashboardCard({super.key});

  @override
  State<QuestionnaireDashboardCard> createState() => _QuestionnaireDashboardCardState();
}

class _QuestionnaireDashboardCardState extends State<QuestionnaireDashboardCard>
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
      if (!Get.isRegistered<QuestionnaireController>()) return;
      final c = Get.find<QuestionnaireController>();
      final content = Get.isRegistered<UserProfileController>()
          ? Get.find<UserProfileController>().providerModel?.content
          : null;
      final overviewFilled = content?.questionnaireIsFilled == true;
      final answered = content?.questionnaireAnsweredCount ?? 0;
      final total = content?.questionnaireQuestionCount ?? 0;
      if (overviewFilled || (total > 0 && answered >= total)) {
        c.applyOverviewStatus(
          isFilled: true,
          answeredCount: answered,
          questionCount: total,
        );
      } else if (!c.isFilled) {
        c.applyOverviewStatus(
          isFilled: false,
          answeredCount: answered,
          questionCount: total,
        );
        c.loadStatus();
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _openQuestionnaire() {
    Get.toNamed(RouteHelper.getQuestionnaireRoute());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<QuestionnaireController>(builder: (controller) {
      return GetBuilder<UserProfileController>(builder: (profile) {
        if (!controller.showDashboardPrompt) {
          return const SizedBox.shrink();
        }

        final theme = Theme.of(context);
        final primary = theme.primaryColor;
        final onPrimary = theme.colorScheme.onPrimary;
        final answered = controller.answeredCount;
        final total = controller.steps.isNotEmpty
            ? controller.steps.length
            : (controller.questionCount > 0
                ? controller.questionCount
                : (profile.providerModel?.content?.questionnaireQuestionCount ?? 0));
        final hasProgress = answered > 0 && total > 0;
        final progress = hasProgress ? (answered / total).clamp(0.0, 1.0) : 0.0;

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
                  color: primary.withValues(alpha: 0.14),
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
                onTap: _openQuestionnaire,
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        primary,
                        Color.lerp(primary, const Color(0xFF0B3D5C), 0.35) ?? primary,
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
                            color: onPrimary.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 36,
                        bottom: -28,
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: onPrimary.withValues(alpha: 0.06),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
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
                                      color: onPrimary.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: onPrimary.withValues(alpha: 0.22),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.auto_awesome_rounded,
                                      color: onPrimary,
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
                                        trLabel('questionnaire_dashboard_title'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: robotoBold.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          color: onPrimary,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        trLabel('questionnaire_dashboard_subtitle'),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: robotoRegular.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color: onPrimary.withValues(alpha: 0.88),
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
                                    color: onPrimary,
                                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall + 2),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        trLabel('questionnaire_fill_now'),
                                        style: robotoMedium.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color: primary,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 15,
                                        color: primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (hasProgress) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 4,
                                        backgroundColor: onPrimary.withValues(alpha: 0.2),
                                        valueColor: AlwaysStoppedAnimation<Color>(onPrimary),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '$answered/$total',
                                    style: robotoMedium.copyWith(
                                      fontSize: Dimensions.fontSizeExtraSmall,
                                      color: onPrimary.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
