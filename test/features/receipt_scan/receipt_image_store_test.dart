import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/features/receipt_scan/data/services/receipt_image_store.dart';
import 'package:ant_budget/features/receipt_scan/domain/services/receipt_image_store.dart';

void main() {
  late Directory documents;
  late ReceiptImageStore store;

  setUp(() async {
    documents = await Directory.systemTemp.createTemp('ant_receipt_store_');
    store = DeviceReceiptImageStore(documents: () async => documents);
  });

  tearDown(() async {
    if (await documents.exists()) await documents.delete(recursive: true);
  });

  test('moves the camera original into private storage', () async {
    final original = File('${documents.path}${Platform.pathSeparator}tmp.jpg');
    await original.writeAsString('receipt');

    final saved = await store.saveCaptured(original.path);

    expect(await File(saved).exists(), isTrue);
    expect(saved, contains('receipt_images'));
    expect(await original.exists(), isFalse);
  });

  test('deletes only files inside the receipt folder', () async {
    final receipts = Directory(
      '${documents.path}${Platform.pathSeparator}receipt_images',
    );
    await receipts.create(recursive: true);
    final stored = File(
      '${receipts.path}${Platform.pathSeparator}receipt_1.jpg',
    )..writeAsStringSync('receipt');
    final outside = File(
      '${documents.path}${Platform.pathSeparator}private.jpg',
    )..writeAsStringSync('private');
    final evidenceDirectory = Directory(
      '${documents.path}${Platform.pathSeparator}scan_diagnostics',
    );
    await evidenceDirectory.create(recursive: true);
    final photoEvidence = File(
      '${evidenceDirectory.path}${Platform.pathSeparator}scan_receipt_1.jpg',
    )..writeAsStringSync('photo');
    final textEvidence = File(
      '${evidenceDirectory.path}${Platform.pathSeparator}scan_receipt_1.txt',
    )..writeAsStringSync('text');

    await store.delete(stored.path);
    await store.delete(outside.path);
    await store.delete(
      '${receipts.path}${Platform.pathSeparator}..'
      '${Platform.pathSeparator}private.jpg',
    );

    expect(await stored.exists(), isFalse);
    expect(await photoEvidence.exists(), isFalse);
    expect(await textEvidence.exists(), isFalse);
    expect(await outside.exists(), isTrue);
  });
}
