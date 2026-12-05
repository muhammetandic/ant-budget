import 'package:ant_budget/core/error/failure.dart';

/// Helper for creating consistent NotFoundFailure instances.
///
/// This class centralizes the message formatting for NotFoundFailure to ensure
/// consistency across the app. Use [forEntity] to create failures with the
/// standard message format.
final class NotFoundFailureHelper {
  const NotFoundFailureHelper._();

  /// Creates a NotFoundFailure for the given entity type and ID.
  ///
  /// The message follows the format: "{entityType} with ID {id} not found."
  /// For entities without an ID, use [forEntityType].
  static NotFoundFailure forEntity({
    required String entityType,
    Object? entityId,
  }) {
    return NotFoundFailure(
      message: '$entityType with ID $entityId not found.',
      entityType: entityType,
      entityId: entityId,
    );
  }

  /// Creates a NotFoundFailure for the given entity type without an ID.
  ///
  /// The message follows the format: "{entityType} not found."
  static NotFoundFailure forEntityType({
    required String entityType,
  }) {
    return NotFoundFailure(
      message: '$entityType not found.',
      entityType: entityType,
    );
  }
}
