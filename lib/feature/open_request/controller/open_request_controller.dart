import 'package:get/get.dart';
import 'package:panun_kaergar_provider/feature/open_request/widget/open_request_interest_dialog.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class OpenRequestController extends GetxController implements GetxService {
  final OpenRequestRepo openRequestRepo;
  OpenRequestController({required this.openRequestRepo});

  static const List<String> dateRanges = [
    'all',
    'today',
    'this_week',
    'next_week',
    'this_month',
    'next_month',
  ];

  static const List<String> sortOptions = ['date', 'price', 'distance'];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _paginationLoading = false;
  bool get paginationLoading => _paginationLoading;

  int _offset = 1;
  int _lastPage = 1;
  int get offset => _offset;

  List<OpenRequestModel> _items = [];
  List<OpenRequestModel> get items => _items;

  int? _submittingId;
  int? get submittingId => _submittingId;

  int _pendingActionCount = 0;
  int get pendingActionCount => _pendingActionCount;

  String _dateRange = 'all';
  String get dateRange => _dateRange;

  String? _categoryId;
  String? get categoryId => _categoryId;

  String? _subcategoryId;
  String? get subcategoryId => _subcategoryId;

  String? _areaId;
  String? get areaId => _areaId;

  String _sort = 'date';
  String get sort => _sort;

  List<OpenRequestFilterOption> _categories = [];
  List<OpenRequestFilterOption> get categories => _categories;

  List<OpenRequestFilterOption> _subcategories = [];
  List<OpenRequestFilterOption> get subcategories => _subcategories;

  List<OpenRequestFilterOption> _areas = [];
  List<OpenRequestFilterOption> get areas => _areas;

  final ScrollController scrollController = ScrollController();

  Future<void>? _page1InFlight;

  List<OpenRequestFilterOption> get subcategoriesForSelectedCategory {
    if (_categoryId == null || _categoryId!.isEmpty) {
      return _subcategories;
    }
    return _subcategories.where((item) => item.categoryId == _categoryId).toList();
  }

  int get extraFilterCount {
    int count = 0;
    if (_categoryId != null && _categoryId!.isNotEmpty) count++;
    if (_subcategoryId != null && _subcategoryId!.isNotEmpty) count++;
    if (_areaId != null && _areaId!.isNotEmpty) count++;
    if (_sort != 'date') count++;
    return count;
  }

  bool get hasActiveFilters => _dateRange != 'all' || extraFilterCount > 0;

  String? get categoryLabel => _labelFor(_categories, _categoryId);
  String? get subcategoryLabel => _labelFor(_subcategories, _subcategoryId);
  String? get areaLabel => _labelFor(_areas, _areaId);

  String? _labelFor(List<OpenRequestFilterOption> options, String? id) {
    if (id == null || id.isEmpty) {
      return null;
    }
    for (final option in options) {
      if (option.id == id) {
        return option.name;
      }
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent == scrollController.position.pixels) {
        if (_offset < _lastPage && !_paginationLoading) {
          getList(_offset + 1);
        }
      }
    });
  }

  bool get _isPendingAdminVerification {
    if (!Get.isRegistered<UserProfileController>()) {
      return false;
    }
    return Get.find<UserProfileController>().isPendingAdminVerification;
  }

  void _clearOpenJobsForPendingApproval() {
    _items = [];
    _pendingActionCount = 0;
    _isLoading = false;
    _paginationLoading = false;
    update();
  }

  Future<void> getList(int offset, {bool reload = false}) async {
    if (_isPendingAdminVerification) {
      _clearOpenJobsForPendingApproval();
      return;
    }

    if (offset == 1 && _page1InFlight != null && !reload) {
      return _page1InFlight!;
    }

    final fetch = _fetchList(offset);
    if (offset == 1) {
      _page1InFlight = fetch;
    }
    try {
      await fetch;
    } finally {
      if (identical(_page1InFlight, fetch)) {
        _page1InFlight = null;
      }
    }
  }

  Future<void> _fetchList(int offset) async {
    _offset = offset;
    if (offset == 1) {
      _isLoading = true;
    } else {
      _paginationLoading = true;
    }
    update();

    final response = await openRequestRepo.getList(
      offset: offset,
      dateRange: _dateRange,
      categoryId: _categoryId,
      subcategoryId: _subcategoryId,
      areaId: _areaId,
      sort: _sort,
    );
    if (response.statusCode == 200 && response.body['content'] != null) {
      final content = response.body['content'];
      _lastPage = int.tryParse(content['last_page'].toString()) ?? 1;
      _parseFilterOptions(content['filters']);
      final List<dynamic> rows = content['data'] ?? [];
      final parsed = rows
          .whereType<Map>()
          .map((row) => OpenRequestModel.fromJson(Map<String, dynamic>.from(row)))
          .toList();
      if (offset == 1) {
        _items = parsed;
        _pendingActionCount = int.tryParse(content['pending_action_count']?.toString() ?? '') ?? _pendingActionCount;
      } else {
        _items.addAll(parsed);
      }
    } else if (offset == 1) {
      _items = [];
    }

    _isLoading = false;
    _paginationLoading = false;
    update();
  }

  Future<void> refreshPendingCount() async {
    if (_isPendingAdminVerification) {
      _pendingActionCount = 0;
      update();
      return;
    }

    final response = await openRequestRepo.getPendingCount();
    if (response.statusCode == 200 && response.body['content'] != null) {
      final content = response.body['content'];
      _pendingActionCount = int.tryParse(content['pending_action_count']?.toString() ?? '') ?? 0;
      update();
    }
  }

  void _parseFilterOptions(dynamic raw) {
    if (raw is! Map) {
      return;
    }
    _categories = _parseOptions(raw['categories']);
    _subcategories = _parseOptions(raw['subcategories']);
    _areas = _parseOptions(raw['areas']);
  }

  List<OpenRequestFilterOption> _parseOptions(dynamic raw) {
    if (raw is! List) {
      return [];
    }
    return raw
        .whereType<Map>()
        .map((row) => OpenRequestFilterOption.fromJson(Map<String, dynamic>.from(row)))
        .where((option) => option.id.isNotEmpty)
        .toList();
  }

  void setDateRange(String value) {
    if (_dateRange == value) {
      return;
    }
    _dateRange = value;
    getList(1, reload: true);
  }

  void setCategory(String? id) {
    _categoryId = (id == null || id.isEmpty) ? null : id;
    if (_subcategoryId != null) {
      final stillValid = subcategoriesForSelectedCategory.any((item) => item.id == _subcategoryId);
      if (!stillValid) {
        _subcategoryId = null;
      }
    }
    getList(1, reload: true);
  }

  void setSubcategory(String? id) {
    _subcategoryId = (id == null || id.isEmpty) ? null : id;
    if (_subcategoryId != null) {
      final match = _subcategories.where((item) => item.id == _subcategoryId);
      if (match.isNotEmpty && (match.first.categoryId ?? '').isNotEmpty) {
        _categoryId = match.first.categoryId;
      }
    }
    getList(1, reload: true);
  }

  void setArea(String? id) {
    _areaId = (id == null || id.isEmpty) ? null : id;
    getList(1, reload: true);
  }

  void setSort(String value) {
    _sort = value;
    getList(1, reload: true);
  }

  void clearFilters() {
    _dateRange = 'all';
    _categoryId = null;
    _subcategoryId = null;
    _areaId = null;
    _sort = 'date';
    getList(1, reload: true);
  }

  Future<void> expressInterest(OpenRequestModel item, {String? note}) async {
    if (!Get.find<UserProfileController>().ensureApprovedForWork()) {
      return;
    }
    if (item.interested || _submittingId != null) {
      return;
    }
    _submittingId = item.id;
    update();

    final response = await openRequestRepo.expressInterest(leadId: item.id, note: note);
    if (response.statusCode == 200) {
      final index = _items.indexWhere((e) => e.id == item.id);
      if (index != -1) {
        _items[index] = _items[index].copyWith(interested: true);
      }
      showCustomSnackBar('interest_sent'.tr, type: ToasterMessageType.success);
      unawaited(refreshPendingCount());
    } else {
      showCustomSnackBar(response.body['message']?.toString() ?? 'failed_to_submit_request'.tr);
    }

    _submittingId = null;
    update();
  }

  void confirmExpressInterest(OpenRequestModel item) {
    if (!Get.find<UserProfileController>().ensureApprovedForWork()) {
      return;
    }
    if (item.interested || _submittingId != null) {
      return;
    }
    Get.dialog(OpenRequestInterestDialog(
      item: item,
      onSubmit: (note) {
        Get.find<OpenRequestController>().expressInterest(
          item,
          note: note.isEmpty ? null : note,
        );
      },
    ));
  }

  void confirmRejectJob(OpenRequestModel item) {
    if (!Get.find<UserProfileController>().ensureApprovedForWork()) {
      return;
    }
    if (_submittingId != null) {
      return;
    }
    Get.dialog(OpenRequestInterestDialog(
      item: item,
      requireNote: true,
      titleKey: 'reject_job',
      hintLabelKey: 'reject_reason',
      hintFieldKey: 'write_reject_reason',
      submitKey: 'reject',
      submitColor: Get.theme.colorScheme.error,
      onSubmit: (note) {
        Get.find<OpenRequestController>().rejectJob(item, reason: note);
      },
    ));
  }

  Future<void> rejectJob(OpenRequestModel item, {required String reason}) async {
    if (_submittingId != null) {
      return;
    }
    _submittingId = item.id;
    update();

    final response = await openRequestRepo.rejectJob(leadId: item.id, reason: reason);
    if (response.statusCode == 200) {
      _items.removeWhere((e) => e.id == item.id);
      showCustomSnackBar('job_rejected'.tr, type: ToasterMessageType.success);
      unawaited(refreshPendingCount());
    } else {
      showCustomSnackBar(response.body['message']?.toString() ?? 'failed_to_submit_request'.tr);
    }

    _submittingId = null;
    update();
  }

  void confirmWithdrawInterest(OpenRequestModel item) {
    if (!item.interested || _submittingId != null) {
      return;
    }
    Get.dialog(
      ConfirmationDialog(
        icon: Images.warning,
        title: 'revoke_interest',
        description: 'revoke_interest_confirmation',
        yesButtonText: 'revoke',
        noButtonText: 'cancel',
        onYesPressed: () {
          Get.back();
          withdrawInterest(item);
        },
      ),
    );
  }

  Future<void> withdrawInterest(OpenRequestModel item) async {
    if (!item.interested || _submittingId != null) {
      return;
    }
    _submittingId = item.id;
    update();

    final response = await openRequestRepo.withdrawInterest(leadId: item.id);
    if (response.statusCode == 200) {
      final index = _items.indexWhere((e) => e.id == item.id);
      if (index != -1) {
        _items[index] = _items[index].copyWith(interested: false);
      }
      showCustomSnackBar('interest_revoked'.tr, type: ToasterMessageType.success);
      unawaited(refreshPendingCount());
    } else {
      showCustomSnackBar(response.body['message']?.toString() ?? 'failed_to_submit_request'.tr);
    }

    _submittingId = null;
    update();
  }
}
