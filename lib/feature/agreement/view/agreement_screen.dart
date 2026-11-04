import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:panun_kaergar_provider/util/core_export.dart';

class AgreementScreen extends StatefulWidget {
  const AgreementScreen({super.key});

  @override
  State<AgreementScreen> createState() => _AgreementScreenState();
}

class _AgreementScreenState extends State<AgreementScreen> {
  String? _pdfError;
  bool _loadingPdf = false;
  Uint8List? _remoteSignedPdfBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final c = Get.find<AgreementController>();
      await c.loadStatus(reload: true);
      if (c.hasSigned) {
        await _loadSignedPdf(c.signedPdfUrl);
      } else {
        await _loadTemplate();
      }
    });
  }

  Future<void> _loadTemplate() async {
    setState(() {
      _loadingPdf = true;
      _pdfError = null;
    });
    try {
      await Get.find<AgreementController>().ensureTemplateLoaded();
    } catch (_) {
      _pdfError = trLabel('agreement_pdf_load_failed');
    }
    if (mounted) {
      setState(() => _loadingPdf = false);
    }
  }

  Future<void> _loadSignedPdf(String? url) async {
    setState(() {
      _loadingPdf = true;
      _pdfError = null;
      _remoteSignedPdfBytes = null;
    });
    try {
      if (url == null || url.trim().isEmpty) {
        throw Exception('missing');
      }
      final response = await http.get(Uri.parse(url.trim())).timeout(const Duration(seconds: 45));
      if (response.statusCode < 200 || response.statusCode >= 300 || response.bodyBytes.isEmpty) {
        throw Exception('download failed');
      }
      _remoteSignedPdfBytes = response.bodyBytes;
    } catch (_) {
      _pdfError = trLabel('agreement_pdf_load_failed');
    }
    if (mounted) {
      setState(() => _loadingPdf = false);
    }
  }

  Future<void> _openSignModal() async {
    final c = Get.find<AgreementController>();
    if (c.hasSigned) {
      final pdf = _displayPdfBytes(c);
      if (pdf != null) openAgreementPdfInApp(context, pdfBytes: pdf);
      return;
    }
    if (c.templatePdfBytes == null) {
      await _loadTemplate();
      if (c.templatePdfBytes == null || !mounted) return;
    }
    final bytes = await showAgreementSignatureSheet(context);
    if (bytes == null || bytes.isEmpty || !mounted) return;
    await c.setSignatureBytes(bytes);
  }

  Uint8List? _displayPdfBytes(AgreementController c) {
    if (c.hasSigned) return _remoteSignedPdfBytes;
    return c.localSignedPdfBytes ?? c.templatePdfBytes;
  }

  void _openFullPdfView(AgreementController c) {
    final pdf = _displayPdfBytes(c);
    if (pdf == null) return;
    openAgreementPdfInApp(context, pdfBytes: pdf);
  }

  Widget _buildPdfViewer(BuildContext context, AgreementController c) {
    if (_loadingPdf) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pdfError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _pdfError!,
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              TextButton(
                onPressed: () {
                  if (c.hasSigned) {
                    _loadSignedPdf(c.signedPdfUrl);
                  } else {
                    _loadTemplate();
                  }
                },
                child: Text(trLabel('retry')),
              ),
            ],
          ),
        ),
      );
    }
    final pdf = _displayPdfBytes(c);
    if (pdf == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final isSigned = c.hasSigned || c.hasLocalSignature;
    return AgreementPdfPreview(
      key: ValueKey(Object.hash(pdf.length, isSigned, c.hasSigned)),
      pdfBytes: pdf,
      fileName: isSigned ? 'Provider_Agreement_signed.pdf' : 'Provider_Agreement.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: CustomAppBar(title: trLabel('service_provider_agreement')),
      body: SafeArea(
        child: GetBuilder<AgreementController>(builder: (controller) {
          if (controller.isLoading &&
              !controller.hasSigned &&
              controller.templatePdfBytes == null &&
              _remoteSignedPdfBytes == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final signed = controller.hasSigned || controller.hasLocalSignature;

          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Dimensions.paddingSizeDefault,
                    Dimensions.paddingSizeSmall,
                    Dimensions.paddingSizeDefault,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.hasSigned
                            ? trLabel('agreement_already_on_file')
                            : trLabel('sign_the_agreement'),
                        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.hasSigned
                            ? trLabel('agreement_already_on_file_hint')
                            : trLabel('agreement_step_hint'),
                        style: robotoRegular.copyWith(
                          color: context.adaptiveIconColor,
                          fontSize: Dimensions.fontSizeSmall,
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  border: Border.all(color: Theme.of(context).dividerColor),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: _buildPdfViewer(context, controller),
                              ),
                            ),
                            if (_displayPdfBytes(controller) != null)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Material(
                                  color: Theme.of(context).primaryColor,
                                  borderRadius: BorderRadius.circular(20),
                                  elevation: 2,
                                  child: InkWell(
                                    onTap: controller.isStamping ? null : () => _openFullPdfView(controller),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.fullscreen, size: 16, color: Colors.white),
                                          const SizedBox(width: 6),
                                          Text(
                                            trLabel('view_full_pdf'),
                                            style: robotoBold.copyWith(
                                              color: Colors.white,
                                              fontSize: Dimensions.fontSizeSmall,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (controller.isStamping)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const CircularProgressIndicator(color: Colors.white),
                                        const SizedBox(height: 12),
                                        Text(
                                          trLabel('applying_signature'),
                                          style: robotoMedium.copyWith(color: Colors.white),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      AgreementSignatureSummaryCard(
                        signed: signed,
                        preview: controller.localSignaturePreview,
                        draftUrl: controller.signatureUrl,
                        onSign: controller.isStamping ? () {} : _openSignModal,
                        onClear: (!controller.hasSigned &&
                                controller.hasLocalSignature &&
                                !controller.isStamping)
                            ? controller.clearLocalSignature
                            : null,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                    ],
                  ),
                ),
              ),
              if (!controller.hasSigned)
                RegistrationContinueButton(
                  isLoading: controller.isSubmitting || controller.isStamping,
                  labelKey: 'submit_signed_agreement',
                  onPressed: (!controller.hasLocalSignature ||
                          controller.isStamping ||
                          controller.isSubmitting)
                      ? null
                      : () async {
                          final ok = await controller.submitSignature();
                          if (ok && mounted) {
                            await _loadSignedPdf(controller.signedPdfUrl);
                          }
                        },
                ),
            ],
          );
        }),
      ),
    );
  }
}
