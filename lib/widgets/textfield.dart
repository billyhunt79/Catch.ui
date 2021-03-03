import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../opaque.dart';


// Provides a styled Text Field for use in Form Widgets.
// Callers must provide a text controller, label helper text and a validator.
class CwtchTextField extends StatefulWidget {
  CwtchTextField({this.controller, this.labelText, this.validator});
  final TextEditingController controller;
  final String labelText;
  final FormFieldValidator validator;

  @override
  _CwtchTextFieldState createState() => _CwtchTextFieldState();
}

class _CwtchTextFieldState extends State<CwtchTextField> {
  @override
  Widget build(BuildContext context) {
    return Consumer<OpaqueTheme> (
        builder: (context, theme, child) {
          return TextFormField(
            controller: widget.controller,
            validator: widget.validator,
            decoration: InputDecoration(
                labelText: widget.labelText,
                labelStyle: TextStyle(color: theme.current().mainTextColor(), backgroundColor: theme.current().textfieldBackgroundColor()),
                filled: true,
                fillColor: theme.current().textfieldBackgroundColor(),
                border: OutlineInputBorder(borderSide: BorderSide(color: theme.current().textfieldBorderColor()),  borderRadius: BorderRadius.circular(15))),
            style: TextStyle(color: theme.current().mainTextColor(), backgroundColor: theme.current().textfieldBackgroundColor()),
          );
    });
  }
}
