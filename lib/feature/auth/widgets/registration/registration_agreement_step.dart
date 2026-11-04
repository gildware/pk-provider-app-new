import 'dart:ui' as ui;

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:printing/printing.dart';

class RegistrationAgreementStep extends StatefulWidget {
  final SignUpController controller;

  const RegistrationAgreementStep({super.key, required this.controller});

  @override
  State<RegistrationAgreementStep> createState() => _RegistrationAgreementStepState();
}

class _RegistrationAgreementStepState extends State<RegistrationAgreementStep> {
  Uint8List? _pdfBytes;
  String? _pdfError;
  bool _loadingPdf = true;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    setState(() {
      _loadingPdf = true;
      _pdfError = null;
    });

    try {
      if (Get.isRegistered<SplashController>()) {
        await Get.find<SplashController>().getConfigData();
      }
      final url = Get.isRegistered<SplashController>()
          ? Get.find<SplashController>().configModel.content?.providerAgreementPdfFullPath
          : null;
      if (url == null || url.trim().isEmpty) {
        if (!mounted) return;
        setState(() {
          _pdfBytes = null;
          _pdfError = trLabel('agreement_pdf_load_failed');
          _loadingPdf = false;
        });
        return;
      }

      final response = await http.get(Uri.parse(url.trim())).timeout(const Duration(seconds: 45));
      if (response.statusCode < 200 || response.statusCode >= 300 || response.bodyBytes.isEmpty) {
        throw Exception('Failed to download agreement PDF');
      }
      if (!mounted) return;
      setState(() {
        _pdfBytes = response.bodyBytes;
        _pdfError = null;
        _loadingPdf = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pdfBytes = null;
        _pdfError = trLabel('agreement_pdf_load_failed');
        _loadingPdf = false;
      });
    }
  }

  Uint8List? get _displayPdfBytes =>
      widget.controller.agreementSignedPdfBytes ?? _pdfBytes;

  Future<void> _openSignModal() async {
    if (_pdfBytes == null) return;
    final bytes = await showAgreementSignatureSheet(context);
    if (bytes == null || bytes.isEmpty || !mounted) return;
    await widget.controller.setAgreementSignatureBytes(
      signatureBytes: bytes,
      originalPdfBytes: _pdfBytes!,
    );
  }

  void _openFullPdfView() {
    final pdf = _displayPdfBytes;
    if (pdf == null) return;
    openAgreementPdfInApp(context, pdfBytes: pdf);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final signed = controller.hasAgreementAppliedToPdf;

    return Padding(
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
            trLabel('sign_the_agreement'),
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),
          const SizedBox(height: 4),
          Text(
            trLabel('agreement_step_hint'),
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
                    child: _buildPdfViewer(context),
                  ),
                ),
                if (_displayPdfBytes != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(20),
                      elevation: 2,
                      child: InkWell(
                        onTap: controller.isStampingAgreementPdf ? null : _openFullPdfView,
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
                if (controller.isStampingAgreementPdf)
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
            preview: controller.agreementSignaturePreview,
            draftUrl: controller.draftAgreementSignatureUrl,
            onSign: controller.isStampingAgreementPdf ? () {} : _openSignModal,
            onClear: signed && !controller.isStampingAgreementPdf
                ? controller.clearAgreementSignature
                : null,
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ],
      ),
    );
  }

  Widget _buildPdfViewer(BuildContext context) {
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
                onPressed: _loadPdf,
                child: Text(trLabel('retry')),
              ),
            ],
          ),
        ),
      );
    }
    final pdf = _displayPdfBytes;
    if (pdf == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final isSigned = widget.controller.agreementSignedPdfBytes != null;
    return AgreementPdfPreview(
      key: ValueKey(Object.hash(pdf.length, isSigned)),
      pdfBytes: pdf,
      fileName: isSigned ? 'Provider_Agreement_signed.pdf' : 'Provider_Agreement.pdf',
    );
  }
}

class AgreementPdfPreview extends StatelessWidget {
  final Uint8List pdfBytes;
  final String fileName;
  const AgreementPdfPreview({
    super.key,
    required this.pdfBytes,
    this.fileName = 'PK_Revised_Agreement.pdf',
  });

  @override
  Widget build(BuildContext context) {
    return PdfPreview(
      build: (_) async => pdfBytes,
      pdfFileName: fileName,
      allowPrinting: false,
      allowSharing: false,
      canChangeOrientation: false,
      canChangePageFormat: false,
      canDebug: false,
      useActions: false,
      padding: EdgeInsets.zero,
      actions: const [],
      loadingWidget: const Center(child: CircularProgressIndicator()),
    );
  }
}

