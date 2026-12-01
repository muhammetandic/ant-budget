import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/unit.dart';
import 'package:ant_budget/features/receipt_scan/data/services/receipt_image_store.dart';
import 'package:ant_budget/features/receipt_scan/domain/services/receipt_image_store.dart';
import 'package:ant_budget/features/receipt_scan/domain/services/camera_service.dart';

/// [CameraService] backed by the `camera` plugin and `permission_handler`.
final class DeviceCameraService implements CameraService {
  DeviceCameraService({
    this.resolution = ResolutionPreset.high,
    ReceiptImageStore? images,
  }) : _images = images ?? DeviceReceiptImageStore();

  /// Requested capture resolution.
  final ResolutionPreset resolution;

  /// App-private owner of the captured photo files.
  final ReceiptImageStore _images;

  CameraController? _controller;
  bool _isDisposed = false;
  Future<Result<Unit, Failure>>? _initializing;
  int? _initializingSession;
  int _session = 0;

  /// Generates a unique session ID to avoid any theoretical counter wrap-around
  /// (Dart ints are arbitrary precision, but this is more robust).
  int _nextSessionId() => ++_session;

  /// Native controller used by the data-layer preview widget.
  CameraController? get controller => _controller;

  bool get _isReady => _controller?.value.isInitialized ?? false;

  @override
  Future<Result<Unit, Failure>> initialize() {
    if (_isDisposed) {
      return Future.value(
        const Result.err(
          CameraFailure(
            message: 'The camera service is no longer available.',
            code: CameraFailureCode.unavailable,
          ),
        ),
      );
    }
    if (_isReady) return Future.value(const Result.ok(Unit.instance));
    final pending = _initializing;
    if (pending != null) {
      if (_initializingSession == _session) return pending;
      return pending.then((_) => initialize());
    }
    final session = _nextSessionId();
    final future = Result.attemptAsync(
      () async {
        final permission = await Permission.camera.request();
        if (!permission.isGranted) {
          throw const CameraFailure(
            message: 'Camera access is required to scan a receipt.',
            code: CameraFailureCode.permissionDenied,
          );
        }

        final cameras = await availableCameras();
        if (cameras.isEmpty) {
          throw const CameraFailure(
            message: 'No camera is available on this device.',
            code: CameraFailureCode.unavailable,
          );
        }

        final controller = CameraController(
          _backCameraOf(cameras),
          resolution,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.jpeg,
        );
        await controller.initialize();

        // The screen may have been left while the camera was opening.
        if (_isDisposed || session != _session) {
          await controller.dispose();
          throw const CameraFailure(
            message: 'The camera session ended before it was ready.',
            code: CameraFailureCode.unavailable,
          );
        }

        _controller = controller;
        return Unit.instance;
      },
      onError: (error, stackTrace) => error is Failure
          ? error
          : CameraFailure(
              message: 'The camera could not be opened.',
              code: CameraFailureCode.unavailable,
              cause: error,
              stackTrace: stackTrace,
            ),
    );
    _initializing = future;
    _initializingSession = session;
    return future.whenComplete(() {
      if (identical(_initializing, future)) {
        _initializing = null;
        _initializingSession = null;
      }
    });
  }

  @override
  Future<Result<String, Failure>> takePicture() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _isDisposed) {
      return Future.value(
        const Result.err(
          CameraFailure(
            message: 'The camera is not ready yet.',
            code: CameraFailureCode.unavailable,
          ),
        ),
      );
    }
    final session = _session;
    return Result.attemptAsync(
      () async {
        final captured = await controller.takePicture();
        // Verify session hasn't changed (e.g., due to pause/resume).
        if (_isDisposed || session != _session) {
          throw const CameraFailure(
            message: 'The camera session ended before capture completed.',
            code: CameraFailureCode.unavailable,
          );
        }
        return _images.saveCaptured(captured.path);
      },
      onError: (error, stackTrace) => CameraFailure(
        message: 'The photo could not be captured. Please try again.',
        code: CameraFailureCode.captureFailed,
        cause: error,
        stackTrace: stackTrace,
      ),
    );
  }

  @override
  Future<void> dispose() async {
    _isDisposed = true;
    await suspend();
  }

  @override
  Future<void> suspend() async {
    _nextSessionId();
    final controller = _controller;
    _controller = null;
    try {
      await controller?.dispose();
    } catch (_) {
      // A controller that failed to release is already detached. Suspension is
      // a lifecycle step, not a user action: never let it surface as an error.
    }
  }

  CameraDescription _backCameraOf(List<CameraDescription> cameras) =>
      cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
}
