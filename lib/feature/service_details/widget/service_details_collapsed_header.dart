import 'package:panun_kaergar_provider/feature/service_details/model/service_details_model.dart';
import 'package:panun_kaergar_provider/helper/navigation_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ServiceDetailsCollapsedHeader extends StatelessWidget {
  final ServiceModel service;
  final bool useSafeArea;

  const ServiceDetailsCollapsedHeader({
    super.key,
    required this.service,
    this.useSafeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    final content = SizedBox(
      height: 56,
      child: Row(
        children: [
          IconButton(
            onPressed: () => popRouteOrGoHome(context: context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                service.name ?? '',
                textAlign: TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(
                  color: Colors.white,
                  fontSize: Dimensions.fontSizeDefault,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (!useSafeArea) {
      return content;
    }

    return Material(
      color: primary,
      child: SafeArea(
        bottom: false,
        child: content,
      ),
    );
  }
}
