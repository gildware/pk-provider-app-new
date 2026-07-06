import 'package:demandium_provider/common/enums/enums.dart';
import 'package:demandium_provider/common/model/api_response_model.dart';
import 'package:demandium_provider/common/repo/provider_cache_repo.dart';
import 'package:demandium_provider/util/app_constants.dart';
import 'package:demandium_provider/util/core_export.dart';
import 'package:get/get_connect/http/src/response/response.dart';

class ReviewRepo extends ProviderCacheRepo {
  ReviewRepo({required super.apiClient, required super.sharedPreferences});

  Future<Response> getProviderReviewList(int offset) async {
    return await apiClient.getData('${AppConstants.getProviderReviewList}?offset=$offset&limit=10');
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
