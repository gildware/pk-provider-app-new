import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';


class CategoryItem extends StatelessWidget {
  const CategoryItem({
    super.key,
    required this.title,
    required this.selectedCategory,
    required this.cacheKey,
    required this.resolveImageUrl,
    required this.index,
  });
  final String title;
  final String cacheKey;
  final String Function() resolveImageUrl;
  final String selectedCategory;
  final int index;



  @override
  Widget build(BuildContext context) {
    return GetBuilder<ServiceCategoryController>(builder: (serviceCategoryController){
      return Container(
        decoration: BoxDecoration(
          color:  Theme.of(context).cardColor,
          borderRadius: BorderRadius.only(
            bottomRight:  (index+1) == serviceCategoryController.selectedCategory ?  const Radius.circular(15) :  const Radius.circular(0),
            topRight: (index-1) == serviceCategoryController.selectedCategory  ?  const Radius.circular(15) :  const Radius.circular(0),
          ),
        ),
        padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall),
        child: Container(
          decoration: BoxDecoration(
            color: selectedCategory == title ? Get.isDarkMode? Theme.of(context).colorScheme.surface : Theme.of(context).primaryColor.withValues(alpha:.07) : Theme.of(context).cardColor,
            borderRadius: BorderRadius.only(
              topLeft: selectedCategory == title ?  const Radius.circular(15) :  const Radius.circular(0),
              bottomLeft: selectedCategory == title ?  const Radius.circular(15) :  const Radius.circular(0),
              bottomRight: selectedCategory == title ?  const Radius.circular(0) :  const Radius.circular(15),
              topRight: selectedCategory == title ?  const Radius.circular(0) :  const Radius.circular(15),
            ),
          ),

          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall -1),

          child: Container(
            decoration: BoxDecoration(
              boxShadow: selectedCategory == title ? context.customThemeColors.lightShadow : null,
              borderRadius: const BorderRadius.all(Radius.circular(15)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(15)),
              child: Builder(
                builder: (context) {
                  const sectionSize = 64.0;
                  const iconSize = 52.0;

                  final isSelected = selectedCategory == title;
                  final selectedSurface = Theme.of(context).colorScheme.primary;
                  final selectedForeground = Theme.of(context).colorScheme.onPrimary;
                  final imageAreaColor = isSelected
                      ? selectedSurface
                      : (Get.isDarkMode ? Theme.of(context).cardColor : Colors.white);
                  final textAreaColor = Theme.of(context).cardColor;

                  Widget icon = CategoryIconImage(
                    cacheKey: cacheKey,
                    resolveImageUrl: resolveImageUrl,
                    height: iconSize,
                    width: iconSize,
                    fit: BoxFit.contain,
                  );

                  if (isSelected) {
                    icon = ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        selectedForeground,
                        BlendMode.srcIn,
                      ),
                      child: icon,
                    );
                  }

                  return Column(
                    children: [
                      SizedBox(
                        width: sectionSize + 21,
                        height: sectionSize,
                        child: ColoredBox(
                          color: imageAreaColor,
                          child: Center(child: icon),
                        ),
                      ),
                      SizedBox(
                        width: sectionSize + 21,
                        height: sectionSize,
                        child: ColoredBox(
                          color: textAreaColor,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Center(
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: robotoMedium.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  height: 1.15,
                                  color: isSelected
                                      ? context.tabSelectedColor
                                      : Theme.of(context).hintColor,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                maxLines: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
    });
  }
}
