import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/result.dart';
import 'package:ant_budget/core/values/unit.dart';

/// Port for receipt capture.
///
/// Preview rendering is a platform detail: an adapter in the data layer owns
/// the native controller and supplies the preview widget. This port only
/// describes lifecycle and capture behaviour.
abstract interface class CameraService {
  Future<Result<Unit, Failure>> initialize();
  Future<void> suspend();
  Future<Result<String, Failure>> takePicture();
  Future<void> dispose();
}
