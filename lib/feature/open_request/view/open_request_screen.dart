import 'package:get/get.dart';
import 'package:panun_kaergar_provider/feature/open_request/widget/open_request_filters.dart';
import 'package:panun_kaergar_provider/feature/open_request/widget/open_request_item.dart';
import 'package:panun_kaergar_provider/helper/get_di.dart' as di;
import 'package:panun_kaergar_provider/util/core_export.dart';

class OpenRequestScreen extends StatefulWidget {
  const OpenRequestScreen({super.key});

  @override
  State<OpenRequestScreen> createState() => _OpenRequestScreenState();
}

class _OpenRequestScreenState extends State<OpenRequestScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    di.ensureOpenRequestDependencies();
    final controller = Get.find<OpenRequestController>();
    if (controller.items.isEmpty) {
      controller.getList(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Theme.of(context).cardColor,
      appBar: MainAppBar(title: 'open_request', color: context.adaptivePrimaryColor),
      body: GetBuilder<UserProfileController>(
        builder: (profile) {
          if (profile.isPendingAdminVerification) {
            return const _PendingApprovalOpenJobsView();
          }

          return GetBuilder<OpenRequestController>(
            builder: (controller) {
              return Column(
                children: [
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  const OpenRequestFilters(),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Expanded(child: _buildBody(controller)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBody(OpenRequestController controller) {
    if (controller.isLoading && controller.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.getList(1, reload: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: Center(
                child: NoDataScreen(
                  text: controller.hasActiveFilters
                      ? 'no_open_requests_for_filters'.tr
                      : 'no_open_requests'.tr,
                  type: NoDataType.request,
                  isShowHomePage: false,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => controller.getList(1, reload: true),
      child: ListView.builder(
        controller: controller.scrollController,
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        itemCount: controller.items.length + (controller.paginationLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= controller.items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return OpenRequestItem(item: controller.items[index]);
        },
      ),
    );
  }
}

class _PendingApprovalOpenJobsView extends StatelessWidget {
  const _PendingApprovalOpenJobsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: Center(
        child: ProviderPendingVerificationWarningCard(
          messageKey: 'provider_pending_verification_open_jobs_empty',
          margin: EdgeInsets.zero,
        ),
      ),
    );
  }
}
