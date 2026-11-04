import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class AgreementRepo {
  final ApiClient apiClient;

  AgreementRepo({required this.apiClient});

  Future<Response> getAgreementStatus() {
    return apiClient.getData(AppConstants.providerAgreementUri);
  }

  Future<Response> signAgreement({required XFile signature}) {
    return apiClient.postMultipartData(
      AppConstants.providerAgreementSignUri,
      {},
      [MultipartBody('agreement_signature', signature)],
      null,
    );
  }
}
