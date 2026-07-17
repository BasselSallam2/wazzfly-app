// One-off script to derive the branding assets in `assets/branding/` from the
// authoritative source logo at `ui-ux/app/logo.png`.
//
// The source PNG is a dark-navy mark on an opaque light/checkerboard
// background (no real alpha channel), so we recover transparency by treating
// dark pixels as "ink" and the rest as background.
//
// Outputs:
//   assets/branding/logo.png         — full mark + wordmark, transparent BG
//   assets/branding/logo_mark.png    — icon-only mark, transparent BG
//   assets/branding/launcher_icon.png — 1024x1024 PNG on the brand light
//                                       background, padded for adaptive icons
//
// Run with:
//   dart run tool/build_branding.dart
// Then re-generate native assets:
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create

import 'dart:io';
import 'package:image/image.dart' as img;

const int kIconSize = 1024;

// Brand colors (AppColors)
const int kBgR = 0xFF, kBgG = 0xFF, kBgB = 0xFF; // white
const int kInkR = 0x15, kInkG = 0x65, kInkB = 0xC0; // brandBlue

const double kIconPaddingFrac = 0.12;

/// Returns 0..1 "ink probability" for a pixel: 1 means dark navy logo, 0
/// means light background. Uses luminance and saturation to be robust to the
/// faint blue tint in the wordmark.
double _ink(int r, int g, int b) {
  // luminance via Rec. 709
  final lum = 0.2126 * r + 0.7152 * g + 0.0722 * b; // 0..255
  // logo is dark; bg is light. Threshold around 150.
  // Smoothly interpolate so anti-aliased edges keep their fade.
  const double low = 60; // strongly ink
  const double high = 180; // strongly background
  if (lum <= low) return 1.0;
  if (lum >= high) return 0.0;
  return (high - lum) / (high - low);
}

/// Build a transparent-background image where dark ink pixels keep their
/// original color and light background pixels become fully transparent.
img.Image _extractInk(img.Image src) {
  final w = src.width, h = src.height;
  final out = img.Image(width: w, height: h, numChannels: 4);
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final p = src.getPixel(x, y);
      final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
      final t = _ink(r, g, b);
      if (t <= 0.001) {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        // Keep original color but premultiplied-style alpha based on darkness.
        final a = (t * 255).round().clamp(0, 255);
        out.setPixelRgba(x, y, r, g, b, a);
      }
    }
  }
  return out;
}

img.Image _trimAlpha(img.Image src, {int alphaThreshold = 16}) {
  int minX = src.width, minY = src.height, maxX = 0, maxY = 0;
  bool any = false;
  for (int y = 0; y < src.height; y++) {
    for (int x = 0; x < src.width; x++) {
      if (src.getPixel(x, y).a > alphaThreshold) {
        any = true;
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
  }
  if (!any) return src;
  return img.copyCrop(
    src,
    x: minX,
    y: minY,
    width: maxX - minX + 1,
    height: maxY - minY + 1,
  );
}

/// Find the icon-only mark by scanning rows of the trimmed (alpha-channel)
/// image and locating the gap between the icon block and the wordmark.
img.Image _isolateIcon(
  img.Image trimmed, {
  int alphaThreshold = 32,
  double densityThreshold = 0.005,
}) {
  final w = trimmed.width, h = trimmed.height;
  final density = List<double>.filled(h, 0);
  for (int y = 0; y < h; y++) {
    int n = 0;
    for (int x = 0; x < w; x++) {
      if (trimmed.getPixel(x, y).a > alphaThreshold) n++;
    }
    density[y] = n / w;
  }

  final minGap = (h * 0.02).round().clamp(3, h);
  int y = 0;
  while (y < h && density[y] < densityThreshold) {
    y++;
  }
  while (y < h && density[y] >= densityThreshold) {
    y++;
  }
  final gapStart = y;
  int gapLen = 0;
  while (y < h && density[y] < densityThreshold) {
    gapLen++;
    y++;
  }
  if (gapLen < minGap || gapStart <= 0) return trimmed;
  final iconBox = img.copyCrop(
    trimmed,
    x: 0,
    y: 0,
    width: w,
    height: gapStart,
  );
  return _trimAlpha(iconBox, alphaThreshold: alphaThreshold);
}

/// Convert any RGBA mark to a clean white-on-transparent silhouette by
/// promoting any pixel above an alpha threshold to fully opaque white.
img.Image _whiteSilhouette(img.Image mark, {int alphaThreshold = 96}) {
  final w = mark.width, h = mark.height;
  final out = img.Image(width: w, height: h, numChannels: 4);
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final p = mark.getPixel(x, y);
      if (p.a > alphaThreshold) {
        out.setPixelRgba(x, y, 255, 255, 255, 255);
      } else {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
      }
    }
  }
  return out;
}

img.Image _composeLauncher(img.Image iconMark) {
  final silhouette = _whiteSilhouette(iconMark);

  final canvas = img.Image(
    width: kIconSize,
    height: kIconSize,
    numChannels: 4,
  );
  img.fill(canvas, color: img.ColorRgba8(kInkR, kInkG, kInkB, 255));

  final pad = (kIconSize * kIconPaddingFrac).round();
  final maxW = kIconSize - 2 * pad;
  final maxH = kIconSize - 2 * pad;
  final scale = (maxW / silhouette.width) < (maxH / silhouette.height)
      ? maxW / silhouette.width
      : maxH / silhouette.height;
  final newW = (silhouette.width * scale).round();
  final newH = (silhouette.height * scale).round();

  final painted = img.copyResize(
    silhouette,
    width: newW,
    height: newH,
    interpolation: img.Interpolation.cubic,
  );

  final dx = (kIconSize - newW) ~/ 2;
  final dy = (kIconSize - newH) ~/ 2;
  img.compositeImage(canvas, painted, dstX: dx, dstY: dy);
  return canvas;
}

void main(List<String> args) {
  final repoRoot = Directory.current.path;
  final src = File('$repoRoot/../ui-ux/app/logo.png');
  if (!src.existsSync()) {
    stderr.writeln('Source logo not found: ${src.path}');
    exit(1);
  }
  final raw = img.decodePng(src.readAsBytesSync());
  if (raw == null) {
    stderr.writeln('Failed to decode source logo');
    exit(1);
  }
  final rgba = raw.numChannels == 4 ? raw : raw.convert(numChannels: 4);

  final inkOnly = _extractInk(rgba);
  final fullTrimmed = _trimAlpha(inkOnly);
  final iconOnly = _isolateIcon(fullTrimmed);
  final launcher = _composeLauncher(iconOnly);

  final outDir = Directory('$repoRoot/assets/branding');
  outDir.createSync(recursive: true);

  File('${outDir.path}/logo.png')
      .writeAsBytesSync(img.encodePng(fullTrimmed));
  File('${outDir.path}/logo_mark.png')
      .writeAsBytesSync(img.encodePng(iconOnly));
  File('${outDir.path}/launcher_icon.png')
      .writeAsBytesSync(img.encodePng(launcher));

  stdout.writeln('logo.png          -> ${fullTrimmed.width}x${fullTrimmed.height}');
  stdout.writeln('logo_mark.png     -> ${iconOnly.width}x${iconOnly.height}');
  stdout.writeln('launcher_icon.png -> ${launcher.width}x${launcher.height}');
}
