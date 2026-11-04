import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HtmlViewerScreen extends StatefulWidget {
  final HtmlType? type;
  final String? pageKey;
  const HtmlViewerScreen({super.key, this.type, this.pageKey});

  @override
  State<HtmlViewerScreen> createState() => _HtmlViewerScreenState();
}

class _HtmlViewerScreenState extends State<HtmlViewerScreen> {
  String get _pageKey => widget.pageKey ?? widget.type?.value ?? '';

  String _fallbackTitle(String pageKey) {
    if (pageKey == HtmlType.aboutUs.value) return 'about_us'.tr;
    if (pageKey == HtmlType.termsAndCondition.value) return 'terms_and_conditions'.tr;
    if (pageKey == HtmlType.privacyPolicy.value) return 'privacy_policy'.tr;
    if (pageKey == HtmlType.cancellationPolicy.value) return 'cancellation_policy'.tr;
    if (pageKey == HtmlType.refundPolicy.value) return 'refund_policy'.tr;
    return '';
  }

  @override
  void initState() {
    super.initState();
    Get.find<HtmlViewController>().getPagesContent(_pageKey);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HtmlViewController>(
      builder: (htmlViewController) {
        final data = htmlViewController.pageDetailsModel?.content
            ?.replaceAll('href=', 'target="_blank" href=');
        final isLoading = htmlViewController.isLoading &&
            (htmlViewController.pageDetailsModel?.content?.isEmpty ?? true);
        final appBarTitle = (htmlViewController.pageDetailsModel?.title?.isNotEmpty ?? false)
            ? htmlViewController.pageDetailsModel!.title!
            : _fallbackTitle(_pageKey);

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: CustomAppBar(title: appBarTitle),
          body: Center(
            child: Container(
              width: Dimensions.webMaxWidth,
              height: MediaQuery.of(context).size.height,
              color: GetPlatform.isWeb ? context.adaptiveWhite : Theme.of(context).cardColor,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    if (isLoading)
                      const _HtmlPageSkeleton()
                    else if (data?.isNotEmpty ?? false)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                        margin: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                          boxShadow: [
                            BoxShadow(
                              offset: const Offset(1, 1),
                              blurRadius: 5,
                              color: context.adaptivePrimaryColor.withValues(alpha: 0.12),
                            ),
                          ],
                        ),
                        child: HtmlWidget(
                          data ?? '',
                          textStyle: robotoRegular.copyWith(
                            color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.7),
                          ),
                        ),
                      )
                    else
                      NoDataScreen(text: 'no_data_found'.tr),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HtmlPageSkeleton extends StatelessWidget {
  const _HtmlPageSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        margin: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          boxShadow: [
            BoxShadow(
              offset: const Offset(1, 1),
              blurRadius: 5,
              color: context.adaptivePrimaryColor.withValues(alpha: 0.12),
            ),
          ],
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bone.text(words: 4),
            SizedBox(height: Dimensions.paddingSizeDefault),
            Bone.multiText(lines: 4),
            SizedBox(height: Dimensions.paddingSizeLarge),
            Bone.text(words: 3),
            SizedBox(height: Dimensions.paddingSizeDefault),
            Bone.multiText(lines: 6),
            SizedBox(height: Dimensions.paddingSizeLarge),
            Bone.text(words: 5),
            SizedBox(height: Dimensions.paddingSizeDefault),
            Bone.multiText(lines: 5),
          ],
        ),
      ),
    );
  }
}
