import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/feature/splash/controller/splash_controller.dart';
import 'package:panun_kaergar_provider/feature/splash/controller/theme_controller.dart';
import 'package:panun_kaergar_provider/util/app_constants.dart';
import 'package:panun_kaergar_provider/util/images.dart';

/// Resolves menu / branding icons from admin `mobile_app_icons` API or bundled assets.
class MobileAppIconHelper {
  static const String loginLogoKey = 'provider_app_login_logo';
  static const String homeLogoKey = 'provider_app_home_logo';
  static const String legacyLogoKey = 'provider_app_logo';
  static const String customerAppLogoKey = 'customer_app_logo';

  static const String heroTag = 'app_logo';

  static String get _apiBase {
    var base = AppConstants.baseUrl.trim();
    if (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    return base;
  }

  static Map<String, Map<String, String?>>? get _icons {
    try {
      final raw = Get.find<SplashController>().configModel.content?.mobileAppIcons;
      if (raw == null || raw.isEmpty) {
        return null;
      }
      return raw;
    } catch (_) {
      return null;
    }
  }

  static bool get _isDark => Get.isDarkMode;

  /// Menu icons shipped as `{iconKey}_icon_light.png` / `{iconKey}_icon_dark.png`.
  static const Set<String> themedMenuIconKeys = {
    'profile',
    'subscription',
    'services',
    'chat',
    'settings',
    'payment_info',
    'notification_channel',
    'withdraw_list',
    'reports',
    'advertisements',
    'business_plan',
    'help_support',
    'about_us',
    'terms',
    'privacy_policy',
    'cancellation_policy',
    'refund_policy',
    'other_pages',
    'logout',
  };

  /// Alias for parity with the customer app media URL resolver.
  static String? normalizeMediaUrl(String? value) => resolveMediaUrl(value);

  static bool _isLocalDevHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'localhost' ||
        normalized == '127.0.0.1' ||
        normalized.endsWith('.local');
  }

  /// Turns API paths (/storage/...) or remote URLs into a URL the app can load.
  static String? resolveMediaUrl(String? value) {
    if (value == null) {
      return null;
    }
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == 'null') {
      return null;
    }

    if (trimmed.startsWith('/storage/')) {
      return '$_apiBase$trimmed';
    }

    if (trimmed.startsWith('/assets/')) {
      return '$_apiBase$trimmed';
    }

    if (trimmed.startsWith('storage/')) {
      return '$_apiBase/$trimmed';
    }

    try {
      final parsed = Uri.parse(trimmed);
      if (!parsed.hasScheme || !parsed.hasAuthority) {
        return trimmed;
      }

      var path = parsed.path;
      if (path.startsWith('/public/storage/')) {
        path = path.replaceFirst('/public/storage/', '/storage/');
      }
      if (path.startsWith('/storage/') || path.startsWith('/assets/')) {
        return '$_apiBase$path';
      }

      final base = Uri.parse(AppConstants.baseUrl);
      final host = parsed.host.toLowerCase();

      if (_isLocalDevHost(host)) {
        return Uri(
          scheme: base.scheme,
          host: base.host,
          port: base.hasPort ? base.port : null,
          path: path.isNotEmpty ? path : parsed.path,
        ).toString();
      }

      if (host == base.host.toLowerCase()) {
        if (parsed.port != base.port) {
          return Uri(
            scheme: base.scheme,
            host: base.host,
            port: base.hasPort ? base.port : null,
            path: parsed.path,
            query: parsed.query.isEmpty ? null : parsed.query,
          ).toString();
        }
        return trimmed;
      }

      return trimmed;
    } catch (_) {
      //
    }

