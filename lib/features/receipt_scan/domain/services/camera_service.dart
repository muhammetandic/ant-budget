import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/unit.dart';

/// Port for receipt capture. Platform adapters own preview rendering details.
abstract interface class CameraService {
  Future<Result<Unit, Failure>> initialize();
  Future<void> suspend();
  bool get isReady;

  /// Opaque platform handle consumed by the presentation preview adapter.
  Object? get previewHandle;

  Future<Result<String, Failure>> takePicture();
  Future<void> dispose();
}
