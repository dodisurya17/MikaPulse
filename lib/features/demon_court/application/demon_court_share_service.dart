import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/demon_court_achievement_models.dart';
import '../domain/demon_court_models.dart';
import '../presentation/widgets/demon_court_achievement_share_card.dart';
import '../presentation/widgets/demon_court_share_card.dart';

/// Platform abstraction for invoking the native Android share sheet.
abstract interface class DemonCourtSharePlatform {
  Future<void> shareImage({
    required String filePath,
    required String mimeType,
    required String text,
    required String subject,
  });
}

class MethodChannelDemonCourtSharePlatform implements DemonCourtSharePlatform {
  const MethodChannelDemonCourtSharePlatform();

  static const MethodChannel _channel = MethodChannel(
    'com.example.myfinance/share',
  );

  @override
  Future<void> shareImage({
    required String filePath,
    required String mimeType,
    required String text,
    required String subject,
  }) async {
    await _channel.invokeMethod<bool>('shareImage', <String, Object?>{
      'filePath': filePath,
      'mimeType': mimeType,
      'text': text,
      'subject': subject,
    });
  }
}

/// Captures a high-resolution `1080x1350` PNG of [DemonCourtShareCard] using a
/// temporary off-screen [RepaintBoundary] and opens the native Android share
/// sheet.
class DemonCourtShareService {
  DemonCourtShareService({
    DemonCourtSharePlatform? platform,
    Future<Directory> Function()? cacheDirectoryResolver,
    this.frameWaiter,
    this.pngCaptureOverride,
  }) : _platform = platform ?? const MethodChannelDemonCourtSharePlatform(),
       _cacheDirectoryResolver =
           cacheDirectoryResolver ?? getTemporaryDirectory;

  final DemonCourtSharePlatform _platform;
  final Future<Directory> Function() _cacheDirectoryResolver;
  final Future<void> Function()? frameWaiter;
  final Future<Uint8List> Function(
    BuildContext context, {
    required DemonCourtRank rank,
    required DateTime achievedAt,
    String? displayName,
  })?
  pngCaptureOverride;

  static const String _shareSubdir = 'demon_court_shares';
  static const Duration _staleFileMaxAge = Duration(minutes: 10);

  /// Captures an already-laid-out [RenderRepaintBoundary] to high-resolution
  /// PNG bytes (`1080x1350` for [DemonCourtShareCard]).
  static Future<Uint8List> captureBoundaryPng(
    RenderRepaintBoundary boundary, {
    double pixelRatio = DemonCourtShareCard.exportPixelRatio,
  }) async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Unable to encode share card image.');
      }
      return byteData.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// Renders the privacy-safe [DemonCourtShareCard] to a `1080x1350` PNG byte
  /// buffer using an off-screen overlay [RepaintBoundary].
  Future<Uint8List> captureShareCardPng(
    BuildContext context, {
    required DemonCourtRank rank,
    required DateTime achievedAt,
    String? displayName,
  }) async {
    if (pngCaptureOverride != null) {
      return pngCaptureOverride!(
        context,
        rank: rank,
        achievedAt: achievedAt,
        displayName: displayName,
      );
    }

    final overlay = Overlay.of(context, rootOverlay: true);

    // Pre-decode the 512px badge asset before capture so the first frame paints
    // crisp artwork immediately.
    await precacheImage(
      AssetImage(rank.assetPath(DemonCourtBadgeSize.s512)),
      context,
    );

    final boundaryKey = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -2000,
        top: -2000,
        child: IgnorePointer(
          child: Material(
            type: MaterialType.transparency,
            child: RepaintBoundary(
              key: boundaryKey,
              child: DemonCourtShareCard(
                rank: rank,
                achievedAt: achievedAt,
                displayName: displayName,
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    try {
      // Wait for layout & paint of the off-screen RepaintBoundary.
      if (frameWaiter != null) {
        await frameWaiter!();
      } else {
        WidgetsBinding.instance.scheduleFrame();
        await WidgetsBinding.instance.endOfFrame;
        await Future<void>.delayed(const Duration(milliseconds: 24));
      }

      final renderObject = boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('Unable to prepare share card for rendering.');
      }

      return await captureBoundaryPng(renderObject);
    } finally {
      entry.remove();
    }
  }

  /// Generates the `1080x1350` share card PNG, writes it into the FileProvider
  /// cache folder, cleans up stale share images, and opens the native share
  /// sheet. Returns the created [File] for audit/testing.
  Future<File> shareRankBadge(
    BuildContext context, {
    required DemonCourtRank rank,
    required DateTime achievedAt,
    String? displayName,
  }) async {
    final pngBytes = await captureShareCardPng(
      context,
      rank: rank,
      achievedAt: achievedAt,
      displayName: displayName,
    );

    final dir = await _ensureShareDirectory();
    unawaited(_cleanupStaleFiles(dir));

    final fileName =
        'pulse_rank_${rank.slug}_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(pngBytes, flush: true);

    final shareText =
        'Unlocked ${rank.name} (Level ${rank.level} · ${rank.rarity.label} · Tier ${rank.tier}) in Mika PULSE!';

    await _platform.shareImage(
      filePath: file.path,
      mimeType: 'image/png',
      text: shareText,
      subject: 'Mika PULSE — ${rank.name}',
    );
    return file;
  }

  /// Renders and shares a privacy-safe `1080x1350` PNG for an unlocked
  /// achievement using the native Android share sheet.
  Future<File> shareAchievement(
    BuildContext context, {
    required DemonCourtAchievementDefinition achievement,
    required DateTime unlockedAt,
    String? displayName,
    String? equippedTitle,
  }) async {
    final overlay = Overlay.of(context, rootOverlay: true);
    final boundaryKey = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -2000,
        top: -2000,
        child: IgnorePointer(
          child: Material(
            type: MaterialType.transparency,
            child: RepaintBoundary(
              key: boundaryKey,
              child: DemonCourtAchievementShareCard(
                achievement: achievement,
                unlockedAt: unlockedAt,
                displayName: displayName,
                equippedTitle: equippedTitle,
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    final Uint8List pngBytes;
    try {
      if (frameWaiter != null) {
        await frameWaiter!();
      } else {
        WidgetsBinding.instance.scheduleFrame();
        await WidgetsBinding.instance.endOfFrame;
        await Future<void>.delayed(const Duration(milliseconds: 24));
      }
      final renderObject = boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('Unable to render achievement share card.');
      }
      pngBytes = await captureBoundaryPng(renderObject);
    } finally {
      entry.remove();
    }

    final dir = await _ensureShareDirectory();
    unawaited(_cleanupStaleFiles(dir));

    final fileName =
        'pulse_achievement_${achievement.id}_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(pngBytes, flush: true);

    await _platform.shareImage(
      filePath: file.path,
      mimeType: 'image/png',
      text: 'Unlocked "${achievement.title}" in Mika PULSE!',
      subject: 'Mika PULSE — ${achievement.title}',
    );
    return file;
  }

  Future<Directory> _ensureShareDirectory() async {
    final base = await _cacheDirectoryResolver();
    final dir = Directory('${base.path}${Platform.pathSeparator}$_shareSubdir');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> _cleanupStaleFiles(Directory dir) async {
    try {
      final cutoff = DateTime.now().subtract(_staleFileMaxAge);
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final stat = await entity.stat();
        if (stat.modified.isBefore(cutoff)) {
          await entity.delete();
        }
      }
    } catch (_) {
      // Best-effort temp cleanup.
    }
  }
}

final demonCourtShareServiceProvider = Provider<DemonCourtShareService>((ref) {
  return DemonCourtShareService();
});
