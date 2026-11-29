import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ant_budget/features/receipt_scan/data/providers/receipt_scan_providers.dart';
import 'package:ant_budget/features/receipt_scan/domain/values/scan_receipt_request.dart';

/// Diagnostics-only: replays the scan pipeline over images staged on device.
///
/// Enabled with `--dart-define=ANT_SCAN_DIAGNOSTICS=true`. Copy images into the
/// `receiptscan/` folder of the app's external storage, launch the app, and
/// each image is recognised and parsed through the *production* wiring; the
/// result is reduced to a pass/fail line in logcat and the raw evidence is
/// written by [DiagnosticOcrService]. Merchant, amount and date never reach the
/// log; this lets a bad scan be reproduced from a photo without the camera.
final class ScanReplayRunner {
  const ScanReplayRunner(this._container);

  final ProviderContainer _container;

  /// Whether this build asked for scan diagnostics.
  static const bool enabled = bool.fromEnvironment('ANT_SCAN_DIAGNOSTICS');

  Future<void> runIfRequested() async {
    if (!enabled) return;
    try {
      await _replay();
    } catch (_) {
      // Diagnostics must never break startup, and the error may carry a path.
      debugPrint('[scan-replay] replay aborted.');
    }
  }

  Future<void> _replay() async {
    final base = await getExternalStorageDirectory();
    if (base == null) return;
    final inbox = Directory('${base.path}/receiptscan');
    if (!await inbox.exists()) return;

    final images = await inbox
        .list()
        .where((entity) => entity is File && _isImage(entity.path))
        .cast<File>()
        .toList();
    if (images.isEmpty) return;

    // Keep the provider graph alive for the whole replay.
    final subscription = _container.listen(
      scanReceiptUseCaseProvider,
      (previous, next) {},
    );
    try {
      final useCase = _container.read(scanReceiptUseCaseProvider);
      for (final image in images) {
        final result = await useCase(ScanReceiptRequest(imagePath: image.path));
        final outcome = result.fold((_) => 'failed', (_) => 'ok');
        debugPrint('[scan-replay] ${image.path.split('/').last}: $outcome');
      }
    } finally {
      subscription.close();
    }
  }

  bool _isImage(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png');
  }
}
