import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:html/dom.dart' as dom;

const double _kCardRadius = 24;

Map<String, String>? buildServiceDescriptionHtmlStyles(
  dom.Element element, {
  required Color primary,
  required Color bodyColor,
  required Color mutedColor,
  required Color sectionBg,
  required Color borderColor,
  required bool isDark,
  required Color glassBg,
  required Color onBrand,
}) {
  final classes = element.classes;
  final glassBorder = borderColor.withValues(alpha: isDark ? 0.35 : 0.55);

  if (classes.contains('pk-desc')) {
    return {'margin': '0', 'padding': '0'};
  }

  if (classes.contains('pk-hero-wrap')) {
    return {
      'margin': '0 0 ${Dimensions.paddingSizeDefault}px 0',
      'border-radius': '${_kCardRadius}px',
      'overflow': 'hidden',
    };
  }

  if (classes.contains('pk-hero')) {
    return {
      'width': '100%',
      'max-width': '100%',
      'display': 'block',
      'border-radius': '${_kCardRadius}px',
    };
  }

  if (classes.contains('glass') || classes.contains('pk-card')) {
    return {
      'background-color': _colorCss(glassBg),
      'border': '1px solid ${_colorCss(glassBorder)}',
      'border-radius': '${_kCardRadius}px',
      'padding': '${Dimensions.paddingSizeDefault}px',
      'margin': '0 0 ${Dimensions.paddingSizeDefault}px 0',
    };
  }

  if (classes.contains('pk-lead')) {
    return {
      'background-color': _colorCss(primary),
      'color': _colorCss(onBrand),
      'border-radius': '${_kCardRadius}px',
      'padding': '${Dimensions.paddingSizeDefault}px',
      'margin': '0 0 ${Dimensions.paddingSizeDefault}px 0',
    };
  }

  if (classes.contains('pk-lead-kicker')) {
    return {
      'display': 'block',
      'font-size': '${Dimensions.fontSizeSmall}px',
      'font-weight': '500',
      'opacity': '0.9',
      'margin': '0 0 4px 0',
      'color': _colorCss(onBrand),
    };
  }

  if (classes.contains('pk-lead-title')) {
    return {
      'margin': '0',
      'font-size': '${Dimensions.fontSizeExtraLarge}px',
      'font-weight': '600',
      'line-height': '1.35',
      'color': _colorCss(onBrand),
    };
  }

  if (classes.contains('pk-h')) {
    return {
      'margin': '0 0 12px 0',
      'font-size': '${Dimensions.fontSizeLarge}px',
      'font-weight': '600',
      'color': _colorCss(primary),
      'line-height': '1.3',
    };
  }

  if (classes.contains('pk-sub')) {
    return {
      'margin': '0 0 12px 0',
      'font-size': '${Dimensions.fontSizeSmall}px',
      'line-height': '1.45',
      'color': _colorCss(mutedColor),
    };
  }

  if (classes.contains('pk-features-row')) {
    return {'margin': '0 0 ${Dimensions.paddingSizeDefault}px 0'};
  }

  if (classes.contains('pk-feature-card')) {
    return {
      'background-color': _colorCss(glassBg),
      'border': '1px solid ${_colorCss(glassBorder)}',
      'border-radius': '${_kCardRadius}px',
      'padding': '14px ${Dimensions.paddingSizeDefault}px',
      'margin': '0 0 10px 0',
    };
  }

  if (classes.contains('pk-feature-card-title')) {
    return {
      'display': 'block',
      'font-size': '${Dimensions.fontSizeDefault}px',
      'font-weight': '600',
      'color': _colorCss(bodyColor),
      'margin': '0 0 4px 0',
    };
  }

  if (classes.contains('pk-feature-card-desc')) {
    return {
      'display': 'block',
      'font-size': '${Dimensions.fontSizeSmall}px',
      'line-height': '1.45',
      'color': _colorCss(mutedColor),
      'margin': '0',
    };
  }

  if (classes.contains('pk-callout')) {
    final warn = classes.contains('pk-callout--warn');
    return {
      'background-color': _colorCss(
        warn
            ? (isDark ? const Color(0xFF2A1F08) : const Color(0xFFFFFBF0))
            : (isDark ? primary.withValues(alpha: 0.14) : primary.withValues(alpha: 0.06)),
      ),
      'border': warn
          ? '1px dashed ${_colorCss(isDark ? const Color(0xFF6B5420) : const Color(0xFFE8D9A8))}'
          : '1px solid ${_colorCss(glassBorder)}',
      'border-radius': '${_kCardRadius}px',
      'padding': '${Dimensions.paddingSizeDefault}px',
      'margin': '0 0 ${Dimensions.paddingSizeDefault}px 0',
    };
  }

  if (classes.contains('pk-why-item')) {
    return {
      'padding': '12px 0',
      'border-bottom': '1px solid ${_colorCss(borderColor.withValues(alpha: 0.5))}',
    };
  }

  if (classes.contains('pk-why-title')) {
    return {
      'display': 'block',
      'font-size': '${Dimensions.fontSizeDefault}px',
      'font-weight': '600',
      'color': _colorCss(bodyColor),
      'margin': '0 0 4px 0',
    };
  }

  if (classes.contains('pk-why-desc')) {
    return {
      'display': 'block',
      'font-size': '${Dimensions.fontSizeSmall}px',
      'color': _colorCss(mutedColor),
      'line-height': '1.45',
      'margin': '0',
    };
  }

  if (classes.contains('pk-list')) {
    return {'margin': '0', 'padding': '0', 'list-style': 'none'};
  }

  if (classes.contains('pk-marker')) {
    final isCross = classes.contains('pk-marker--cross');
    final markerColor = isCross ? const Color(0xFFFF4040) : const Color(0xFF04BB7B);
    return {
      'display': 'inline-block',
      'width': '18px',
      'margin-right': '8px',
      'font-weight': '700',
      'color': _colorCss(markerColor),
    };
  }

  if (classes.contains('pk-item')) {
    return {
      'margin': '0 0 10px 0',
      'font-size': '${Dimensions.fontSizeDefault}px',
      'line-height': '1.5',
      'color': _colorCss(bodyColor),
      'list-style': 'none',
    };
  }

  if (classes.contains('pk-cta-card')) {
    return {
      'background-color': _colorCss(primary),
      'border-radius': '${_kCardRadius}px',
      'padding': '${Dimensions.paddingSizeLarge}px ${Dimensions.paddingSizeDefault}px',
      'margin': '0 0 ${Dimensions.paddingSizeLarge}px 0',
      'text-align': 'center',
    };
  }

  if (classes.contains('pk-cta-title')) {
    return {
      'margin': '0 0 6px 0',
      'font-size': '${Dimensions.fontSizeLarge}px',
      'font-weight': '600',
      'color': _colorCss(onBrand),
    };
  }

  if (classes.contains('pk-cta-sub')) {
    return {
      'margin': '0',
      'font-size': '${Dimensions.fontSizeSmall}px',
      'color': _colorCss(onBrand.withValues(alpha: 0.88)),
      'line-height': '1.45',
    };
  }

  if (classes.contains('pk-footer')) {
    return {
      'text-align': 'center',
      'font-size': '${Dimensions.fontSizeSmall}px',
      'color': _colorCss(mutedColor),
      'margin': '8px 0 0 0',
    };
  }

  if (element.localName == 'p' && element.classes.isEmpty) {
    final parent = element.parent;
    if (parent is dom.Element &&
        (parent.classes.contains('pk-card') ||
            parent.classes.contains('pk-desc') ||
            parent.classes.contains('pk-callout') ||
            parent.classes.contains('glass'))) {
      return {
        'margin': '0 0 10px 0',
        'font-size': '${Dimensions.fontSizeDefault}px',
        'line-height': '1.55',
        'color': _colorCss(bodyColor),
      };
    }
  }

  if (element.localName == 'strong') {
    return {'font-weight': '600', 'color': _colorCss(bodyColor)};
  }

  return null;
}

String _colorCss(Color color) {
  final a = (color.a * 255).round();
  if (a < 255) {
    return 'rgba(${color.r}, ${color.g}, ${color.b}, ${color.a.toStringAsFixed(2)})';
  }
  return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
}
