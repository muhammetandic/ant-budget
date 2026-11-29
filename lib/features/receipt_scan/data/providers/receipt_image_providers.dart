import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:ant_budget/features/receipt_scan/data/services/receipt_image_store.dart';
import 'package:ant_budget/features/receipt_scan/domain/services/receipt_image_store.dart';

part 'receipt_image_providers.g.dart';

/// App-private owner of captured receipt photos.
@riverpod
ReceiptImageStore receiptImageStore(Ref ref) => DeviceReceiptImageStore();
