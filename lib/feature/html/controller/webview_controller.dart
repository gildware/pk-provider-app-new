import 'package:panun_kaergar_provider/common/enums/enums.dart';
import 'package:panun_kaergar_provider/feature/html/model/pages_details_model.dart';
import 'package:panun_kaergar_provider/feature/html/repository/html_repo.dart';
import 'package:panun_kaergar_provider/helper/data_sync_helper.dart';
import 'package:get/get.dart';


class HtmlViewController extends GetxController implements GetxService{
  final HtmlRepository htmlRepository;
  HtmlViewController({required this.htmlRepository});

  PageDetailsModel? _pageDetailsModel;
  PageDetailsModel? get pageDetailsModel => _pageDetailsModel;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _currentPageKey;
  String? get currentPageKey => _currentPageKey;

  final Map<String, PageDetailsModel> _memoryCache = {};

  Future<void> getPagesContent(String pageKey) async {
    if (pageKey.isEmpty) return;

    final cached = _memoryCache[pageKey];
    _currentPageKey = pageKey;

    if (cached != null) {
      _pageDetailsModel = cached;
      _isLoading = false;
      update();
    } else {
      _pageDetailsModel = null;
      _isLoading = true;
      update();
    }

    await DataSyncHelper.fetchAndSyncData(
      fetchFromLocal: () => htmlRepository.getPagesContent(
        pageKey,
        source: DataSourceEnum.local,
      ),
      fetchFromClient: () => htmlRepository.getPagesContent(
        pageKey,
        source: DataSourceEnum.client,
      ),
      onResponse: (data, source) {
        if (_currentPageKey != pageKey) return;

        final content = data is Map ? data['content'] : null;
        final model = PageDetailsModel.fromJson(
          content is Map<String, dynamic>
              ? content
              : content is Map
                  ? Map<String, dynamic>.from(content)
                  : null,
        );

        if (model.content == null && model.title == null) {
          if (source == DataSourceEnum.client) {
            _isLoading = false;
            update();
          }
          return;
        }

        _pageDetailsModel = model;
        _memoryCache[pageKey] = model;
        _isLoading = false;
        update();
      },
      suppressErrorWhenLocalSucceeded: true,
      backgroundClientRefresh: cached != null,
    );

    if (_currentPageKey == pageKey && _isLoading) {
      _isLoading = false;
      update();
    }
  }
}
