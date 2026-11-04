import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Normalized signature box on each PDF page (fractions of width/height, top-left origin).
/// Measured from the grey "Signature Of Provider" boxes in PK_Revised_Agreement.pdf.
class _SignatureBoxNorm {
  final double left;
  final double top;
  final double right;
  final double bottom;
  const _SignatureBoxNorm(this.left, this.top, this.right, this.bottom);
}

/// Page 1 has a taller box; pages 2–3 and 4–7 differ slightly.
const List<_SignatureBoxNorm> _kSignatureBoxesByPage = [
  _SignatureBoxNorm(0.680, 0.867, 0.918, 0.934), // page 1
  _SignatureBoxNorm(0.683, 0.924, 0.921, 0.955), // page 2
  _SignatureBoxNorm(0.683, 0.924, 0.921, 0.955), // page 3
  _SignatureBoxNorm(0.684, 0.905, 0.922, 0.936), // page 4
  _SignatureBoxNorm(0.684, 0.905, 0.922, 0.936), // page 5
  _SignatureBoxNorm(0.684, 0.905, 0.922, 0.936), // page 6
  _SignatureBoxNorm(0.684, 0.905, 0.922, 0.936), // page 7
];

_SignatureBoxNorm _boxForPage(int pageIndex) {
  if (pageIndex < 0) return _kSignatureBoxesByPage.first;
  if (pageIndex >= _kSignatureBoxesByPage.length) {
    return _kSignatureBoxesByPage.last;
  }
  return _kSignatureBoxesByPage[pageIndex];
}

/// Stamps [signaturePng] into the existing "Signature Of Provider" box on every page.
Future<Uint8List> stampSignatureOnAgreementPdf({
  required Uint8List pdfBytes,
  required Uint8List signaturePng,
  double dpi = 150,
  /// Inset inside the grey box so strokes don't clip the border.
  double insetRatio = 0.08,
}) async {
  final signature = img.decodeImage(signaturePng);
  if (signature == null) {
    throw StateError('Could not decode signature image');
  }

  final stampedPngPages = <Uint8List>[];
  final pageSizes = <PdfPageFormat>[];
  var pageIndex = 0;

  await for (final raster in Printing.raster(pdfBytes, dpi: dpi)) {
    final pagePng = await raster.toPng();
    final page = img.decodeImage(pagePng);
    if (page == null) {
      pageIndex++;
      continue;
    }

    final box = _boxForPage(pageIndex);
    final boxLeft = (page.width * box.left).round();
    final boxTop = (page.height * box.top).round();
    final boxRight = (page.width * box.right).round();
    final boxBottom = (page.height * box.bottom).round();
    final boxW = (boxRight - boxLeft).clamp(1, page.width);
    final boxH = (boxBottom - boxTop).clamp(1, page.height);

    final insetX = (boxW * insetRatio).round().clamp(2, 12);
    final insetY = (boxH * insetRatio).round().clamp(1, 8);
    final fitW = (boxW - insetX * 2).clamp(1, boxW);
    final fitH = (boxH - insetY * 2).clamp(1, boxH);

    // Fit signature inside the box while keeping aspect ratio.
    final sigAspect = signature.width / signature.height;
    late final int targetW;
    late final int targetH;
    if (fitW / fitH > sigAspect) {
      targetH = fitH;
      targetW = (fitH * sigAspect).round().clamp(1, fitW);
    } else {
      targetW = fitW;
      targetH = (fitW / sigAspect).round().clamp(1, fitH);
    }

    final resized = img.copyResize(
      signature,
      width: targetW,
      height: targetH,
      interpolation: img.Interpolation.linear,
    );

    // Center inside the grey box.
    final dstX = boxLeft + insetX + ((fitW - targetW) / 2).round();
    final dstY = boxTop + insetY + ((fitH - targetH) / 2).round();

    img.compositeImage(
      page,
      resized,
      dstX: dstX.clamp(0, page.width - 1),
      dstY: dstY.clamp(0, page.height - 1),
    );

    stampedPngPages.add(Uint8List.fromList(img.encodePng(page)));
    final a4Width = PdfPageFormat.a4.width;
    final height = a4Width * page.height / page.width;
    pageSizes.add(PdfPageFormat(a4Width, height));
    pageIndex++;
  }

  if (stampedPngPages.isEmpty) {
    throw StateError('No PDF pages to stamp');
  }

  final doc = pw.Document();
  for (var i = 0; i < stampedPngPages.length; i++) {
    final image = pw.MemoryImage(stampedPngPages[i]);
    final format = pageSizes[i];
    doc.addPage(
      pw.Page(
        pageFormat: format,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.SizedBox(
          width: format.width,
          height: format.height,
          child: pw.Image(image, fit: pw.BoxFit.fill),
        ),
      ),
    );
  }

  return doc.save();
}
