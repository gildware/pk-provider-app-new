import 'package:panun_kaergar_provider/feature/onboarding/controller/on_board_pager_controller.dart';
import 'package:panun_kaergar_provider/feature/onboarding/view/pager_content.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

const double _onboardingContentPadding = 28;
const double _footerHeight = 100;

class OnBoardingScreen extends GetView<OnBoardController> {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xfff2f5f9),
      body: GetBuilder<OnBoardController>(builder: (_) {
        final isLastPage = controller.pageIndex == 2;
        final bottomInset = MediaQuery.paddingOf(context).bottom;

        return Stack(
          fit: StackFit.expand,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: SizedBox(
                    height: 44,
                    child: isLastPage
                        ? const SizedBox.shrink()
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              onTap: finishProviderOnboarding,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
                                child: Text(
                                  'skip'.tr,
                                  style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeExtraLarge,
                                    color: primary.withValues(alpha: 0.65),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    clipBehavior: Clip.hardEdge,
                    onPageChanged: controller.onPageChanged,
                    controller: controller.pageController,
                    itemCount: controller.onBoardPagerData.length,
                    itemBuilder: (context, index) {
                      final page = controller.onBoardPagerData[index];
                      return PagerContent(
                        image: page['image']!,
                        text: page['text']!,
                        subText: page['subTitle']!,
                      );
                    },
                  ),
                ),
                SizedBox(height: _footerHeight + bottomInset),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Material(
                color: Colors.transparent,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: isLastPage
                        ? Padding(
                            padding: const EdgeInsets.symmetric(horizontal: _onboardingContentPadding),
                            child: Material(
                              color: primary,
                              borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: finishProviderOnboarding,
                                child: SizedBox(
                                  height: 48,
                                  width: double.infinity,
                                  child: Center(
                                    child: Text(
                                      'get_started'.tr,
                                      style: robotoMedium.copyWith(
                                        color: Colors.white,
                                        fontSize: Dimensions.fontSizeLarge,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 10,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    controller.onBoardPagerData.length,
                                    (index) => PagerDot(
                                      index: index,
                                      currentIndex: controller.pageIndex,
                                      dotSize: 8,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => controller.pageController.nextPage(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeInOut,
                                ),
                                child: Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: primary,
                                    boxShadow: [
                                      BoxShadow(
                                        color: primary.withValues(alpha: 0.22),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 22),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
