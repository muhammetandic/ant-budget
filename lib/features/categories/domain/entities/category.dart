import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';

/// A spending category transactions can be assigned to.
@immutable
final class Category extends Equatable {
  const Category({
    this.id,
    required this.name,
    required this.icon,
    required this.colorValue,
    this.isDefault = false,
    this.kind = TransactionKind.expense,
  });

  /// Database identity; `null` for a category that was not saved yet.
  final int? id;

  final String name;

  /// Semantic icon, resolved to an `IconData` by the presentation layer.
  final CategoryIcon icon;

  /// ARGB colour stored as an int so the entity stays Flutter-free.
  final int colorValue;

  /// Whether the category ships with the app.
  final bool isDefault;

  /// Direction this category is meant for.
  final TransactionKind kind;

  @override
  List<Object?> get props => [id, name, icon, colorValue, isDefault, kind];
}
