import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class OpenRequestRepo {
  final ApiClient apiClient;
  OpenRequestRepo({required this.apiClient});

  Future<Response> getList({
    required int offset,
    String dateRange = 'all',
    String? categoryId,
    String? subcategoryId,
    String? areaId,
    String sort = 'date',
  }) async {
    final params = <String, String>{
      'limit': ConfigHelper.paginationLimit.toString(),
      'offset': offset.toString(),
      'date_range': dateRange,
      'sort': sort,
    };
    if (categoryId != null && categoryId.isNotEmpty) {
      params['category_id'] = categoryId;
    }
    if (subcategoryId != null && subcategoryId.isNotEmpty) {
      params['subcategory_id'] = subcategoryId;
    }
    if (areaId != null && areaId.isNotEmpty) {
      params['area_id'] = areaId;
    }
    final query = params.entries.map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}').join('&');
    return await apiClient.getData('${AppConstants.openRequestListUrl}?$query');
  }

  Future<Response> getPendingCount() async {
    return await apiClient.getData(AppConstants.openRequestPendingCountUrl);
  }

  Future<Response> expressInterest({required int leadId, String? note}) async {
    return await apiClient.postData(AppConstants.openRequestInterestUrl, {
      'lead_id': leadId,
      if (note != null && note.isNotEmpty) 'note': note,
    });
  }

  Future<Response> rejectJob({required int leadId, required String reason}) async {
    return await apiClient.postData(AppConstants.openRequestRejectUrl, {
      'lead_id': leadId,
      'reason': reason,
    });
  }

  Future<Response> withdrawInterest({required int leadId}) async {
    return await apiClient.postData(AppConstants.openRequestWithdrawUrl, {
      'lead_id': leadId,
    });
  }
}
