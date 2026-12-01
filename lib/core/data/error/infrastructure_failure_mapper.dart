import 'dart:io' show FileSystemException;

import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:flutter/services.dart' show PlatformException;
import 'package:sqlite3/sqlite3.dart' show SqliteException;
import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/failure_mapper.dart';

/// Registers the infrastructure exception rules of the data layer.
///
/// [FailureMapper] itself stays framework-agnostic: knowing about Drift,
/// sqlite3 and platform channels belongs here, at the boundary that creates
/// those exceptions. Registration is idempotent, so every database instance may
/// call it.
void registerInfrastructureFailureMappers() {
  FailureMapper.register(_mapInfrastructureError);
}

Failure? _mapInfrastructureError(Object error, StackTrace? stackTrace) {
  if (error is DriftRemoteException || error is SqliteException) {
    return StorageFailure(
      message: 'The local database could not complete the operation.',
      cause: error,
      stackTrace: stackTrace,
    );
  }
  if (error is FileSystemException) {
    return StorageFailure(
      message: 'The file system could not complete the operation.',
      cause: error,
      stackTrace: stackTrace,
    );
  }
  if (error is FormatException) {
    return ParseFailure(
      message: 'The data format is invalid.',
      issue: ParseIssue.emptyInput,
      cause: error,
      stackTrace: stackTrace,
    );
  }
  if (error is PlatformException) {
    return UnexpectedFailure(
      message: 'The device could not complete the operation.',
      code: UnexpectedFailureCode.platform,
      cause: error,
      stackTrace: stackTrace,
    );
  }
  return null;
}
