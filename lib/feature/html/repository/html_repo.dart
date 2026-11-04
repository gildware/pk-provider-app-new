import 'package:panun_kaergar_provider/common/model/api_response_model.dart';
import 'package:panun_kaergar_provider/common/repo/provider_cache_repo.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get_connect/http/src/response/response.dart';

class HtmlRepository extends ProviderCacheRepo {
  HtmlRepository({required super.apiClient, required super.sharedPreferences});

  Future<ApiResponseModel<Response>> getPagesContent(String pageKey, {required DataSourceEnum source}) {
    return fetchData('${AppConstants.pagesDetailsApi}/$pageKey', source: source);
  }
}
