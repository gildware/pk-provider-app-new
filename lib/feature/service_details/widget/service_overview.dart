import 'package:panun_kaergar_provider/feature/service_details/model/service_details_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_description_renderer.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_overview_help_banner.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_overview_sections.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceOverview extends StatelessWidget {
  final String description;
  final ServiceModel? service;

  const ServiceOverview({
    super.key,
    required this.description,
    this.service,
  });

  @override
  Widget build(BuildContext context) {
    final overviewContent = service?.overviewContent;
    final hasStructuredContent = overviewContent?.hasContent ?? false;

    return GetBuilder<ThemeController>(
      builder: (_) {
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeSmall,
              vertical: 0,
            ),
            width: Dimensions.webMaxWidth,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault,
                ResponsiveHelper.isMobile(context) ? 0 : Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                ResponsiveHelper.isMobile(context) ? 0 : Dimensions.paddingSizeSmall,
              ),
              color: ResponsiveHelper.isMobile(context)
                  ? Theme.of(context).scaffoldBackgroundColor
                  : Colors.transparent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (description.trim().isNotEmpty) ...[
                    buildServiceDescriptionHtmlWidget(
                      description,
                      context: context,
                    ),
                    if (hasStructuredContent)
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                  ],
                  if (hasStructuredContent)
                    ServiceOverviewSections(content: overviewContent!),
                  if (hasStructuredContent) ...[
                    const SizedBox(height: Dimensions.paddingSizeDefault),
                    const ServiceOverviewHelpBanner(),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
