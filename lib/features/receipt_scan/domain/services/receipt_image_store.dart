/// Owns the app-private files that hold receipt photos.
///
/// Both capture and deletion go through this port so a photo can never be
/// written outside `receipt_images/` or deleted from an arbitrary path carried
/// by a restored database row.
abstract interface class ReceiptImageStore {
  /// Copies a camera-produced file into app-private storage and removes the
  /// camera's temporary original.
  Future<String> saveCaptured(String sourcePath);

  /// Deletes [path] and its diagnostic evidence when it is an app-owned photo.
  Future<void> delete(String? path);
}

/// Stable, safe stem shared by a receipt photo and its diagnostic evidence.
String receiptFileStem(String path) {
  final base = path.split(RegExp(r'[\\/]')).last;
  final withoutExtension = base.replaceFirst(RegExp(r'\.[^.]*$'), '');
  return withoutExtension.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
}
