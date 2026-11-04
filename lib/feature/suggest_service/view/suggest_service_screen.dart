import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/feature/suggest_service/widgets/suggest_service_input_field.dart';
import 'package:panun_kaergar_provider/feature/suggest_service/widgets/suggest_service_item_view.dart';
import 'package:get/get.dart';

class SuggestServiceScreen extends StatefulWidget {
  final bool forceAddMode;
  const SuggestServiceScreen({super.key, this.forceAddMode = false});

  @override
  State<SuggestServiceScreen> createState() => _SuggestServiceScreenState();
}

class _SuggestServiceScreenState extends State<SuggestServiceScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    runAfterFrame(() {
      if (!mounted) {
        return;
      }
      final controller = Get.find<SuggestServiceController>();
      if (widget.forceAddMode) {
        controller.openAddForm();
      } else if (!controller.isAddMode) {
        controller.getSuggestedServiceList(1, reload: true);
      }
    });
  }

  bool _shouldShowList(SuggestServiceController controller) {
    return !controller.isAddMode
        && controller.suggestedServiceModel != null
        && controller.suggestedServiceList.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SuggestServiceController>(builder: (suggestServiceController) {
      final showList = _shouldShowList(suggestServiceController);
      final isLoading = !suggestServiceController.isAddMode && suggestServiceController.suggestedServiceModel == null;

      return Scaffold(
        appBar: CustomAppBar(
          title: showList ? 'service_request_list'.tr : 'service_request'.tr,
          centerTitle: true,
          actionWidget: showList && ResponsiveHelper.isDesktop(context)
              ? Padding(
                  padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
                  child: TextButton(
                    onPressed: openAddServiceScreen,
                    child: Text('request_new_service'.tr),
                  ),
                )
              : null,
        ),
        floatingActionButton: showList
            ? SuggestServiceFloatingButton(
                onPressed: openAddServiceScreen,
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : showList
                ? _buildListBody(suggestServiceController)
                : _buildAddFormBody(suggestServiceController),
      );
    });
  }

  Widget _buildListBody(SuggestServiceController suggestServiceController) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
            child: Text(
              '${'request'.tr} (${suggestServiceController.suggestedServiceList.length})',
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
          ),
          ListView.builder(
            itemCount: suggestServiceController.suggestedServiceList.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return SuggestServiceItemView(
                suggestedService: suggestServiceController.suggestedServiceList[index],
                index: index,
              );
            },
          ),
          SizedBox(height: ResponsiveHelper.isDesktop(context) ? 20 : 80),
        ],
      ),
    );
  }

  Widget _buildAddFormBody(SuggestServiceController suggestServiceController) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: SizedBox(
          height: Get.height - 100,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Form(
                key: formKey,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                      child: Text(
                        'tell_us_more_about_your_service'.tr,
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                      child: Text(
                        'suggest_more_service_that_you_willing'.tr,
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      child: Padding(
                        padding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
                        child: Image.asset(
                          Images.suggestServiceIcon,
                          width: suggestServiceController.initialImageSize,
                        ),
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: suggestServiceController.initialContainerOpacity,
                      duration: const Duration(milliseconds: 1500),
                      child: const SuggestServiceInputField(),
                    ),
                  ],
                ),
              ),
              AnimatedPositioned(
                top: suggestServiceController.initialButtonPadding,
                duration: const Duration(milliseconds: 500),
                child: CustomButton(
                  width: 240,
                  fontSize: Dimensions.fontSizeDefault,
                  isLoading: suggestServiceController.isLoading,
                  btnTxt: suggestServiceController.isShowInputField
                      ? 'send_request'.tr
                      : 'request_for_service'.tr,
                  onPressed: () {
                    if (!suggestServiceController.isShowInputField) {
                      suggestServiceController.clearData();
                      suggestServiceController.updateShowInputField();
                    } else {
                      suggestServiceController.updateCategoryValidateValue();
                      if (formKey.currentState!.validate() && suggestServiceController.isCategoryValidate) {
                        suggestServiceController.submitNewServiceRequest();
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void openAddServiceScreen() {
  Get.find<SuggestServiceController>().openAddForm();
}

class SuggestServiceFloatingButton extends StatelessWidget {
  final VoidCallback onPressed;
  const SuggestServiceFloatingButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    if (ResponsiveHelper.isDesktop(context)) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: context.customThemeColors.shadow,
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeLarge,
          vertical: Dimensions.paddingSizeDefault,
        ),
        child: Text(
          'request_new_service'.tr,
          style: robotoMedium.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: Theme.of(context).primaryColorLight,
          ),
        ),
      ),
    );
  }
}
