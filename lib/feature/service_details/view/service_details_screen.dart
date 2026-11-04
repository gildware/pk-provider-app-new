import 'package:panun_kaergar_provider/feature/service_details/controller/service_details_tab_controller.dart';
import 'package:panun_kaergar_provider/feature/service_details/model/service_details_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/price_table_screen.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_details_collapsed_header.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_details_faq_section.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_details_hero_header.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_details_shimmer_widget.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_info_card.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_overview.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_overview_shimmer.dart';
import 'package:panun_kaergar_provider/helper/decorated_tab_bar.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final String serviceId;
  final Discount discount;

  const ServiceDetailsScreen({
    super.key,
    required this.serviceId,
    required this.discount,
  });

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  final ScrollController _mobileScrollController = ScrollController();
  final ValueNotifier<bool> _showChromeNotifier = ValueNotifier(false);
  final ValueNotifier<bool> _tabsStuckNotifier = ValueNotifier(false);
  final ValueNotifier<bool> _tabsDockedNotifier = ValueNotifier(false);
  TabController? _attachedMobileTabController;
  bool _hasFaqsForTabListener = false;
  ServiceModel? _serviceForTabListener;
  double _mobileTopInset = 0;
  double _mobileCardHeight = 112;

  static const double _collapseHysteresis = 32;
  static const double _mobileHeroHeight = ServiceDetailsHeroHeader.mobileHeroHeight;
  static const double _collapsedHeaderContentHeight = 56;

  double get _mobileCardHalfHeight => _mobileCardHeight / 2;

  double get _mobileHeaderStackHeight => _mobileHeroHeight + _mobileCardHalfHeight;

  double get _mobileCollapseThreshold =>
      _mobileCardHalfHeight + (_mobileCardHeight * 0.4);

  double _headerChromeHeight(double topInset) => topInset + _collapsedHeaderContentHeight;

  double _tabStickScrollThreshold(double topInset) =>
      _mobileHeaderStackHeight - _headerChromeHeight(topInset);

  void _resetScrollChrome() {
    _showChromeNotifier.value = false;
    _tabsStuckNotifier.value = false;
    _tabsDockedNotifier.value = false;
  }

  void _updateScrollChrome({
    required bool showChrome,
    required bool tabsStuck,
    required bool tabsDocked,
  }) {
    if (_showChromeNotifier.value != showChrome) {
      _showChromeNotifier.value = showChrome;
    }
    if (_tabsStuckNotifier.value != tabsStuck) {
      _tabsStuckNotifier.value = tabsStuck;
    }
    if (_tabsDockedNotifier.value != tabsDocked) {
      _tabsDockedNotifier.value = tabsDocked;
    }
  }

  @override
  void initState() {
    super.initState();
    _resetScrollChrome();
    _mobileScrollController.addListener(_onMobileScroll);
    if (!Get.isRegistered<ServiceDetailsTabController>()) {
      Get.put(ServiceDetailsTabController());
    }
    // Start fetch immediately so the first frame can show the service shimmer
    // (same pattern as the user app) instead of a flash of empty/no-data.
    Get.find<ServiceDetailsController>().getServiceDetailsData(widget.serviceId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_mobileScrollController.hasClients) {
        _mobileScrollController.jumpTo(0);
      }
      if (Get.isRegistered<ServiceDetailsTabController>()) {
        Get.find<ServiceDetailsTabController>()
            .updateServicePageCurrentState(ServiceTabControllerState.serviceOverview);
      }
    });
  }

  @override
  void dispose() {
    _mobileScrollController.removeListener(_onMobileScroll);
    _mobileScrollController.dispose();
    _showChromeNotifier.dispose();
    _tabsStuckNotifier.dispose();
    _tabsDockedNotifier.dispose();
    _attachedMobileTabController?.removeListener(_handleMobileTabChange);
    super.dispose();
  }

  void _onMobileScroll() {
    if (!_mobileScrollController.hasClients) {
      return;
    }

    final position = _mobileScrollController.position;
    if (!position.hasContentDimensions || !position.hasPixels) {
      return;
    }

    final offset = position.pixels;
    final maxExtent = position.maxScrollExtent;
    final chromeThreshold = _mobileCollapseThreshold;
    final stickThreshold = _tabStickScrollThreshold(_mobileTopInset);
    final unstickChromeThreshold = chromeThreshold - _collapseHysteresis;
    final unstickTabsThreshold = stickThreshold - _collapseHysteresis;

    final showChrome = _showChromeNotifier.value;
    final tabsStuck = _tabsStuckNotifier.value;
    final tabsDocked = _tabsDockedNotifier.value;

    final shouldShowChrome = offset >= chromeThreshold;
    final shouldStickTabs = shouldShowChrome && offset >= stickThreshold;
    final shouldDockTabs = maxExtent > 0 && offset >= maxExtent - 1;

    if (!showChrome && shouldShowChrome) {
      _updateScrollChrome(
        showChrome: true,
        tabsStuck: shouldStickTabs,
        tabsDocked: shouldDockTabs,
      );
      return;
    }

    if (showChrome && offset <= unstickChromeThreshold) {
      _resetScrollChrome();
      return;
    }

    if (!showChrome) {
      return;
    }

    final nextTabsDocked = tabsDocked
        ? offset > maxExtent - 1 - _collapseHysteresis
        : shouldDockTabs;
    final nextTabsStuck = tabsStuck
        ? offset > unstickTabsThreshold && !nextTabsDocked
        : shouldStickTabs && !nextTabsDocked;

    if (tabsStuck != nextTabsStuck || tabsDocked != nextTabsDocked) {
      _updateScrollChrome(
        showChrome: true,
        tabsStuck: nextTabsStuck,
        tabsDocked: nextTabsDocked,
      );
    }
  }

  void _attachMobileTabListener(
    TabController controller,
    bool hasFaqs,
    ServiceModel service,
  ) {
    if (_attachedMobileTabController == controller &&
        _serviceForTabListener?.id == service.id) {
      return;
    }
    _attachedMobileTabController?.removeListener(_handleMobileTabChange);
    _attachedMobileTabController = controller;
    _hasFaqsForTabListener = hasFaqs;
    _serviceForTabListener = service;
    _attachedMobileTabController!.addListener(_handleMobileTabChange);
  }

  void _handleMobileTabChange() {
    if (_attachedMobileTabController == null || _attachedMobileTabController!.indexIsChanging) {
      return;
    }
    final service = _serviceForTabListener;
    if (service == null) {
      return;
    }
    _onMobileTabTapped(
      _attachedMobileTabController!.index,
      _hasFaqsForTabListener,
      service,
    );
  }

  void _onMobileTabTapped(int index, bool hasFaqs, ServiceModel service) {
    final serviceId = service.id ?? widget.serviceId;
    Get.find<ServiceDetailsController>().onTabSelected(
      index,
      serviceId,
      hasFaqs: hasFaqs,
    );
  }

  Widget _buildOverviewTabContent(ServiceModel service, ServiceDetailsController controller) {
    final hasDescription = service.description?.trim().isNotEmpty ?? false;
    final description = hasDescription
        ? service.description!
        : (service.shortDescription ?? '');

    // List cards seed short text early; keep shimmer until overview_content arrives.
    if (controller.shouldShowOverviewSkeleton(widget.serviceId)) {
      return const ServiceOverviewShimmer();
    }

    return ServiceOverview(
      service: service,
      description: description,
    );
  }

  void _onMobileCardHeightChanged(double height) {
    if (!mounted || (height - _mobileCardHeight).abs() < 0.5) {
      return;
    }
    setState(() => _mobileCardHeight = height);
  }

  Widget _buildServiceHeader(
    BuildContext context,
    ServiceModel service,
    double lowestPrice,
  ) {
    final isDesktop = ResponsiveHelper.isDesktop(context) && !ResponsiveHelper.isTab(context);
    final isMobile = ResponsiveHelper.isMobile(context);

    return _ServiceDetailsFloatingHeader(
      service: service,
      discount: widget.discount,
      lowestPrice: lowestPrice,
      isDesktop: isDesktop,
      isMobile: isMobile,
      onMobileCardHeightChanged: isMobile ? _onMobileCardHeightChanged : null,
    );
  }

  Widget _buildMobileBody(
    BuildContext context,
    ServiceModel service,
    double lowestPrice,
    ServiceDetailsController detailsController,
  ) {
    if (!detailsController.faqAvailabilityResolved) {
      return Column(
        children: [
          _buildServiceHeader(context, service, lowestPrice),
          const Expanded(child: ServiceOverviewShimmer()),
        ],
      );
    }

    final hasFaqs = detailsController.hasFaqs;
    final serviceId = service.id ?? widget.serviceId;

    return GetBuilder<ServiceDetailsTabController>(
      builder: (tabController) {
        final tabLength = tabController.tabLength(hasFaqs: hasFaqs);
        if (tabController.controller == null || tabController.controller!.length != tabLength) {
          return Column(
            children: [
              _buildServiceHeader(context, service, lowestPrice),
              const Expanded(child: ServiceOverviewShimmer()),
            ],
          );
        }

        final tabViewKey = ValueKey<String>('service_tabs_${serviceId}_$tabLength');

        _attachMobileTabListener(tabController.controller!, hasFaqs, service);

        final topInset = MediaQuery.paddingOf(context).top;
        _mobileTopInset = topInset;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            NestedScrollView(
              key: tabViewKey,
              controller: _mobileScrollController,
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: _buildServiceHeader(context, service, lowestPrice),
                  ),
                  _ReactivePinnedTabHeader(
                    collapsedNotifier: _showChromeNotifier,
                    tabsStuckNotifier: _tabsStuckNotifier,
                    tabsDockedNotifier: _tabsDockedNotifier,
                    tabController: tabController.controller!,
                    tabs: tabController.serviceDetailsTabs(service, hasFaqs: hasFaqs),
                    onTabSelected: (index) => _onMobileTabTapped(index, hasFaqs, service),
                    service: service,
                    topInset: topInset,
                  ),
                ];
              },
              body: TabBarView(
                controller: tabController.controller,
                children: [
                  _ServiceDetailsTabBody(
                    storageKey: 'service_overview_tab_$serviceId',
                    child: SliverToBoxAdapter(
                      child: _buildOverviewTabContent(service, detailsController),
                    ),
                  ),
                  const _ServiceDetailsTabBody(
                    storageKey: 'service_price_tab',
                    child: PriceTableScreen(),
                  ),
                  if (hasFaqs)
                    _ServiceDetailsTabBody(
                      storageKey: 'service_faq_tab_$serviceId',
                      child: const SliverToBoxAdapter(
                        child: ServiceDetailsFaqSection(),
                      ),
                    ),
                  _ServiceDetailsReviewTab(
                    serviceId: serviceId,
                    storageKey: 'service_review_tab_$serviceId',
                  ),
                ],
              ),
            ),
            _StickyHeaderTabsOverlay(
              showChromeNotifier: _showChromeNotifier,
              tabsStuckNotifier: _tabsStuckNotifier,
              tabsDockedNotifier: _tabsDockedNotifier,
              service: service,
              tabController: tabController.controller!,
              tabs: tabController.serviceDetailsTabs(service, hasFaqs: hasFaqs),
              onTabSelected: (index) => _onMobileTabTapped(index, hasFaqs, service),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDesktopBody(
    BuildContext context,
    ServiceModel service,
    double lowestPrice,
    ServiceDetailsController detailsController,
  ) {
    if (!detailsController.faqAvailabilityResolved) {
      return Column(
        children: [
          const SizedBox(height: Dimensions.paddingSizeDefault),
          _buildServiceHeader(context, service, lowestPrice),
          const Expanded(child: ServiceOverviewShimmer()),
        ],
      );
    }

    final hasFaqs = detailsController.hasFaqs;

    return Column(
      children: [
        const SizedBox(height: Dimensions.paddingSizeDefault),
        _buildServiceHeader(context, service, lowestPrice),
        GetBuilder<ServiceDetailsTabController>(
          builder: (tabController) {
            final tabLength = tabController.tabLength(hasFaqs: hasFaqs);
            if (tabController.controller == null || tabController.controller!.length != tabLength) {
              return const SizedBox(height: 52);
            }
            return Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: Container(
                  width: Get.width / 2,
                  color: Get.isDarkMode
                      ? Theme.of(context).scaffoldBackgroundColor
                      : Theme.of(context).cardColor,
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                  child: DecoratedTabBar(
                    decoration: BoxDecoration(
                      color: Get.isDarkMode
                          ? Theme.of(context).scaffoldBackgroundColor
                          : Theme.of(context).cardColor,
                    ),
                    tabBar: TabBar(
                      padding: EdgeInsets.zero,
                      unselectedLabelColor: context.tabUnselectedColor,
                      controller: tabController.controller,
                      labelColor: context.tabSelectedColor,
                      labelStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
                      indicatorColor: context.tabIndicatorColor,
                      indicatorPadding: const EdgeInsets.symmetric(horizontal: 12),
                      labelPadding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
                      indicatorWeight: 2,
                      dividerColor: Colors.transparent,
                      onTap: (index) => Get.find<ServiceDetailsController>().onTabSelected(
                        index,
                        service.id ?? widget.serviceId,
                        hasFaqs: hasFaqs,
                      ),
                      tabs: tabController.serviceDetailsTabs(service, hasFaqs: hasFaqs),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        GetBuilder<ServiceDetailsTabController>(
          builder: (tabController) {
            if (tabController.controller == null ||
                tabController.controller!.length != tabController.tabLength(hasFaqs: hasFaqs)) {
              return const SizedBox(height: 500);
            }
            return SizedBox(
              height: 500,
              child: TabBarView(
                key: ValueKey<String>('service_tabs_desktop_${service.id ?? widget.serviceId}_${tabController.controller!.length}'),
                controller: tabController.controller,
                children: [
                  SingleChildScrollView(
                    child: _buildOverviewTabContent(service, detailsController),
                  ),
                  const SingleChildScrollView(child: PriceTableScreenContent()),
                  if (hasFaqs)
                    const SingleChildScrollView(child: ServiceDetailsFaqSection()),
                  GetBuilder<ReviewController>(
                    builder: (reviewController) {
                      if (reviewController.isLoadingServiceReviews &&
                          !reviewController.isServiceReviewsLoadedFor(service.id ?? widget.serviceId)) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return SingleChildScrollView(
                        child: ServiceDetailsReview(
                          reviewList: reviewController.serviceReviewList ?? [],
                          rating: reviewController.serviceRating,
                          scrollController: reviewController.scrollController,
                          serviceName: service.name,
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobileHero = ResponsiveHelper.isMobile(context) || ResponsiveHelper.isTab(context);

    final screen = Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: isMobileHero
          ? null
          : CustomAppBar(title: 'service_details'.tr),
      body: GetBuilder<ServiceDetailsController>(
        builder: (detailsController) {
          if (detailsController.shouldShowServiceShimmer(widget.serviceId)) {
            return const ServiceDetailsShimmerWidget();
          }

          final content = detailsController.serviceDetailsModel?.content;
          if (content != null) {
            final lowestPrice = detailsController.displayLowestPrice;

            return SizedBox(
              width: Dimensions.webMaxWidth,
              child: ResponsiveHelper.isMobile(context)
                  ? _buildMobileBody(context, content, lowestPrice, detailsController)
                  : _buildDesktopBody(context, content, lowestPrice, detailsController),
            );
          }

          // Still loading / no profile yet — keep skeleton (user-app parity).
          if (detailsController.isLoading) {
            return const ServiceDetailsShimmerWidget();
          }

          return NoDataScreen(text: 'no_data_found'.tr, type: NoDataType.service);
        },
      ),
    );

    if (!isMobileHero) {
      return screen;
    }

    return ValueListenableBuilder<bool>(
      valueListenable: _showChromeNotifier,
      builder: (context, isScrolled, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: isScrolled
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
          ),
          child: child!,
        );
      },
      child: screen,
    );
  }
}

class _ServiceDetailsTabBarRow extends StatelessWidget {
  final TabController tabController;
  final List<Widget> tabs;
  final ValueChanged<int> onTabSelected;

  const _ServiceDetailsTabBarRow({
    required this.tabController,
    required this.tabs,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _ServiceDetailsTabBarDelegate.tabBarHeight,
      child: DecoratedTabBar(
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? Theme.of(context).scaffoldBackgroundColor
              : Theme.of(context).cardColor,
        ),
        tabBar: TabBar(
          padding: EdgeInsets.zero,
          unselectedLabelColor: context.tabUnselectedColor,
          controller: tabController,
          labelColor: context.tabSelectedColor,
          labelStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
          indicatorColor: context.tabIndicatorColor,
          indicatorPadding: const EdgeInsets.symmetric(horizontal: 12),
          labelPadding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
          indicatorWeight: 2,
          dividerColor: Colors.transparent,
          onTap: onTabSelected,
          tabs: tabs,
        ),
      ),
    );
  }
}

class _StickyHeaderTabsOverlay extends StatefulWidget {
  final ValueNotifier<bool> showChromeNotifier;
  final ValueNotifier<bool> tabsStuckNotifier;
  final ValueNotifier<bool> tabsDockedNotifier;
  final ServiceModel service;
  final TabController tabController;
  final List<Widget> tabs;
  final ValueChanged<int> onTabSelected;

  const _StickyHeaderTabsOverlay({
    required this.showChromeNotifier,
    required this.tabsStuckNotifier,
    required this.tabsDockedNotifier,
    required this.service,
    required this.tabController,
    required this.tabs,
    required this.onTabSelected,
  });

  @override
  State<_StickyHeaderTabsOverlay> createState() => _StickyHeaderTabsOverlayState();
}

class _StickyHeaderTabsOverlayState extends State<_StickyHeaderTabsOverlay> {
  @override
  void initState() {
    super.initState();
    widget.showChromeNotifier.addListener(_onChanged);
    widget.tabsStuckNotifier.addListener(_onChanged);
    widget.tabsDockedNotifier.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant _StickyHeaderTabsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showChromeNotifier != widget.showChromeNotifier) {
      oldWidget.showChromeNotifier.removeListener(_onChanged);
      widget.showChromeNotifier.addListener(_onChanged);
    }
    if (oldWidget.tabsStuckNotifier != widget.tabsStuckNotifier) {
      oldWidget.tabsStuckNotifier.removeListener(_onChanged);
      widget.tabsStuckNotifier.addListener(_onChanged);
    }
    if (oldWidget.tabsDockedNotifier != widget.tabsDockedNotifier) {
      oldWidget.tabsDockedNotifier.removeListener(_onChanged);
      widget.tabsDockedNotifier.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    widget.showChromeNotifier.removeListener(_onChanged);
    widget.tabsStuckNotifier.removeListener(_onChanged);
    widget.tabsDockedNotifier.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final showChrome = widget.showChromeNotifier.value;
    final tabsStuck = widget.tabsStuckNotifier.value;
    final tabsDocked = widget.tabsDockedNotifier.value;
    if (!showChrome || tabsDocked) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Material(
        elevation: tabsStuck ? 2 : 0,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ServiceDetailsCollapsedHeader(service: widget.service),
            if (tabsStuck)
              _ServiceDetailsTabBarRow(
                tabController: widget.tabController,
                tabs: widget.tabs,
                onTabSelected: widget.onTabSelected,
              ),
          ],
        ),
      ),
    );
  }
}

class _ReactivePinnedTabHeader extends StatefulWidget {
  final ValueNotifier<bool> collapsedNotifier;
  final ValueNotifier<bool> tabsStuckNotifier;
  final ValueNotifier<bool> tabsDockedNotifier;
  final TabController tabController;
  final List<Widget> tabs;
  final ValueChanged<int> onTabSelected;
  final ServiceModel service;
  final double topInset;

  const _ReactivePinnedTabHeader({
    required this.collapsedNotifier,
    required this.tabsStuckNotifier,
    required this.tabsDockedNotifier,
    required this.tabController,
    required this.tabs,
    required this.onTabSelected,
    required this.service,
    required this.topInset,
  });

  @override
  State<_ReactivePinnedTabHeader> createState() => _ReactivePinnedTabHeaderState();
}

class _ReactivePinnedTabHeaderState extends State<_ReactivePinnedTabHeader> {
  @override
  void initState() {
    super.initState();
    widget.collapsedNotifier.addListener(_onCollapsedChanged);
    widget.tabsStuckNotifier.addListener(_onCollapsedChanged);
    widget.tabsDockedNotifier.addListener(_onCollapsedChanged);
  }

  @override
  void didUpdateWidget(covariant _ReactivePinnedTabHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collapsedNotifier != widget.collapsedNotifier) {
      oldWidget.collapsedNotifier.removeListener(_onCollapsedChanged);
      widget.collapsedNotifier.addListener(_onCollapsedChanged);
    }
    if (oldWidget.tabsStuckNotifier != widget.tabsStuckNotifier) {
      oldWidget.tabsStuckNotifier.removeListener(_onCollapsedChanged);
      widget.tabsStuckNotifier.addListener(_onCollapsedChanged);
    }
    if (oldWidget.tabsDockedNotifier != widget.tabsDockedNotifier) {
      oldWidget.tabsDockedNotifier.removeListener(_onCollapsedChanged);
      widget.tabsDockedNotifier.addListener(_onCollapsedChanged);
    }
  }

  @override
  void dispose() {
    widget.collapsedNotifier.removeListener(_onCollapsedChanged);
    widget.tabsStuckNotifier.removeListener(_onCollapsedChanged);
    widget.tabsDockedNotifier.removeListener(_onCollapsedChanged);
    super.dispose();
  }

  void _onCollapsedChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final showChrome = widget.collapsedNotifier.value;
    final tabsStuck = widget.tabsStuckNotifier.value;
    final tabsDocked = widget.tabsDockedNotifier.value;

    return SliverOverlapAbsorber(
      handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
      sliver: SliverPersistentHeader(
        pinned: true,
        floating: false,
        delegate: _ServiceDetailsTabBarDelegate(
          showChrome: showChrome,
          tabsStuck: tabsStuck,
          tabsDocked: tabsDocked,
          tabController: widget.tabController,
          tabs: widget.tabs,
          onTabSelected: widget.onTabSelected,
          service: widget.service,
          topInset: widget.topInset,
        ),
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

class _ServiceDetailsReviewTab extends StatelessWidget {
  final String serviceId;
  final String storageKey;

  const _ServiceDetailsReviewTab({
    required this.serviceId,
    required this.storageKey,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ReviewController>(
      builder: (reviewController) {
        return Builder(
          builder: (context) {
            return CustomScrollView(
              key: PageStorageKey<String>(storageKey),
              physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
              slivers: [
                SliverOverlapInjector(
                  handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                ),
                if (reviewController.isLoadingServiceReviews &&
                    !reviewController.isServiceReviewsLoadedFor(serviceId))
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  ServiceDetailsReview(
                    reviewList: reviewController.serviceReviewList ?? [],
                    rating: reviewController.serviceRating,
                    scrollController: reviewController.scrollController,
                    serviceName: Get.find<ServiceDetailsController>()
                        .serviceDetailsModel
                        ?.content
                        ?.name,
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ServiceDetailsTabBarDelegate extends SliverPersistentHeaderDelegate {
  final bool showChrome;
  final bool tabsStuck;
  final bool tabsDocked;
  final TabController tabController;
  final List<Widget> tabs;
  final ValueChanged<int> onTabSelected;
  final ServiceModel service;
  final double topInset;

  static const double tabBarHeight = 52;
  static const double _collapsedHeaderHeight = 56;

  _ServiceDetailsTabBarDelegate({
    required this.showChrome,
    required this.tabsStuck,
    required this.tabsDocked,
    required this.tabController,
    required this.tabs,
    required this.onTabSelected,
    required this.service,
    required this.topInset,
  });

  bool get _showInlineHeader => showChrome && tabsDocked;

  bool get _hideSliverTabs => tabsStuck && !tabsDocked;

  double get _collapsedExtent => tabBarHeight + _collapsedHeaderHeight + topInset;

  @override
  double get minExtent => _showInlineHeader ? _collapsedExtent : tabBarHeight;

  @override
  double get maxExtent => _showInlineHeader ? _collapsedExtent : tabBarHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    if (_hideSliverTabs) {
      return SizedBox(
        height: tabBarHeight,
        child: ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: const SizedBox.shrink(),
        ),
      );
    }

    final headerHeight = _showInlineHeader ? _collapsedHeaderHeight + topInset : 0.0;
    final totalHeight = _showInlineHeader ? _collapsedExtent : tabBarHeight;

    return SizedBox(
      height: totalHeight,
      child: Column(
        children: [
          if (_showInlineHeader)
            SizedBox(
              height: headerHeight,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.primary,
                child: Padding(
                  padding: EdgeInsets.only(top: topInset),
                  child: ServiceDetailsCollapsedHeader(
                    service: service,
                    useSafeArea: false,
                  ),
                ),
              ),
            ),
          Expanded(
            child: _ServiceDetailsTabBarRow(
              tabController: tabController,
              tabs: tabs,
              onTabSelected: onTabSelected,
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ServiceDetailsTabBarDelegate oldDelegate) {
    return oldDelegate.showChrome != showChrome ||
        oldDelegate.tabsStuck != tabsStuck ||
        oldDelegate.tabsDocked != tabsDocked ||
        oldDelegate.tabController != tabController ||
        oldDelegate.tabs != tabs ||
        oldDelegate.service.id != service.id ||
        oldDelegate.topInset != topInset;
  }
}

class _ServiceDetailsFloatingHeader extends StatefulWidget {
  final ServiceModel service;
  final Discount discount;
  final double lowestPrice;
  final bool isDesktop;
  final bool isMobile;
  final ValueChanged<double>? onMobileCardHeightChanged;

  const _ServiceDetailsFloatingHeader({
    required this.service,
    required this.discount,
    required this.lowestPrice,
    required this.isDesktop,
    required this.isMobile,
    this.onMobileCardHeightChanged,
  });

  @override
  State<_ServiceDetailsFloatingHeader> createState() => _ServiceDetailsFloatingHeaderState();
}

class _ServiceDetailsFloatingHeaderState extends State<_ServiceDetailsFloatingHeader> {
  final GlobalKey _cardKey = GlobalKey();
  double _cardHeight = 112;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(_measureCard);
  }

  @override
  void didUpdateWidget(covariant _ServiceDetailsFloatingHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service.id != widget.service.id ||
        oldWidget.lowestPrice != widget.lowestPrice) {
      WidgetsBinding.instance.addPostFrameCallback(_measureCard);
    }
  }

  void _measureCard(_) {
    if (!mounted) {
      return;
    }

    final renderBox = _cardKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) {
      return;
    }

    final measuredHeight = renderBox.size.height;
    if ((measuredHeight - _cardHeight).abs() > 0.5) {
      setState(() => _cardHeight = measuredHeight);
      widget.onMobileCardHeightChanged?.call(measuredHeight);
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_measureCard);

    final cardHalfHeight = widget.isMobile ? _cardHeight / 2 : 0.0;
    final card = ServiceInformationCard(
      key: _cardKey,
      discount: widget.discount,
      service: widget.service,
      lowestPrice: widget.lowestPrice,
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.all(
                widget.isDesktop ? const Radius.circular(8) : Radius.zero,
              ),
              child: ServiceDetailsHeroHeader(
                service: widget.service,
                showOverlayActions: !widget.isDesktop,
                contentBottomInset: widget.isMobile
                    ? cardHalfHeight + Dimensions.paddingSizeEight
                    : Dimensions.paddingSizeLarge,
              ),
            ),
            SizedBox(height: widget.isMobile ? cardHalfHeight : 120),
          ],
        ),
        if (widget.isMobile)
          Positioned(
            top: ServiceDetailsHeroHeader.mobileHeroHeight - cardHalfHeight,
            left: Dimensions.paddingSizeSmall,
            right: Dimensions.paddingSizeSmall,
            child: card,
          )
        else
          Positioned(
            bottom: 52,
            left: Dimensions.paddingSizeSmall,
            right: Dimensions.paddingSizeSmall,
            child: card,
          ),
      ],
    );
  }
}
