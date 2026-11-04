import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:panun_kaergar_provider/feature/auth/helper/agreement_pdf_stamp_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class AgreementController extends GetxController implements GetxService {
  final AgreementRepo agreementRepo;

  AgreementController({required this.agreementRepo});

  bool _loading = false;
  bool get isLoading => _loading;

  bool _submitting = false;
  bool get isSubmitting => _submitting;

  bool _stamping = false;
  bool get isStamping => _stamping;

  bool _hasSigned = false;
  bool get hasSigned => _hasSigned;

  String? signedPdfUrl;
  String? signatureUrl;
  String? templatePdfUrl;

  Uint8List? templatePdfBytes;
  Uint8List? localSignaturePreview;
  Uint8List? localSignedPdfBytes;
  XFile? _signatureFile;

  bool get hasLocalSignature =>
      _signatureFile != null &&
      localSignedPdfBytes != null &&
      localSignedPdfBytes!.isNotEmpty;

  bool get showDashboardPrompt => !_hasSigned;

  void applyOverviewStatus({
    required bool hasSigned,
    String? signedPdfUrl,
    String? signatureUrl,
    String? templatePdfUrl,
  }) {
    _hasSigned = hasSigned;
    this.signedPdfUrl = signedPdfUrl;
    this.signatureUrl = signatureUrl;
    this.templatePdfUrl = templatePdfUrl;
    update();
  }

  Future<void> loadStatus({bool reload = false}) async {
    if (_loading && !reload) return;
    _loading = true;
    update();

    try {
      final response = await agreementRepo.getAgreementStatus();
      if (response.statusCode == 200 && response.body is Map) {
        final content = response.body['content'];
        if (content is Map) {
          _applyContent(Map<String, dynamic>.from(content));
        }
      }
    } catch (_) {}

    _loading = false;
    update();
  }

  void _applyContent(Map<String, dynamic> content) {
    _hasSigned = content['has_signed'] == true || content['has_signed'] == 1;
    final signed = content['signed_pdf_url']?.toString().trim() ?? '';
    final signature = content['signature_url']?.toString().trim() ?? '';
    final template = content['template_pdf_url']?.toString().trim() ?? '';
    signedPdfUrl = signed.isNotEmpty ? signed : null;
    signatureUrl = signature.isNotEmpty ? signature : null;
    templatePdfUrl = template.isNotEmpty ? template : null;
  }

  Future<void> ensureTemplateLoaded() async {
    if (templatePdfBytes != null && templatePdfBytes!.isNotEmpty) return;

    String? url = templatePdfUrl;
    if (url == null || url.isEmpty) {
      if (Get.isRegistered<SplashController>()) {
        await Get.find<SplashController>().getConfigData();
        url = Get.find<SplashController>()
            .configModel
            .content
            ?.providerAgreementPdfFullPath;
      }
    }
    if (url == null || url.trim().isEmpty) {
      throw Exception('agreement_pdf_missing');
    }

    final response = await http.get(Uri.parse(url.trim())).timeout(const Duration(seconds: 45));
    if (response.statusCode < 200 || response.statusCode >= 300 || response.bodyBytes.isEmpty) {
      throw Exception('agreement_pdf_download_failed');
    }
    templatePdfBytes = response.bodyBytes;
    templatePdfUrl = url.trim();
    update();
  }

  Future<void> setSignatureBytes(Uint8List signatureBytes) async {
    if (templatePdfBytes == null || templatePdfBytes!.isEmpty) {
      await ensureTemplateLoaded();
    }
    if (templatePdfBytes == null || templatePdfBytes!.isEmpty) {
      showCustomSnackBar(trLabel('agreement_pdf_load_failed'));
      return;
    }

    _stamping = true;
    localSignaturePreview = signatureBytes;
    localSignedPdfBytes = null;
    _signatureFile = null;
    update();

    try {
      final dir = await getTemporaryDirectory();
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final signaturePath = '${dir.path}/provider_agreement_signature_$stamp.png';
      final file = File(signaturePath);
      await file.writeAsBytes(signatureBytes, flush: true);
      _signatureFile = XFile(signaturePath, mimeType: 'image/png', name: 'agreement_signature.png');

      localSignedPdfBytes = await stampSignatureOnAgreementPdf(
        pdfBytes: templatePdfBytes!,
        signaturePng: signatureBytes,
      );
    } catch (_) {
      localSignedPdfBytes = null;
      _signatureFile = null;
      showCustomSnackBar(trLabel('agreement_stamp_failed'));
    }

    _stamping = false;
    update();
  }

  void clearLocalSignature() {
    localSignaturePreview = null;
    localSignedPdfBytes = null;
    _signatureFile = null;
    update();
  }

  Future<bool> submitSignature() async {
    if (_hasSigned) return true;
    if (_signatureFile == null) {
      showCustomSnackBar(trLabel('draw_signature_to_continue'));
      return false;
    }

    _submitting = true;
    update();

    try {
      final response = await agreementRepo.signAgreement(signature: _signatureFile!);
      if (response.statusCode == 200 && response.body is Map) {
        final content = response.body['content'];
        if (content is Map) {
          _applyContent(Map<String, dynamic>.from(content));
        } else {
          _hasSigned = true;
        }
        clearLocalSignature();
        if (Get.isRegistered<UserProfileController>()) {
          Get.find<UserProfileController>().getProviderInfo(reload: true);
        }
        showCustomSnackBar(trLabel('agreement_submit_success'), type: ToasterMessageType.success);
        _submitting = false;
        update();
        return true;
      }
      final message = response.body is Map
          ? (response.body['message']?.toString() ?? trLabel('agreement_submit_failed'))
          : trLabel('agreement_submit_failed');
      showCustomSnackBar(message);
    } catch (_) {
      showCustomSnackBar(trLabel('agreement_submit_failed'));
    }

    _submitting = false;
    update();
    return false;
  }
}
