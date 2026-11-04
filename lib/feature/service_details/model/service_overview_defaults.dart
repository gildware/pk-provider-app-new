import 'package:panun_kaergar_provider/feature/service_details/model/service_overview_content_model.dart';

/// Mirrors admin `ServiceOverviewDefaultsService` terms used on service detail.
class ServiceOverviewDefaults {
  ServiceOverviewDefaults._();

  static const ServiceOverviewSection termsAndConditions = ServiceOverviewSection(
    title: 'Terms & Conditions',
    items: [
      ServiceOverviewItem(
        icon: 'pricing',
        title:
            'Prices shown cover labour and standard materials for the selected package in your service zone. Final cost may change if extra materials or special on-site work is required — your technician will explain before proceeding.',
      ),
      ServiceOverviewItem(
        icon: 'home',
        title:
            'Please provide clear access to the work area and keep the site ready before the visit. Delays caused by blocked or inaccessible locations may require rescheduling or a revisit charge.',
      ),
      ServiceOverviewItem(
        icon: 'warranty',
        title:
            'Workmanship warranty is provided as per Panun Kaergar policy. Manufacturer or brand warranty on customer-supplied products, parts, or units remains with the original seller or brand.',
      ),
      ServiceOverviewItem(
        icon: 'support',
        title:
            'Panun Kaergar is not liable for pre-existing faults, hidden structural issues, poor previous workmanship, or defects in customer-supplied materials or equipment.',
      ),
      ServiceOverviewItem(
        icon: 'calendar',
        title:
            'For cancellation or rescheduling, please notify us at least 2 hours before the scheduled slot wherever possible.',
      ),
      ServiceOverviewItem(
        icon: 'check',
        title:
            'By booking, you agree that any add-on work identified during the visit is optional and will be charged separately only after on-site assessment and your approval.',
      ),
    ],
  );
}
