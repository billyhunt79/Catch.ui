import 'package:flutter/material.dart';
import 'package:flutter_app/settings.dart';
import 'package:provider/provider.dart';
import '../opaque.dart';

// Provides a styled Text Field for use in Form Widgets.
// Callers must provide a text controller, label helper text and a validator.
class CwtchButtonTextField extends StatefulWidget {
  CwtchButtonTextField(
      {this.controller, this.onPressed, this.icon, this.tooltip});
  final TextEditingController controller;
  final Function onPressed;
  final Icon icon;
  final String tooltip;

  @override
  _CwtchButtonTextFieldState createState() => _CwtchButtonTextFieldState();
}

class _CwtchButtonTextFieldState extends State<CwtchButtonTextField> {
  @override
  Widget build(BuildContext context) {
    return Consumer<Settings>(builder: (context, theme, child) {
      return TextField(
        controller: widget.controller,
        readOnly: true,
        decoration: InputDecoration(
            suffixIcon: IconButton(
              onPressed: widget.onPressed,
              icon: widget.icon,
              tooltip: widget.tooltip,
              enableFeedback: true,
              color: theme.current().mainTextColor(),
              highlightColor: theme.current().defaultButtonColor(),
              focusColor: theme.current().defaultButtonActiveColor(),
              splashColor: theme.current().defaultButtonActiveColor(),
            ),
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