class AgreementPdfFullView extends StatefulWidget {
  final Uint8List pdfBytes;
  const AgreementPdfFullView({super.key, required this.pdfBytes});

  @override
  State<AgreementPdfFullView> createState() => _AgreementPdfFullViewState();
}

class _AgreementPdfFullViewState extends State<AgreementPdfFullView> {
  final List<Uint8List> _pages = [];
  bool _loading = true;
  String? _error;
  int _pageIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _rasterize();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _rasterize() async {
    try {
      final pages = <Uint8List>[];
      await for (final page in Printing.raster(widget.pdfBytes, dpi: 160)) {
        pages.add(await page.toPng());
      }
      if (!mounted) return;
      setState(() {
        _pages
          ..clear()
          ..addAll(pages);
        _loading = false;
        _error = pages.isEmpty ? trLabel('agreement_pdf_load_failed') : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = trLabel('agreement_pdf_load_failed');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1C28),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).cardColor,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
        title: Text(
          trLabel('service_provider_agreement'),
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: trLabel('close'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (_pages.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  '${_pageIndex + 1} / ${_pages.length}',
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(color: Colors.white70),
          ),
        ),
      );
    }

    return Stack(
      children: [
        PhotoViewGallery.builder(
          pageController: _pageController,
          itemCount: _pages.length,
          onPageChanged: (index) => setState(() => _pageIndex = index),
          backgroundDecoration: const BoxDecoration(color: Color(0xFF1A1C28)),
          scrollPhysics: const BouncingScrollPhysics(),
          builder: (context, index) {
            return PhotoViewGalleryPageOptions(
              imageProvider: MemoryImage(_pages[index]),
              initialScale: PhotoViewComputedScale.contained,
              minScale: PhotoViewComputedScale.contained * 0.9,
              maxScale: PhotoViewComputedScale.covered * 3.5,
              heroAttributes: PhotoViewHeroAttributes(tag: 'agreement-page-$index'),
            );
          },
          loadingBuilder: (context, event) => const Center(
            child: CircularProgressIndicator(color: Colors.white70),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pages.length, (index) {
              final active = index == _pageIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 16 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active ? Colors.white : Colors.white38,
                  borderRadius: BorderRadius.circular(99),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class AgreementSignatureSummaryCard extends StatelessWidget {
  final bool signed;
  final Uint8List? preview;
  final String? draftUrl;
  final VoidCallback onSign;
  final VoidCallback? onClear;

  const AgreementSignatureSummaryCard({
    super.key,
    required this.signed,
    required this.preview,
    required this.draftUrl,
    required this.onSign,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Material(
      color: signed ? const Color(0xFFF7FFFA) : Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: InkWell(
        onTap: onSign,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(
              color: signed ? const Color(0xFF9ADBB6) : Theme.of(context).dividerColor,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: signed
                      ? Colors.green.withValues(alpha: 0.12)
                      : primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  signed ? Icons.check_circle_outline : Icons.draw_outlined,
                  size: 20,
                  color: signed ? Colors.green.shade700 : primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      signed ? trLabel('signed') : trLabel('your_signature'),
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      signed ? trLabel('agreement_signed_ready') : trLabel('tap_to_sign'),
                      style: robotoRegular.copyWith(
                        color: signed ? Colors.green.shade700 : context.adaptiveIconColor,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                  ],
                ),
              ),
              if (signed && preview != null)
                Container(
                  width: 72,
                  height: 36,
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF9ADBB6)),
                  ),
                  child: Image.memory(preview!, fit: BoxFit.contain),
                )
              else if (signed && draftUrl != null && draftUrl!.startsWith('http'))
                Container(
                  width: 72,
                  height: 36,
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF9ADBB6)),
                  ),
                  child: Image.network(draftUrl!, fit: BoxFit.contain),
                ),
              if (signed && onClear != null)
                IconButton(
                  onPressed: onClear,
                  tooltip: trLabel('clear'),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.refresh, size: 20, color: primary),
                )
              else
                Icon(Icons.chevron_right, color: context.adaptiveIconColor),
            ],
          ),
        ),
      ),
    );
  }
}

Future<Uint8List?> showAgreementSignatureSheet(BuildContext context) {
  return showModalBottomSheet<Uint8List>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
    ),
    builder: (ctx) => const _AgreementSignModal(),
  );
}

