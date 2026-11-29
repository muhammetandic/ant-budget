import 'package:ant_budget/core/error/failure.dart';

/// Returns a domain failure when [error] belongs to a registered boundary, or
/// `null` when the generic fallback should be used.
typedef FailureResolver = Failure? Function(
  Object error,
  StackTrace? stackTrace,
);

/// Translates arbitrary thrown objects into modelled [Failure]s.
///
/// The core knows no framework exception types. Boundary adapters register
/// their own [FailureResolver]s (see `core/data/error`), everything above the
/// data layer only ever sees domain [Failure]s.
abstract final class FailureMapper {
  static final List<FailureResolver> _resolvers = <FailureResolver>[];

  /// Adds a boundary resolver once.
  static void register(FailureResolver resolver) {
    if (!_resolvers.contains(resolver)) _resolvers.add(resolver);
  }

  /// Maps [error] onto the closest matching [Failure].
  ///
  /// A [Failure] is returned untouched, which makes the mapper safe to call
  /// more than once for the same error.
  static Failure map(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) return error;
    for (final resolver in _resolvers) {
      final failure = resolver(error, stackTrace);
      if (failure != null) return failure;
    }
    return UnexpectedFailure(
      message: 'Something went wrong. Please try again.',
      cause: error,
      stackTrace: stackTrace,
    );
  }
}
