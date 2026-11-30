import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:ant_budget/features/receipt_scan/data/services/camera_service.dart'
    as camera_adapter;
import 'package:ant_budget/features/receipt_scan/domain/services/camera_service.dart';
import 'package:ant_budget/l10n/l10n.dart';

part 'camera_providers.g.dart';

/// Builds the platform-owned camera preview with the capture controls already
/// wired. Presentation receives a widget, never a native controller.
typedef CameraPreviewBuilder = Widget Function({
  required bool capturing,
  required VoidCallback onCapture,
});

/// Camera service instance shared by the capture screen.
@riverpod
CameraService cameraService(Ref ref) {
  final service = camera_adapter.DeviceCameraService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
}

/// Preview adapter for [service].
@riverpod
CameraPreviewBuilder cameraPreviewBuilder(Ref ref, CameraService service) =>
    ({required capturing, required onCapture}) => _CameraPreview(
      service: service,
      capturing: capturing,
      onCapture: onCapture,
    );

class _CameraPreview extends StatelessWidget {
  const _CameraPreview({
    required this.service,
    required this.capturing,
    required this.onCapture,
  });

  final CameraService service;
  final bool capturing;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    final controller = switch (service) {
      camera_adapter.DeviceCameraService(:final controller) => controller,
      _ => null,
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: Colors.black,
          child: controller?.value.isInitialized == true
              ? CameraPreview(controller!)
              : const SizedBox.shrink(),
        ),
        Positioned(
          top: 16,
          left: 24,
          right: 24,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              context.l10n.scanInstruction,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 32,
          child: Center(
            child: FloatingActionButton.large(
              onPressed: capturing ? null : onCapture,
              child: capturing
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.camera_alt),
            ),
          ),
        ),
      ],
    );
  }
}
