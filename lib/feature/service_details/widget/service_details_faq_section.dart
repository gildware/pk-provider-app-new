import 'package:panun_kaergar_provider/feature/service_details/widget/empty_faq_widget.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_faq_tile.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceDetailsFaqSection extends StatelessWidget {
  const ServiceDetailsFaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ServiceDetailsController>(
      builder: (serviceDetailsController) {
        if (serviceDetailsController.isLoadingFaq &&
            serviceDetailsController.serviceFaqModel == null) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final serviceId = serviceDetailsController.serviceDetailsModel?.content?.id ?? '';
        final faqs = serviceDetailsController.serviceFaqModel?.content?.data;
        if (faqs == null || faqs.isEmpty) {
          return const EmptyFAQWidget();
        }

        return SizedBox(
          width: Dimensions.webMaxWidth,
          child: ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(
              Dimensions.paddingSizeSmall,
              Dimensions.paddingSizeSmall,
              Dimensions.paddingSizeSmall,
              Dimensions.paddingSizeDefault,
            ),
            itemCount: faqs.length,
            itemBuilder: (context, index) {
              final faq = faqs[index];
              return ServiceFaqTile(
                key: PageStorageKey<String>(
                  'service_faq_${serviceId}_$index',
                ),
                question: faq.question ?? '',
                answer: faq.answer ?? '',
              );
            },
          ),
        );
      },
    );
  }
}
