import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class OpenRequestFilters extends StatelessWidget {
  const OpenRequestFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OpenRequestController>(
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                itemCount: OpenRequestController.dateRanges.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final key = OpenRequestController.dateRanges[index];
                  final selected = controller.dateRange == key;
                  return _Pill(
                    label: key.tr,
                    selected: selected,
                    onTap: () => controller.setDateRange(key),
                  );
                },
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              child: Row(
                children: [
                  _FilterButton(
                    icon: Icons.category_outlined,
                    label: controller.categoryLabel ?? 'category'.tr,
                    active: controller.categoryId != null,
                    onTap: () => _openOptions(
                      context,
                      title: 'category'.tr,
                      options: controller.categories,
                      selectedId: controller.categoryId,
                      onSelected: controller.setCategory,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _FilterButton(
                    icon: Icons.account_tree_outlined,
                    label: controller.subcategoryLabel ?? 'sub_category'.tr,
                    active: controller.subcategoryId != null,
                    onTap: () => _openOptions(
                      context,
                      title: 'sub_category'.tr,
                      options: controller.subcategoriesForSelectedCategory,
                      selectedId: controller.subcategoryId,
                      onSelected: controller.setSubcategory,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _FilterButton(
                    icon: Icons.place_outlined,
                    label: controller.areaLabel ?? 'area'.tr,
                    active: controller.areaId != null,
                    onTap: () => _openOptions(
                      context,
                      title: 'area'.tr,
                      options: controller.areas,
                      selectedId: controller.areaId,
                      onSelected: controller.setArea,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _FilterButton(
                    icon: Icons.sort,
                    label: 'sort_${controller.sort}'.tr,
                    active: controller.sort != 'date',
                    onTap: () => _openSort(context, controller),
                  ),
                  if (controller.hasActiveFilters) ...[
                    const SizedBox(width: 8),
                    _FilterButton(
                      icon: Icons.close,
                      label: 'clear_all'.tr,
                      active: false,
                      onTap: controller.clearFilters,
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _openOptions(
    BuildContext context, {
    required String title,
    required List<OpenRequestFilterOption> options,
    required String? selectedId,
    required ValueChanged<String?> onSelected,
  }) {
    Get.bottomSheet(
      _OptionSheet(
        title: title,
        options: options,
        selectedId: selectedId,
        onSelected: onSelected,
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  void _openSort(BuildContext context, OpenRequestController controller) {
    Get.bottomSheet(
      _OptionSheet(
        title: 'sort'.tr,
        options: OpenRequestController.sortOptions
            .map((key) => OpenRequestFilterOption(id: key, name: 'sort_$key'.tr))
            .toList(),
        selectedId: controller.sort,
        includeAll: false,
        onSelected: (id) {
          if (id != null) {
            controller.setSort(id);
          }
        },
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Pill({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? Theme.of(context).primaryColor
                : Theme.of(context).hintColor.withValues(alpha: 0.25),
          ),
        ),
        child: Text(
          label,
          style: robotoMedium.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: selected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _FilterButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? Theme.of(context).primaryColor : Theme.of(context).hintColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: active ? Theme.of(context).primaryColor : Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.keyboard_arrow_down, size: 16, color: color),
          ],
        ),
      ),
    );
  }
}

class _OptionSheet extends StatelessWidget {
  final String title;
  final List<OpenRequestFilterOption> options;
  final String? selectedId;
  final bool includeAll;
  final ValueChanged<String?> onSelected;

  const _OptionSheet({
    required this.title,
    required this.options,
    required this.selectedId,
    required this.onSelected,
    this.includeAll = true,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <OpenRequestFilterOption>[
      if (includeAll) OpenRequestFilterOption(id: '', name: 'all'.tr),
      ...options,
    ];

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).hintColor.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            ),
          ),
          Flexible(
            child: options.isEmpty && !includeAll
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('no_data_found'.tr, style: robotoRegular),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: rows.length,
                    itemBuilder: (context, index) {
                      final option = rows[index];
                      final selected = (selectedId ?? '') == option.id;
                      return ListTile(
                        title: Text(option.name, style: selected ? robotoMedium : robotoRegular),
                        trailing: selected
                            ? Icon(Icons.check, color: Theme.of(context).primaryColor)
                            : null,
                        onTap: () {
                          Get.back();
                          onSelected(option.id.isEmpty ? null : option.id);
                        },
                      );
                    },
                  ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}
