import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/features/receipt_scan/data/services/camera_service.dart'
    as camera_adapter;
import 'package:ant_budget/features/receipt_scan/domain/services/camera_service.dart';

/// Wires the platform camera adapter into receipt capture presentation.
final cameraServiceProvider = Provider.autoDispose<CameraService>((ref) {
  final service = camera_adapter.DeviceCameraService();
  ref.onDispose(service.dispose);
  return service;
});
