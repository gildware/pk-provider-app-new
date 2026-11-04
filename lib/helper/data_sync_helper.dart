import 'dart:async';

import 'package:panun_kaergar_provider/common/model/api_response_model.dart';
import 'package:panun_kaergar_provider/helper/error_logger.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class DataSyncHelper {
  static Future<void> fetchAndSyncData({
    required Future<ApiResponseModel<Response>> Function() fetchFromLocal,
    required Future<ApiResponseModel<Response>> Function() fetchFromClient,
    required Function(dynamic body, DataSourceEnum source) onResponse,
    bool suppressErrorWhenLocalSucceeded = false,
    bool backgroundClientRefresh = false,
  }) async {
    final localResponse = await fetchFromLocal();
    final loadedFromLocal = localResponse.isSuccess;

    if (loadedFromLocal) {
      try {
        onResponse(localResponse.response?.body, DataSourceEnum.local);
      } catch (e, stack) {
        if (GetPlatform.isMobile) {
          ErrorLogger.record(e, stack, reason: 'DataSyncHelper local onResponse');
        }
      }
    }

    if (backgroundClientRefresh && loadedFromLocal) {
      unawaited(_fetchAndApplyClient(
        fetchFromClient: fetchFromClient,
        onResponse: onResponse,
        suppressErrorWhenLocalSucceeded: suppressErrorWhenLocalSucceeded,
        loadedFromLocal: loadedFromLocal,
      ));
      return;
    }

    await _fetchAndApplyClient(
      fetchFromClient: fetchFromClient,
      onResponse: onResponse,
      suppressErrorWhenLocalSucceeded: suppressErrorWhenLocalSucceeded,
      loadedFromLocal: loadedFromLocal,
    );
  }

  static Future<void> _fetchAndApplyClient({
    required Future<ApiResponseModel<Response>> Function() fetchFromClient,
    required Function(dynamic body, DataSourceEnum source) onResponse,
    required bool suppressErrorWhenLocalSucceeded,
    required bool loadedFromLocal,
  }) async {
    final clientResponse = await fetchFromClient();
    if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
      try {
        onResponse(clientResponse.response?.body, DataSourceEnum.client);
      } catch (e, stack) {
        if (GetPlatform.isMobile) {
          ErrorLogger.record(e, stack, reason: 'DataSyncHelper client onResponse');
        }
      }
    } else if (!suppressErrorWhenLocalSucceeded || !loadedFromLocal) {
      ApiChecker.checkApi(clientResponse.response ?? Response(statusCode: 1));
    }
  }
}
