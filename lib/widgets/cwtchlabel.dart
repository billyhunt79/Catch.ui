import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../opaque.dart';

// Provides a styled Label
// Callers must provide a label text
// TODO: Integrate this with a settings "zoom" / accessibility setting
class CwtchLabel extends StatefulWidget {
  CwtchLabel({ this.label});
  final String label;

  @override
  _CwtchLabelState createState() => _CwtchLabelState();
}

class _CwtchLabelState extends State<CwtchLabel> {


  @override
  Widget build(BuildContext context) {
    return Consumer<OpaqueTheme> (
        builder: (context, theme, child) {
          return Text(
            widget.label,
            style: TextStyle(fontSize: 20, color: theme.current().mainTextColor()),
          );
        });
  }
}
