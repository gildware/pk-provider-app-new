import 'package:panun_kaergar_provider/common/enums/enums.dart';
import 'package:panun_kaergar_provider/common/model/api_response_model.dart';
import 'package:panun_kaergar_provider/common/repo/provider_cache_repo.dart';
import 'package:panun_kaergar_provider/util/app_constants.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get_connect/http/src/response/response.dart';

class ReviewRepo extends ProviderCacheRepo {
  ReviewRepo({required super.apiClient, required super.sharedPreferences});

  Future<Response> getProviderReviewList(int offset) async {
    return await apiClient.getData(_providerReviewUri(offset));
  }

  Future<ApiResponseModel<Response>> getProviderReviewListCached({
    required int offset,
    required DataSourceEnum source,
  }) {
    return fetchData(_providerReviewUri(offset), source: source);
  }

  String _providerReviewUri(int offset) {
    return '${AppConstants.getProviderReviewList}?offset=$offset&limit=10&status=all';
  }

  Future<void> clearProviderReviewCache() async {
    final keys = sharedPreferences.getKeys().where(
      (key) => key.contains(AppConstants.getProviderReviewList),
    );
    for (final key in keys) {
      await sharedPreferences.remove(key);
    }
  }

  Future<Response> getServiceReviewList(String serviceID, int offset) async {
    return await apiClient.getData(_serviceReviewUri(serviceID, offset));
  }

  Future<ApiResponseModel<Response>> getServiceReviewListCached({
    required String serviceId,
    required int offset,
    required DataSourceEnum source,
  }) {
    return fetchData(_serviceReviewUri(serviceId, offset), source: source);
  }

  Future<Response> replyReview({required String reviewId, required String reviewContent}) async {
    return await apiClient.postData(AppConstants.reviewReply, {
      'reply_content': reviewContent,
      'review_id': reviewId,
    });
  }

  String _serviceReviewUri(String serviceId, int offset) {
    return '${AppConstants.getServiceReviewList}/$serviceId?offset=$offset&limit=100&status=all';
  }
}