Future<void> openAgreementPdfInApp(
  BuildContext context, {
  required Uint8List pdfBytes,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => AgreementPdfFullView(pdfBytes: pdfBytes),
    ),
  );
}

class _AgreementSignModal extends StatefulWidget {
  const _AgreementSignModal();

  @override
  State<_AgreementSignModal> createState() => _AgreementSignModalState();
}

class _AgreementSignModalState extends State<_AgreementSignModal> {
  final GlobalKey<_AgreementSignaturePadState> _padKey = GlobalKey<_AgreementSignaturePadState>();
  bool _saving = false;

  Future<void> _submit() async {
    final pad = _padKey.currentState;
    if (pad == null || !pad.hasInk) {
      showCustomSnackBar(trLabel('draw_signature_to_continue'));
      return;
    }
    setState(() => _saving = true);
    final bytes = await pad.exportPng();
    if (!mounted) return;
    setState(() => _saving = false);
    if (bytes == null || bytes.isEmpty) {
      showCustomSnackBar(trLabel('draw_signature_to_continue'));
      return;
    }
    Navigator.of(context).pop(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  trLabel('sign_agreement'),
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          Text(
            trLabel('agreement_sign_once_hint'),
            style: robotoRegular.copyWith(
              color: context.adaptiveIconColor,
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
          const SizedBox(height: 12),
          AgreementSignaturePad(key: _padKey, height: 160),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : () => _padKey.currentState?.clear(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    foregroundColor: Theme.of(context).primaryColor,
                    side: BorderSide(color: Theme.of(context).dividerColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    ),
                  ),
                  child: Text(trLabel('clear'), style: robotoBold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(trLabel('use_signature'), style: robotoBold.copyWith(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AgreementSignaturePad extends StatefulWidget {
  final double height;
  const AgreementSignaturePad({super.key, this.height = 120});

  @override
  State<AgreementSignaturePad> createState() => _AgreementSignaturePadState();
}

class _AgreementSignaturePadState extends State<AgreementSignaturePad> {
  final List<Offset?> _points = [];
  bool hasInk = false;

  void clear() {
    setState(() {
      _points.clear();
      hasInk = false;
    });
  }

  Future<Uint8List?> exportPng() async {
    if (!hasInk) return null;
    const width = 700.0;
    const height = 240.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(const Rect.fromLTWH(0, 0, width, height), Paint()..color = Colors.white);

    final paint = Paint()
      ..color = const Color(0xFF1F2430)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final renderBox = context.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size(350, widget.height);
    final scaleX = width / size.width;
    final scaleY = height / size.height;

    Path? path;
    for (final point in _points) {
      if (point == null) {
        if (path != null) {
          canvas.drawPath(path, paint);
          path = null;
        }
        continue;
      }
      final scaled = Offset(point.dx * scaleX, point.dy * scaleY);
      if (path == null) {
        path = Path()..moveTo(scaled.dx, scaled.dy);
      } else {
        path.lineTo(scaled.dx, scaled.dy);
      }
    }
    if (path != null) {
      canvas.drawPath(path, paint);
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Offset _clampToPad(Offset point, Size size) {
    return Offset(
      point.dx.clamp(0.0, size.width),
      point.dy.clamp(0.0, size.height),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Dimensions.radiusDefault);
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFBFCFE),
        borderRadius: radius,
        border: Border.all(color: const Color(0xFFB8BFD0), width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: radius,
        clipBehavior: Clip.hardEdge,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            return Stack(
              fit: StackFit.expand,
              children: [
                if (!hasInk)
                  Center(
                    child: Text(
                      trLabel('draw_signature_here'),
                      style: robotoMedium.copyWith(color: const Color(0xFFA0A7B8)),
                    ),
                  ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (details) {
                    setState(() {
                      _points.add(_clampToPad(details.localPosition, size));
                      hasInk = true;
                    });
                  },
                  onPanUpdate: (details) {
                    setState(() => _points.add(_clampToPad(details.localPosition, size)));
                  },
                  onPanEnd: (_) => setState(() => _points.add(null)),
                  child: CustomPaint(
                    painter: _SignaturePainter(_points),
                    size: size,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;
  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final paint = Paint()
      ..color = const Color(0xFF1F2430)
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    Path? path;
    for (final point in points) {
      if (point == null) {
        if (path != null) {
          canvas.drawPath(path, paint);
          path = null;
        }
        continue;
      }
      if (path == null) {
        path = Path()..moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    if (path != null) {
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
