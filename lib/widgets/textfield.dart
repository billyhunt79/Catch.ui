import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../opaque.dart';
import '../settings.dart';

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
    return Consumer<Settings>(builder: (context, theme, child) {
      return TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        decoration: InputDecoration(
            labelText: widget.labelText,
            labelStyle: TextStyle(
                color: theme.current().mainTextColor(),
                backgroundColor: theme.current().textfieldBackgroundColor()),
            floatingLabelBehavior: FloatingLabelBehavior.never,
            filled: true,
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.0),
                borderSide: BorderSide(
                    color: theme.current().textfieldBorderColor(), width: 3.0)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.0),
                borderSide: BorderSide(
                    color: theme.current().textfieldErrorColor(), width: 3.0)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.0),
                borderSide: BorderSide(
                    color: theme.current().textfieldErrorColor(), width: 3.0)),
            errorStyle: TextStyle(
              color: theme.current().textfieldErrorColor(),
              fontWeight: FontWeight.bold,
            ),
            fillColor: theme.current().textfieldBackgroundColor(),
            contentPadding: EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.0),
                borderSide: BorderSide(
                    color: theme.current().textfieldBorderColor(),
                    width: 3.0))),
        style: TextStyle(
            color: theme.current().mainTextColor(),
            backgroundColor: theme.current().textfieldBackgroundColor()),
      );
    });
  }
}