    return trimmed;
  }

  static String? remoteUrl(String key) => remoteUrlForContext(null, key);

  static String? remoteUrlForContext(BuildContext? context, String iconKey) {
    final entry = _icons?[iconKey];
    if (entry == null) {
      return null;
    }
    final isDark = context != null
        ? Theme.of(context).brightness == Brightness.dark
        : _isDark;
    final raw = isDark ? (entry['dark'] ?? entry['light']) : (entry['light'] ?? entry['dark']);
    final resolved = resolveMediaUrl(raw);
    if (_isBundledDefaultIconPath(resolved)) {
      return null;
    }
    return resolved;
  }

  /// Bundled menu icon for the active theme (`{iconKey}_icon_light` / `_dark`).
  static String bundledMenuIconAsset(
    BuildContext context,
    String iconKey,
    String fallbackAsset,
  ) {
    if (iconKey.isEmpty || !themedMenuIconKeys.contains(iconKey)) {
      return fallbackAsset;
    }
    final variant = Theme.of(context).brightness == Brightness.dark ? 'dark' : 'light';
    return 'assets/images/${iconKey}_icon_$variant.png';
  }

  /// API default icons live under `mobile-app-defaults` and are already bundled in the app.
  static bool _isBundledDefaultIconPath(String? url) {
    if (url == null || url.isEmpty) {
      return false;
    }
    return url.contains('mobile-app-defaults/');
  }

  static String? _themedIconUrl(String iconKey, BuildContext context) {
    final entry = _icons?[iconKey];
    if (entry == null) {
      return null;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final raw = isDark ? entry['dark'] : entry['light'];
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final resolved = resolveMediaUrl(raw);
    if (_isBundledDefaultIconPath(resolved)) {
      return null;
    }
    return resolved;
  }

  static String? logoUrlForKey(String primaryKey, BuildContext context) {
    final themed = _themedIconUrl(primaryKey, context) ??
        _themedIconUrl(legacyLogoKey, context);
    if (themed != null && themed.isNotEmpty) {
      return themed;
    }
    if (Theme.of(context).brightness != Brightness.dark) {
      return resolveMediaUrl(
        Get.find<SplashController>().configModel.content?.logoFullPath,
      );
    }
    return null;
  }

  /// Customer app logo used for admin support chat branding in the provider app.
  static String? customerAppLogoUrl() {
    final custom = remoteUrl(customerAppLogoKey);
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    return null;
  }

  static bool isBundledAppLogo(String asset) {
    return asset.endsWith('/logo.png') ||
        asset.endsWith('/logo_light.png') ||
        asset.endsWith('/logo_dark.png') ||
        asset.endsWith('/logo_small_light.png') ||
        asset.endsWith('/logo_small_dark.png') ||
        asset.endsWith('/appbar_logo.png');
  }

  static String bundledLogoAsset(BuildContext context, String fallbackAsset) {
    if (!isBundledAppLogo(fallbackAsset)) {
      return fallbackAsset;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (fallbackAsset.endsWith('/logo_small_light.png') ||
        fallbackAsset.endsWith('/logo_small_dark.png') ||
        fallbackAsset.endsWith('/appbar_logo.png')) {
      return isDark ? Images.logoSmallDark : Images.logoSmallLight;
    }
    return isDark ? Images.logoDark : Images.logoLight;
  }

  static Widget loginLogo({
    required double width,
    double? height,
    BoxFit fit = BoxFit.contain,
    bool useHero = false,
    String? heroTag,
    /// Splash / cold start: show bundled asset only (no network, no flicker).
    bool bundledOnly = false,
  }) {
    return _BrandedLogo(
      logoKey: loginLogoKey,
      width: width,
      height: height,
      fit: fit,
      fallbackAsset: Images.logoLight,
      useHero: useHero,
      heroTag: heroTag,
      bundledOnly: bundledOnly,
    );
  }

  static Widget homeLogo({
    required double width,
    double? height,
    BoxFit fit = BoxFit.contain,
  }) {
    return _BrandedLogo(
      logoKey: homeLogoKey,
      width: width,
      height: height,
      fit: fit,
      fallbackAsset: Images.logoLight,
    );
  }

  static Widget homeLeadingLogo({
    required double width,
    double? height,
    BoxFit fit = BoxFit.fitWidth,
  }) {
    return _BundledThemedLogo(
      lightAsset: Images.logoSmallLight,
      darkAsset: Images.logoSmallDark,
      width: width,
      height: height ?? width,
      fit: fit,
    );
  }

  static Widget icon({
    required String key,
    required String fallbackAsset,
    double height = 30,
    double width = 30,
    BoxFit fit = BoxFit.contain,
    Color? color,
  }) {
    return _BrandedIcon(
      iconKey: key,
      fallbackAsset: fallbackAsset,
      height: height,
      width: width,
      fit: fit,
      color: color,
    );
  }

  static Set<String> _allIconUrls() {
    final urls = <String>{};
    final icons = _icons;
    if (icons != null) {
      for (final entry in icons.values) {
        for (final value in entry.values) {
          final resolved = resolveMediaUrl(value);
          if (resolved != null &&
              resolved.isNotEmpty &&
              !_isBundledDefaultIconPath(resolved)) {
            urls.add(resolved);
          }
        }
      }
    }

    return urls;
  }

  /// Downloads menu / branding icons into the image cache so the More sheet opens without flicker.
  static Future<void>? _readyFuture;

  static void invalidateCache() {
    _readyFuture = null;
  }

  static Future<void> ensureReady(BuildContext context) {
    return _readyFuture ??= _downloadAll(context);
  }

  static Future<void> precacheAll() {
    final context = Get.context;
    if (context == null || !context.mounted) {
      return Future.value();
    }
    return ensureReady(context);
  }

  static Future<void> _downloadAll(BuildContext context) async {
    final urls = _allIconUrls();
    if (urls.isEmpty) {
      return;
    }

    await Future.wait(urls.map((url) async {
      try {
        await precacheImage(CachedNetworkImageProvider(url), context);
      } catch (_) {
        //
      }
    }));
  }
}

class _BundledThemedLogo extends StatelessWidget {
  final String lightAsset;
  final String darkAsset;
  final double width;
  final double height;
  final BoxFit fit;

  const _BundledThemedLogo({
    required this.lightAsset,
    required this.darkAsset,
    required this.width,
    required this.height,
    required this.fit,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (_) {
        final asset = Theme.of(context).brightness == Brightness.dark
            ? darkAsset
            : lightAsset;
        return Image.asset(
          asset,
          width: width,
          height: height,
          fit: fit,
        );
      },
    );
  }
}

class _BrandedLogo extends StatelessWidget {
  final String logoKey;
  final double width;
  final double? height;
  final BoxFit fit;
  final String fallbackAsset;
  final bool useHero;
  final String? heroTag;
  final bool bundledOnly;

  const _BrandedLogo({
    required this.logoKey,
    required this.width,
    this.height,
    required this.fit,
    required this.fallbackAsset,
    this.useHero = false,
    this.heroTag,
    this.bundledOnly = false,
  });

  Widget _wrapHero(Widget child) {
    if (!useHero) {
      return child;
    }
    return Hero(
      tag: heroTag ?? MobileAppIconHelper.heroTag,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (_) {
        final h = height ?? width;
        final asset = MobileAppIconHelper.bundledLogoAsset(context, fallbackAsset);

        if (bundledOnly) {
          return _wrapHero(
            Image.asset(asset, width: width, height: h, fit: fit),
          );
        }

        return GetBuilder<SplashController>(
          builder: (_) {
            final remote = MobileAppIconHelper.logoUrlForKey(logoKey, context);

            return _wrapHero(
              _NetworkOrAssetImage(
                url: remote,
                width: width,
                height: h,
                fit: fit,
                fallbackAsset: asset,
              ),
            );
          },
        );
      },
    );
  }
}

class _BrandedIcon extends StatelessWidget {
  final String iconKey;
  final String fallbackAsset;
  final double height;
  final double width;
  final BoxFit fit;
  final Color? color;

  const _BrandedIcon({
    required this.iconKey,
    required this.fallbackAsset,
    required this.height,
    required this.width,
    required this.fit,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(builder: (themeController) {
      return GetBuilder<SplashController>(builder: (_) {
        final asset = MobileAppIconHelper.bundledMenuIconAsset(
          context,
          iconKey,
          fallbackAsset,
        );
        final url = MobileAppIconHelper.remoteUrlForContext(context, iconKey);

        return _NetworkOrAssetImage(
          key: ValueKey('$iconKey-${themeController.darkTheme}-$url-$asset'),
          url: url,
          width: width,
          height: height,
          fit: fit,
          fallbackAsset: asset,
          color: color,
        );
      });
    });
  }
}

class _NetworkOrAssetImage extends StatelessWidget {
  final String? url;
  final double width;
  final double height;
  final BoxFit fit;
  final String fallbackAsset;
  final Color? color;

  const _NetworkOrAssetImage({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    required this.fit,
    required this.fallbackAsset,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Image.asset(
        fallbackAsset,
        width: width,
        height: height,
        fit: fit,
        color: color,
      );
    }

    return Image(
      key: ValueKey(url),
      image: CachedNetworkImageProvider(url!),
      width: width,
      height: height,
      fit: fit,
      color: color,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return child;
        }
        return Image.asset(
          fallbackAsset,
          width: width,
          height: height,
          fit: fit,
          color: color,
        );
      },
      errorBuilder: (_, error, stack) => Image.asset(
        fallbackAsset,
        width: width,
        height: height,
        fit: fit,
        color: color,
      ),
    );
  }
}
