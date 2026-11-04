import 'package:panun_kaergar_provider/feature/reporting/view/report_search_filter.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ReportAppBarView extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool? centerTitle;
  final Function()? onPressed;
  final String fromPage;
  final bool isFiltered;
  const ReportAppBarView({
    super.key,
    this.title,this.centerTitle=false, this.onPressed, required this.fromPage, this.isFiltered = false
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final titleStyle = robotoBold.copyWith(
      fontSize: Dimensions.fontSizeLarge,
      color: color,
    );

    return AppBar(
      elevation: 5,
      titleSpacing: 0,
      foregroundColor: color,
      iconTheme: IconThemeData(color: color, size: 20),
      surfaceTintColor: Theme.of(context).cardColor,
      backgroundColor: Theme.of(context).cardColor,
      shadowColor: Get.isDarkMode?Theme.of(context).primaryColor.withValues(alpha:0.5):Theme.of(context).primaryColor.withValues(alpha:0.1),
      centerTitle: centerTitle,
      titleTextStyle: titleStyle,
      title: Text(title!, style: titleStyle),
      leading: IconButton(
        onPressed: onPressed ?? (){
          Get.back();
        },
        icon: const Icon(Icons.arrow_back_ios, size: 20),
      ),
      actions: [
        InkWell(
          onTap: (){

            Get.to(()=>ReportSearchFilter(fromPage: fromPage,));
          },
          child: Container(
            padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(
                offset: const Offset(0, 2),
                blurRadius: 10,
                color: Get.isDarkMode ? Colors.grey.shade800 :  Colors.grey.shade200,
              )],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topRight,
              children: [
                Image.asset(Images.reportFilterIcon, height: 25, width: 25, color: context.adaptiveIconColor),
                isFiltered ? Positioned(
                  top: 0, right: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(2,0,2,0),
                    color: Theme.of(context).cardColor,
                    child: const Icon(Icons.circle, size: 10, color: Colors.red,),
                  ),
                ) : const SizedBox()
              ],
            )
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeDefault,)
      ],
    );
  }

  @override
  Size get preferredSize => const Size(double.maxFinite, 55);
}
