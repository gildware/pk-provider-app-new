import 'package:panun_kaergar_provider/common/enums/enums.dart';
import 'package:panun_kaergar_provider/common/model/api_response_model.dart';
import 'package:panun_kaergar_provider/common/repo/provider_cache_repo.dart';
import 'package:panun_kaergar_provider/util/app_constants.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get_connect/http/src/response/response.dart';

class ServiceDetailsRepo extends ProviderCacheRepo {
  ServiceDetailsRepo({required super.apiClient, required super.sharedPreferences});

  Future<Response> getServiceDetailsData(String serviceId) async {
    return await apiClient.getData(_serviceDetailsUri(serviceId));
  }

  Future<ApiResponseModel<Response>> getServiceDetailsDataCached({
    required String serviceId,
    required DataSourceEnum source,
  }) {
    return fetchData(_serviceDetailsUri(serviceId), source: source);
  }

  Future<Response> getServiceFAQData(String serviceId) async {
    return await apiClient.getData(_serviceFaqUri(serviceId));
  }

  Future<ApiResponseModel<Response>> getServiceFAQDataCached({
    required String serviceId,
    required DataSourceEnum source,
  }) {
    return fetchData(_serviceFaqUri(serviceId), source: source);
  }

  String _serviceDetailsUri(String serviceId) {
    return '${AppConstants.serviceDetailsUrl}/$serviceId';
  }

  String _serviceFaqUri(String serviceId) {
    return '${AppConstants.serviceFaqUrl}?limit=30&offset=1&service_id=$serviceId';
  }
}
