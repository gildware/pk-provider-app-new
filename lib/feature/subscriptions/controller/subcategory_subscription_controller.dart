import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/helper/sub_category_image_enricher.dart';


class  SubcategorySubscriptionController extends GetxController implements GetxService{
  final SubscriptionRepo subscriptionRepo;
  SubcategorySubscriptionController({required this.subscriptionRepo});

  bool _isLoading= false;
  bool get isLoading => _isLoading;

  bool _isPaginationLoading= false;
  bool get isPaginationLoading => _isPaginationLoading;

  bool _isSubscribeButtonLoading= false;
  bool get isSubscribeButtonLoading => _isSubscribeButtonLoading;

  int _subscriptionIndex =- 1;
  int get  selectedSubscriptionIndex => _subscriptionIndex;

  List<SubscriptionModelData> _subscriptionList=[];
  List<SubscriptionModelData> get subscriptionList=> _subscriptionList;

  int? _pageSize;
  int? get pageSize => _pageSize;

  int _offset = 1;
  int get offset => _offset;

  int _totalSubscription = 0;
  int? get totalSubscription => _totalSubscription;

  final Map<String, int> _subscribedCategoryCounts = {};
  Map<String, int> get subscribedCategoryCounts => _subscribedCategoryCounts;
  Set<String> get subscribedCategoryIds => _subscribedCategoryCounts.keys.toSet();

  int countForCategory(String? categoryId) {
    if (categoryId == null || categoryId.isEmpty) {
      return _totalSubscription;
    }
    return _subscribedCategoryCounts[categoryId] ?? 0;
  }

  ScrollController scrollController = ScrollController();

  @override
  void onInit(){
    super.onInit();
    scrollController.addListener(() {
      int selectedSubCategory =  Get.find<ServiceCategoryController>().selectedSubsCategoryIndex;
      List<ServiceCategoryModel> ? serviceCategoryList = Get.find<ServiceCategoryController>().serviceCategoryList;

      if(scrollController.position.maxScrollExtent == scrollController.position.pixels) {
        if(_offset < _pageSize! ) {
          getMySubscriptionData(offset+1, true, categoryId : selectedSubCategory == 0 ? '' : serviceCategoryList?[selectedSubCategory].id.toString());
        }
      }
    });
  }

  Future<void> getMySubscriptionData(int offset, bool isFormPagination, {String? categoryId}) async {
    _offset = offset;
    if(!isFormPagination){
      _subscriptionList =[];
      _isLoading = true;
      update();
    }
    else{
      _isPaginationLoading = true;
      update();
    }
      Response response = await subscriptionRepo.getSubcategorySubscriptionList(offset, categoryId: categoryId);
      if(response.statusCode==200 && response.body['response_code']=="default_200"){
        List<dynamic> list =response.body['content']['data'];
        for (var element in list) {
          if(element['sub_category']!=null){
            _subscriptionList.add(SubscriptionModelData.fromJson(element));
          }
        }
        _pageSize  = response.body['content']['last_page'];
        if(categoryId == null){
          _totalSubscription = response.body['content']['total'];
        }
        if (await SubCategoryImageEnricher.warmForSubscriptions(_subscriptionList)) {
          update();
        }
      } else if(response.statusCode== 401){
        ApiChecker.checkApi(response);
      }
      else{
        // showCustomSnackBar(response.statusText);
      }
    _isPaginationLoading = false;
    _isLoading = false;
    update();
  }

  Future<void> refreshSubscribedCategoryIds() async {
    _subscribedCategoryCounts.clear();
    int offset = 1;
    int? lastPage;

    do {
      final response = await subscriptionRepo.getSubcategorySubscriptionList(offset, categoryId: '');
      if (response.statusCode != 200 || response.body['response_code'] != 'default_200') {
        break;
      }
      if (offset == 1) {
        _totalSubscription = response.body['content']['total'] ?? _totalSubscription;
      }
      final list = response.body['content']['data'] as List<dynamic>;
      for (final element in list) {
        if (element['sub_category'] != null && element['category_id'] != null) {
          final categoryId = element['category_id'].toString();
          _subscribedCategoryCounts[categoryId] = (_subscribedCategoryCounts[categoryId] ?? 0) + 1;
        }
      }
      lastPage = response.body['content']['last_page'];
      offset++;
    } while (offset <= (lastPage ?? 1) && lastPage != null);

    update();
  }

  void _decrementCategoryCount(String? categoryId) {
    if (categoryId == null) return;
    final remaining = (_subscribedCategoryCounts[categoryId] ?? 1) - 1;
    if (remaining <= 0) {
      _subscribedCategoryCounts.remove(categoryId);
    } else {
      _subscribedCategoryCounts[categoryId] = remaining;
    }
  }

  void removeSubscriptionItem(String id, {bool shouldUpdate = true}){

    for (var element in _subscriptionList) {
      if(element.subCategoryId == id){
        final categoryId = element.categoryId;
        _subscriptionList.remove(element);
        _totalSubscription --;
        _decrementCategoryCount(categoryId);
        break;
      }
    }

    if(shouldUpdate){
      update();
    }
  }

  Future<void> unsubscribeCategory(String id,int index) async {
    _isSubscribeButtonLoading = true;
    update();
    Response response = await subscriptionRepo.changeSubscriptionStatus(id);
    if(response.statusCode==200){
      final categoryId = subscriptionList[index].categoryId;
      subscriptionList.removeAt(index);
      _totalSubscription--;
      _decrementCategoryCount(categoryId);
    }
    _isSubscribeButtonLoading = false;
    update();
  }

  void changeSubscriptionIndex(int subscriptionIndex){
    _subscriptionIndex = subscriptionIndex;
    update();
  }
}