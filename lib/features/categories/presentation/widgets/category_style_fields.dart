import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/theme/category_icon_mapper.dart';
import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/features/categories/presentation/category_icon_label.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Colours a category can be given, matching the palette of the seeded ones.
const List<int> _palette = [
  0xFF2E7D32,
  0xFFEF6C00,
  0xFF1565C0,
  0xFF6A1B9A,
  0xFF00838F,
  0xFFC62828,
  0xFF4527A0,
  0xFF00796B,
  0xFF455A64,
  0xFFD81B60,
  0xFF8E24AA,
  0xFF5E35B1,
  0xFF3949AB,
  0xFF1E88E5,
  0xFF039BE5,
  0xFF00ACC1,
  0xFF00897B,
  0xFF43A047,
  0xFF7CB342,
  0xFFC0CA33,
  0xFFFDD835,
  0xFFFFB300,
  0xFFFB8C00,
  0xFFF4511E,
  0xFF6D4C41,
  0xFF757575,
  0xFF283593,
  0xFFFF7043,
  0xFF8D6E63,
  0xFF78909C,
];

/// Number of choices shown before each picker's "more" button.
const int _previewCount = 6;

/// Picks the icon of a category.
class CategoryIconField extends StatefulWidget {
  const CategoryIconField({
    super.key,
    required this.icon,
    required this.color,
    required this.onChanged,
  });

  /// Icon a brand new category starts with.
  static const CategoryIcon initialIcon = CategoryIcon.groceries;

  /// Currently picked icon.
  final CategoryIcon icon;

  /// Colour currently picked, used to highlight the selection.
  final int color;

  /// Invoked with the icon the user tapped.
  final ValueChanged<CategoryIcon> onChanged;

  @override
  State<CategoryIconField> createState() => _CategoryIconFieldState();
}

class _CategoryIconFieldState extends State<CategoryIconField> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final candidates = _showAll
        ? CategoryIcon.values
        : _visibleChoices(CategoryIcon.values);
    return Column(
      children: [
        GridView.count(
          crossAxisCount: 6,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1,
          children: [
            for (final candidate in candidates)
              _Choice(
                key: ValueKey('iconChoice_${candidate.name}'),
                selected: candidate == widget.icon,
                accent: widget.color,
                label: categoryIconLabel(context.l10n, candidate),
                onTap: () => widget.onChanged(candidate),
                child: Icon(
                  CategoryIconMapper.resolve(candidate),
                  color: candidate == widget.icon
                      ? Color(widget.color)
                      : palette.muted,
                ),
              ),
          ],
        ),
        _MoreLessButton(
          key: const ValueKey('iconMore'),
          showAll: _showAll,
          onPressed: () => setState(() => _showAll = !_showAll),
        ),
      ],
    );
  }
}

/// Picks the colour of a category.
class CategoryColorField extends StatefulWidget {
  const CategoryColorField({
    super.key,
    required this.color,
    required this.onChanged,
  });

  /// Colour a brand new category is created with.
  static const int initialColor = 0xFF2E7D32;

  /// Currently picked colour.
  final int color;

  /// Invoked with the colour the user tapped.
  final ValueChanged<int> onChanged;

  @override
  State<CategoryColorField> createState() => _CategoryColorFieldState();
}

class _CategoryColorFieldState extends State<CategoryColorField> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final candidates = _showAll ? _palette : _visibleChoices(_palette);
    return Column(
      children: [
        GridView.count(
          crossAxisCount: 6,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1,
          children: [
            for (final candidate in candidates)
              _Choice(
                key: ValueKey('colorChoice_${candidate.toRadixString(16)}'),
                selected: candidate == widget.color,
                accent: candidate,
                label: context.l10n.categoryColorOption(
                  _palette.indexOf(candidate) + 1,
                ),
                onTap: () => widget.onChanged(candidate),
                child: SizedBox.square(
                  dimension: 26,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(candidate),
                    ),
                  ),
                ),
              ),
          ],
        ),
        _MoreLessButton(
          key: const ValueKey('colorMore'),
          showAll: _showAll,
          onPressed: () => setState(() => _showAll = !_showAll),
        ),
      ],
    );
  }
}

/// First six choices stay visible; "more" reveals the rest of [choices].
List<T> _visibleChoices<T>(List<T> choices) =>
    choices.take(_previewCount).toList();

class _MoreLessButton extends StatelessWidget {
  const _MoreLessButton({
    super.key,
    required this.showAll,
    required this.onPressed,
  });

  final bool showAll;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        style: TextButton.styleFrom(foregroundColor: palette.muted),
        onPressed: onPressed,
        icon: Icon(showAll ? Icons.expand_less : Icons.expand_more),
        label: Text(
          showAll ? context.l10n.actionLess : context.l10n.actionMore,
        ),
      ),
    );
  }
}

/// Circular tap target of both pickers; only the ring highlights [selected].
class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.selected,
    required this.accent,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final int accent;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    return MergeSemantics(
      child: Semantics(
        label: label,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected
                  ? Color(accent).withValues(alpha: 0.14)
                  : palette.surface,
              border: Border.all(
                color: selected ? Color(accent) : palette.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
