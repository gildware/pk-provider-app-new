
import 'package:demandium_provider/helper/extension_helper.dart';
import 'package:get/get.dart';
import 'package:demandium_provider/util/core_export.dart';


class ServiceDetailsScreen extends StatefulWidget {
  final String serviceId;
  final Discount discount;
  const ServiceDetailsScreen({super.key,required this.serviceId, required this.discount});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}


class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {

  @override
  void initState() {
    super.initState();
    Get.find<ServiceDetailsController>().updateServicePageCurrentState(
      ServiceTabControllerState.serviceOverview,
      shouldUpdate: false,
    );
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: CustomAppBar(title: "service_details".tr,),
      body: GetBuilder<ServiceDetailsController>(
        initState: (state)  {
          Get.find<ServiceDetailsController>().getServiceDetailsData(widget.serviceId);
        },
        builder: (serviceDetailsController) {
          if (serviceDetailsController.shouldShowServiceShimmer(widget.serviceId)) {
            return const ServiceDetailsShimmer();
          }

          final content = serviceDetailsController.serviceDetailsModel?.content;
          if (content == null) {
            return NoDataScreen(text: 'no_data_found'.tr, type: NoDataType.service);
          }

          if (serviceDetailsController.controller == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: _ServiceDetailsBanner(
                    serviceDetailsController: serviceDetailsController,
                    discount: widget.discount,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _ServiceDetailsInfoHeader(
                    serviceDetailsController: serviceDetailsController,
                    discount: widget.discount,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: Dimensions.paddingSizeSmall),
                ),
                SliverOverlapAbsorber(
                  handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                  sliver: SliverPersistentHeader(
                    pinned: true,
                    floating: false,
                    delegate: TabBarDelegate(
                      tabController: serviceDetailsController.controller!,
                      serviceId: widget.serviceId,
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: serviceDetailsController.controller,
              children: [
                _ServiceDetailsTabBody(
                  storageKey: 'service_overview_tab',
                  child: ServiceOverview(serviceDetailsController: serviceDetailsController),
                ),
                const _ServiceDetailsTabBody(
                  storageKey: 'service_price_tab',
                  child: PriceTableScreen(),
                ),
                GetBuilder<ServiceDetailsController>(
                  builder: (controller) {
                    if (controller.isLoadingFaq && controller.serviceFaqModel == null) {
                      return const _ServiceDetailsTabBody(
                        storageKey: 'service_faq_tab',
                        child: SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }
                    return _ServiceDetailsTabBody(
                      storageKey: 'service_faq_tab',
                      child: FaqScreen(
                        faqList: controller.serviceFaqModel?.content?.data,
                      ),
                    );
                  },
                ),
                GetBuilder<ReviewController>(
                  builder: (reviewController) {
                    if (reviewController.isLoadingServiceReviews &&
                        (reviewController.serviceReviewList?.isEmpty ?? true)) {
                      return const _ServiceDetailsTabBody(
                        storageKey: 'service_review_tab',
                        child: SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }
                    return _ServiceDetailsTabBody(
                      storageKey: 'service_review_tab',
                      child: ServiceDetailsReview(
                        reviewList: reviewController.serviceReviewList ?? [],
                        rating: reviewController.serviceRating,
                        scrollController: reviewController.scrollController,
                        serviceName: serviceDetailsController.serviceDetailsModel?.content?.name,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ServiceDetailsTabBody extends StatelessWidget {
  final String storageKey;
  final Widget child;

  const _ServiceDetailsTabBody({
    required this.storageKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        return CustomScrollView(
          key: PageStorageKey<String>(storageKey),
          physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
          slivers: [
            SliverOverlapInjector(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            ),
            child,
          ],
        );
      },
    );
  }
}

class _ServiceDetailsBanner extends StatelessWidget {
  final ServiceDetailsController serviceDetailsController;
  final Discount discount;

  const _ServiceDetailsBanner({
    required this.serviceDetailsController,
    required this.discount,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: light.cardColor, width: Get.width, height: 120),
        CustomImage(
          width: Get.width,
          height: 120,
          image: serviceDetailsController.serviceDetailsModel?.content?.coverImageFullPath ?? "",
          placeholder: Images.servicePlaceholder,
        ),
        if (discount.discountAmount != null && discount.discountAmount! > 0.0)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeSmall,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(Dimensions.paddingSizeDefault),
                ),
                color: Theme.of(context).colorScheme.error,
              ),
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                child: Center(
                  child: Text(
                    PriceConverter.percentageCalculation(
                      '',
                      discount.discountAmount.toString(),
                      discount.discountAmountType.toString(),
                    ),
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: light.cardColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ServiceDetailsInfoHeader extends StatelessWidget {
  final ServiceDetailsController serviceDetailsController;
  final Discount discount;

  const _ServiceDetailsInfoHeader({
    required this.serviceDetailsController,
    required this.discount,
  });

  @override
  Widget build(BuildContext context) {
    final content = serviceDetailsController.serviceDetailsModel?.content;
    if (content == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: context.customThemeColors.lightShadow,
      ),
      child: Column(
        children: [
          const SizedBox(height: Dimensions.paddingSizeExtraLarge),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
                child: CustomImage(
                  height: 80,
                  width: 80,
                  image: content.thumbnailFullPath ?? "",
                  placeholder: Images.servicePlaceholder,
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content.name ?? '',
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                    ),
                    Row(
                      children: [
                        Image(image: AssetImage(Images.starIcon)),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          (content.avgRating ?? 0).toStringAsFixed(2),
                          style: robotoBold.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Text(
                          "(${content.ratingCount ?? ""})",
                          style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ],
                    ),
                    if (serviceDetailsController.variantList.isNotEmpty)
                      Row(
                        children: [
                          Text(
                            "start_form".tr,
                            style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                          if ((discount.discountAmount ?? 0) > 0)
                            Text(
                              PriceConverter.convertPrice(
                                double.tryParse(serviceDetailsController.variantList[0].price.toString()),
                              ),
                              style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault,
                                color: Theme.of(context).colorScheme.error,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                          Text(
                            PriceConverter.convertPrice(
                              double.parse(serviceDetailsController.variantList[0].price.toString()),
                              discount: double.parse('${discount.discountAmount}'),
                              discountType: discount.discountAmountType ?? "",
                            ).toString(),
                            style: robotoBold.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: context.adaptivePrimaryColor,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text(
            content.shortDescription ?? '',
            textAlign: TextAlign.justify,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ],
      ),
    );
  }
}

class TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;
  final String serviceId;

  TabBarDelegate({required this.tabController, required this.serviceId});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).cardColor,
      child: GetBuilder<ServiceDetailsController>(
        builder: (serviceTabController) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
            child: Container(
              height: Dimensions.paddingSizeExtraLarge * 2,
              width: Get.width,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    width: 1,
                    color: context.adaptivePrimaryColor.withValues(alpha: 0.3),
                  ),
                ),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                tabAlignment: TabAlignment.start,
                isScrollable: true,
                unselectedLabelColor: Theme.of(context).hintColor,
                controller: tabController,
                indicatorColor: context.tabIndicatorColor,
                indicatorWeight: 4,
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeLarge,
                ),
                labelColor: context.tabSelectedColor,
                unselectedLabelStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
                labelStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                onTap: (int index) {
                  serviceTabController.onTabSelected(index, serviceId);
                },
                tabs: serviceTabController.myTabs,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  double get maxExtent => Dimensions.paddingSizeExtraLarge * 2;

  @override
  double get minExtent => Dimensions.paddingSizeExtraLarge * 2;

  @override
  bool shouldRebuild(covariant TabBarDelegate oldDelegate) {
    return oldDelegate.tabController != tabController || oldDelegate.serviceId != serviceId;
  }
}
