import 'dart:io';

/// Keeps Flutter's generated localization delegates aligned with material_ui.
void main() {
  const path = 'lib/l10n/generated/app_localizations.dart';
  const flutterImport =
      "import 'package:flutter_localizations/flutter_localizations.dart';";
  const materialImport =
      "import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;";
  const flutterDelegates = '''        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,''';
  const materialDelegates = '        ...GlobalMaterialLocalizations.delegates,';

  final file = File(path);
  final source = file.readAsStringSync();

  // Already normalized? Nothing to do.
  if (source.contains(materialImport) &&
      source.contains(materialDelegates) &&
      !source.contains(flutterImport)) {
    return;
  }

  // Must be in the original Flutter format to normalize.
  if (!source.contains(flutterImport) ||
      !source.contains(flutterDelegates)) {
    stderr.writeln('Unexpected generated localization format in $path.');
    exitCode = 1;
    return;
  }

  file.writeAsStringSync(
    source
        .replaceFirst(flutterImport, materialImport)
        .replaceFirst(flutterDelegates, materialDelegates),
  );
}
