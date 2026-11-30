import 'package:material_ui/material_ui.dart';

/// Accent save/submit button used by every create and edit form.
class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    // The spinner keeps the button's accessible name: a loading form must not
    // turn its submit control into an unlabelled animation.
    return MergeSemantics(
      child: Semantics(
        enabled: !loading && onPressed != null,
        child: FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
          onPressed: loading ? null : onPressed,
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: label,
                  ),
                )
              : Text(label),
        ),
      ),
    );
  }
}
