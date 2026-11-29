import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:ant_budget/features/receipt_scan/domain/services/receipt_image_store.dart';

/// Default [ReceiptImageStore] backed by the application documents directory.
final class DeviceReceiptImageStore implements ReceiptImageStore {
  DeviceReceiptImageStore({this.documents = getApplicationDocumentsDirectory});

  /// Directory resolver, injectable so path handling is unit-testable.
  final Future<Directory> Function() documents;

  @override
  Future<String> saveCaptured(String sourcePath) async {
    final directory = await _directory();
    await directory.create(recursive: true);
    final extension = sourcePath.toLowerCase().endsWith('.png')
        ? '.png'
        : '.jpg';
    final destination =
        '${directory.path}${Platform.pathSeparator}'
        'receipt_${DateTime.now().microsecondsSinceEpoch}$extension';
    final source = File(sourcePath);
    try {
      return (await source.copy(destination)).path;
    } finally {
      if (await source.exists()) await source.delete();
    }
  }

  @override
  Future<void> delete(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final documentsDirectory = await documents();
      final directory = Directory(
        '${documentsDirectory.path}${Platform.pathSeparator}receipt_images',
      );
      final allowedPrefix =
          '${_normalize(directory.path)}${Platform.pathSeparator}';
      final file = File(_normalize(File(path).absolute.path));
      if (!file.path.startsWith(allowedPrefix)) return;
      if (await file.exists()) await file.delete();

      // Diagnostic copies carry the same stable stem. Removing them with the
      // receipt keeps deleted financial data from lingering on the device.
      final evidenceDirectory = Directory(
        '${documentsDirectory.path}${Platform.pathSeparator}scan_diagnostics',
      );
      final stem = receiptFileStem(file.path);
      for (final suffix in const ['.jpg', '.txt']) {
        final evidence = File(
          '${evidenceDirectory.path}${Platform.pathSeparator}scan_$stem$suffix',
        );
        if (await evidence.exists()) await evidence.delete();
      }
    } catch (_) {
      // Cleanup is best effort: a stored transaction must not disappear or
      // appear to fail because the photo file could not be removed.
    }
  }

  Future<Directory> _directory() async {
    final documentsDirectory = await documents();
    return Directory(
      '${documentsDirectory.path}${Platform.pathSeparator}receipt_images',
    );
  }
}

/// Collapses `.` and `..` segments so a restored row cannot point outside the
/// receipt folder with a path such as `receipt_images/../private.db`.
String _normalize(String path) =>
    Uri.file(path).normalizePath().toFilePath(windows: Platform.isWindows);
