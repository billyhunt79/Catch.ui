import 'package:flutter/material.dart';
import 'package:flutter_app/widgets/cwtchlabel.dart';
import 'package:flutter_app/widgets/passwordfield.dart';
import 'package:flutter_app/widgets/textfield.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../main.dart';
import '../opaque.dart';

class AddEditProfileView extends StatefulWidget {
  const AddEditProfileView({Key key, this.profileOnion}) : super(key: key);
  final String profileOnion;

  @override
  _AddEditProfileViewState createState() => _AddEditProfileViewState();
}

class _AddEditProfileViewState extends State<AddEditProfileView> {
  final _formKey = GlobalKey<FormState>();

  final ctrlrNick = TextEditingController();
  final ctrlrPass = TextEditingController(text: "");
  final ctrlrPass2 = TextEditingController(text: "");
  TextEditingController ctrlrOnion;
  bool usePassword;

  @override
  void initState() {
    super.initState();
    usePassword = true;
    ctrlrOnion = TextEditingController(text: widget.profileOnion);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profileOnion == "" ? AppLocalizations.of(context).addProfileTitle : AppLocalizations.of(context).editProfileTitle),
      ),
      body: _buildForm(),
    );
  }

  void _handleSwitchPassword(bool value) {
    setState(() {
      usePassword = value;
    });
  }

  //  A few implementation notes
  // We use Visibility to hide optional structures when they are not requested.
  // We used SizedBox for inter-widget height padding in columns, otherwise elements can render a little too close together.
  Widget _buildForm() {
    return Consumer<OpaqueTheme>(builder: (context, theme, child) {
      return Form(
          key: _formKey,
          child: Container(
              margin: EdgeInsets.all(30),
              padding: EdgeInsets.all(20),
              child: Column(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CwtchLabel(label: AppLocalizations.of(context).displayNameLabel),
                  SizedBox(
                    height: 20,
                  ),
                  CwtchTextField(
                    controller: ctrlrNick,
                    labelText: AppLocalizations.of(context).yourDisplayName,
                    validator: (value) {
                      if (value.isEmpty) {
                        return "Please enter a display name";
                      }
                      return null;
                    },
                  ),
                ]),
                Visibility(visible: widget.profileOnion != "", child: Text(AppLocalizations.of(context).addressLabel)),
                Visibility(visible: widget.profileOnion != "", child: TextField(controller: ctrlrOnion)),
                SizedBox(
                  height: 20,
                ),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
                  Radio(
                    value: false,
                    groupValue: usePassword,
                    onChanged: _handleSwitchPassword,
                  ),
                  Text(AppLocalizations.of(context).radioNoPassword, style: TextStyle(color: theme.current().mainTextColor()),),
                  Radio(
                    value: true,
                    groupValue: usePassword,
                    onChanged: _handleSwitchPassword,
                  ),
                  Text(AppLocalizations.of(context).radioUsePassword, style: TextStyle(color: theme.current().mainTextColor()),),
                ]),
                SizedBox(
                  height: 20,
                ),
                Visibility(
                  visible: usePassword,
                  child: Column(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start ,children: <Widget>[
                    CwtchLabel(label: AppLocalizations.of(context).password1Label),
                    SizedBox(
                      height: 20,
                    ),
                    CwtchPasswordField(
                      controller: ctrlrPass,
                      validator: (value) {
                        if (value.isEmpty && usePassword) {
                          return AppLocalizations.of(context).passwordErrorEmpty;
                        }
                        if (value != ctrlrPass2.value.text) {
                          return AppLocalizations.of(context).passwordErrorMatch;
                        }
                        return null;
                      },
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    CwtchLabel(label: AppLocalizations.of(context).password2Label),
                    SizedBox(
                      height: 20,
                    ),
                    CwtchPasswordField(
                        controller: ctrlrPass2,
                        validator: (value) {
                          if (value.isEmpty && usePassword) {
                            return AppLocalizations.of(context).passwordErrorEmpty;
                          }
                          if (value != ctrlrPass.value.text) {
                            return AppLocalizations.of(context).passwordErrorMatch;
                          }
                          return null;
                        }),
                  ]),
                ),
                SizedBox(
                  height: 20,
                ),
                ElevatedButton(
                  onPressed: _createPressed,
                  style: ElevatedButton.styleFrom(primary: theme.current().defaultButtonColor()),
                  child: Text(widget.profileOnion == "" ? AppLocalizations.of(context).addNewProfileBtn : AppLocalizations.of(context).saveProfileBtn),
                )
              ])));
    });
  }

  void _createPressed() {
    // This will run all the validations in the form including
    // checking that display name is not empty, and an actual check that the passwords
    // match (and are provided if the user has requested an encrypted profile).
    if (_formKey.currentState.validate()) {
      if (usePassword == true) {
        Provider
            .of<FlwtchState>(context, listen: false)
            .cwtch
             .CreateProfile(ctrlrNick.value.text, ctrlrPass.value.text);
         Navigator.of(context).pop();
      } else {
        Provider
            .of<FlwtchState>(context, listen: false)
            .cwtch
            .CreateProfile(ctrlrNick.value.text, "be gay do crime");
        Navigator.of(context).pop();
      }
    }
  }
}
