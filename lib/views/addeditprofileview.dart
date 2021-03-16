import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_app/model.dart';
import 'package:flutter_app/widgets/buttontextfield.dart';
import 'package:flutter_app/widgets/cwtchlabel.dart';
import 'package:flutter_app/widgets/passwordfield.dart';
import 'package:flutter_app/widgets/textfield.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../main.dart';
import '../opaque.dart';
import '../settings.dart';

class AddEditProfileView extends StatefulWidget {
  const AddEditProfileView({Key key}) : super(key: key);

  @override
  _AddEditProfileViewState createState() => _AddEditProfileViewState();
}

class _AddEditProfileViewState extends State<AddEditProfileView> {
  final _formKey = GlobalKey<FormState>();

  final ctrlrNick = TextEditingController(text: "");
  final ctrlrOldPass = TextEditingController(text: "");
  final ctrlrPass = TextEditingController(text: "");
  final ctrlrPass2 = TextEditingController(text: "");
  final ctrlrOnion = TextEditingController(text: "");
  bool usePassword;
  bool deleted;

  @override
  void initState() {
    super.initState();
    usePassword = true;
  }

  @override
  Widget build(BuildContext context) {
    final nickname = Provider.of<ProfileInfoState>(context).nickname;
    if (nickname.isNotEmpty) {
      ctrlrNick.text = nickname;
    }
    ctrlrOnion.text = Provider.of<ProfileInfoState>(context).onion;
    return Scaffold(
      appBar: AppBar(
        title: Text(Provider.of<ProfileInfoState>(context).onion.isEmpty
            ? AppLocalizations.of(context).addProfileTitle
            : AppLocalizations.of(context).editProfileTitle),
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
    return Consumer<Settings>(builder: (context, theme, child) {
      return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints viewportConstraints) {
        return Scrollbar(
            isAlwaysShown: true,
            child: SingleChildScrollView(
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: viewportConstraints.maxHeight,
                    ),
                    child: Form(
                        key: _formKey,
                        child: Container(
                            margin: EdgeInsets.all(30),
                            padding: EdgeInsets.all(20),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Visibility(
                                      visible:
                                          Provider.of<ProfileInfoState>(context)
                                              .onion
                                              .isNotEmpty,
                                      child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            SizedBox(
                                              width: 120,
                                              height: 120,
                                              child: ClipOval(
                                                child: SizedBox(
                                                    width: 120,
                                                    height: 120,
                                                    child: Container(
                                                        color: Colors.white,
                                                        width: 120,
                                                        height: 120,
                                                        child: Image(
                                                          image: AssetImage("assets/" +
                                                              Provider.of<ProfileInfoState>(
                                                                      context)
                                                                  .imagePath),
                                                          width: 100,
                                                          height: 100,
                                                        ))),
                                              ),
                                            )
                                          ])),
                                  Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CwtchLabel(
                                            label: AppLocalizations.of(context)
                                                .displayNameLabel),
                                        SizedBox(
                                          height: 20,
                                        ),
                                        CwtchTextField(
                                          controller: ctrlrNick,
                                          labelText:
                                              AppLocalizations.of(context)
                                                  .yourDisplayName,
                                          validator: (value) {
                                            if (value.isEmpty) {
                                              return "Please enter a display name";
                                            }
                                            return null;
                                          },
                                        ),
                                      ]),
                                  Visibility(
                                      visible:
                                          Provider.of<ProfileInfoState>(context)
                                              .onion
                                              .isNotEmpty,
                                      child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(
                                              height: 20,
                                            ),
                                            CwtchLabel(
                                                label:
                                                    AppLocalizations.of(context)
                                                        .addressLabel),
                                            SizedBox(
                                              height: 20,
                                            ),
                                            CwtchButtonTextField(
                                              controller: ctrlrOnion,
                                              onPressed: _copyOnion,
                                              icon: Icon(Icons.copy),
                                              tooltip:
                                                  AppLocalizations.of(context)
                                                      .copyBtn,
                                            )
                                          ])),
                                  // We only allow setting password types on profile creation
                                  Visibility(
                                      visible:
                                          Provider.of<ProfileInfoState>(context)
                                              .onion
                                              .isEmpty,
                                      child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            Radio(
                                              value: false,
                                              groupValue: usePassword,
                                              onChanged: _handleSwitchPassword,
                                            ),
                                            Text(
                                              AppLocalizations.of(context)
                                                  .radioNoPassword,
                                              style: TextStyle(
                                                  color: theme
                                                      .current()
                                                      .mainTextColor()),
                                            ),
                                            Radio(
                                              value: true,
                                              groupValue: usePassword,
                                              onChanged: _handleSwitchPassword,
                                            ),
                                            Text(
                                              AppLocalizations.of(context)
                                                  .radioUsePassword,
                                              style: TextStyle(
                                                  color: theme
                                                      .current()
                                                      .mainTextColor()),
                                            ),
                                          ])),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  Visibility(
                                    visible: usePassword,
                                    child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Visibility(
                                              visible:
                                                  Provider.of<ProfileInfoState>(
                                                          context,
                                                          listen: false)
                                                      .onion
                                                      .isNotEmpty,
                                              child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CwtchLabel(
                                                        label: AppLocalizations
                                                                .of(context)
                                                            .currentPasswordLabel),
                                                    SizedBox(
                                                      height: 20,
                                                    ),
                                                    CwtchPasswordField(
                                                      controller: ctrlrOldPass,
                                                      validator: (value) {
                                                        // Password field can be empty when just updating the profile, not on creation
                                                        if (Provider.of<ProfileInfoState>(
                                                                    context,
                                                                    listen:
                                                                        false)
                                                                .onion
                                                                .isEmpty &&
                                                            value.isEmpty &&
                                                            usePassword) {
                                                          return AppLocalizations
                                                                  .of(context)
                                                              .passwordErrorEmpty;
                                                        }
                                                        return null;
                                                      },
                                                    ),
                                                    SizedBox(
                                                      height: 20,
                                                    ),
                                                  ])),
                                          CwtchLabel(
                                              label:
                                                  AppLocalizations.of(context)
                                                      .password1Label),
                                          SizedBox(
                                            height: 20,
                                          ),
                                          CwtchPasswordField(
                                            controller: ctrlrPass,
                                            validator: (value) {
                                              // Password field can be empty when just updating the profile, not on creation
                                              if (Provider.of<ProfileInfoState>(
                                                          context,
                                                          listen: false)
                                                      .onion
                                                      .isEmpty &&
                                                  value.isEmpty &&
                                                  usePassword) {
                                                return AppLocalizations.of(
                                                        context)
                                                    .passwordErrorEmpty;
                                              }
                                              if (value !=
                                                  ctrlrPass2.value.text) {
                                                return AppLocalizations.of(
                                                        context)
                                                    .passwordErrorMatch;
                                              }
                                              return null;
                                            },
                                          ),
                                          SizedBox(
                                            height: 20,
                                          ),
                                          CwtchLabel(
                                              label:
                                                  AppLocalizations.of(context)
                                                      .password2Label),
                                          SizedBox(
                                            height: 20,
                                          ),
                                          CwtchPasswordField(
                                              controller: ctrlrPass2,
                                              validator: (value) {
                                                // Password field can be empty when just updating the profile, not on creation
                                                if (Provider.of<ProfileInfoState>(
                                                            context,
                                                            listen: false)
                                                        .onion
                                                        .isEmpty &&
                                                    value.isEmpty &&
                                                    usePassword) {
                                                  return AppLocalizations.of(
                                                          context)
                                                      .passwordErrorEmpty;
                                                }
                                                if (value !=
                                                    ctrlrPass.value.text) {
                                                  return AppLocalizations.of(
                                                          context)
                                                      .passwordErrorMatch;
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
                                    style: ElevatedButton.styleFrom(
                                        primary: theme
                                            .current()
                                            .defaultButtonColor()),
                                    child: Text(
                                        Provider.of<ProfileInfoState>(context)
                                                .onion
                                                .isEmpty
                                            ? AppLocalizations.of(context)
                                                .addNewProfileBtn
                                            : AppLocalizations.of(context)
                                                .saveProfileBtn),
                                  ),
                                  Visibility(
                                      visible: Provider.of<ProfileInfoState>(
                                              context,
                                              listen: false)
                                          .onion
                                          .isNotEmpty,
                                      child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            SizedBox(
                                              height: 20,
                                            ),
                                            Tooltip(message:  AppLocalizations.of(context).enterCurrentPasswordForDelete, child:
                                            ElevatedButton.icon(
                                              onPressed: checkCurrentPassword() ? null : () {
                                                showAlertDialog(context);
                                              },
                                              style: ElevatedButton.styleFrom(
                                                  primary: theme
                                                      .current()
                                                      .defaultButtonColor()),
                                              icon: Icon(Icons.delete_forever),

                                              label: Text(
                                                  AppLocalizations.of(context)
                                                      .deleteBtn),
                                            ))
                                          ]))
                                ]))))));
      });
    });
  }

  void _copyOnion() {
    Clipboard.setData(new ClipboardData(
        text: Provider.of<ProfileInfoState>(context, listen: false).onion));
    // TODO Toast
  }

  void _createPressed() {
    // This will run all the validations in the form including
    // checking that display name is not empty, and an actual check that the passwords
    // match (and are provided if the user has requested an encrypted profile).
    if (_formKey.currentState.validate()) {
      if (Provider.of<ProfileInfoState>(context, listen: false).onion.isEmpty) {
        if (usePassword == true) {
          Provider.of<FlwtchState>(context, listen: false)
              .cwtch
              .CreateProfile(ctrlrNick.value.text, ctrlrPass.value.text);
          Navigator.of(context).pop();
        } else {
          Provider.of<FlwtchState>(context, listen: false)
              .cwtch
              .CreateProfile(ctrlrNick.value.text, "be gay do crime");
          Navigator.of(context).pop();
        }
      } else {
        // Profile Editing
        if (ctrlrPass.value.text.isEmpty) {
          // Don't update password, only update name
          final event = {
            "EventType": "SetAttribute",
            "Data": {"Key": "public.name", "Data": ctrlrNick.value.text}
          };
          final json = jsonEncode(event);

          Provider.of<FlwtchState>(context, listen: false)
              .cwtch
              .SendProfileEvent(
                  Provider.of<ProfileInfoState>(context, listen: false).onion,
                  json);
          Navigator.of(context).pop();
        } else {
          // At this points passwords have been validated to be the same and not empty
          // Update both password and name, even if name hasn't been changed...
          final updateNameEvent = {
            "EventType": "SetAttribute",
            "Data": {"Key": "public.name", "Data": ctrlrNick.value.text}
          };
          final updateNameEventJson = jsonEncode(updateNameEvent);

          Provider.of<FlwtchState>(context, listen: false)
              .cwtch
              .SendProfileEvent(
                  Provider.of<ProfileInfoState>(context, listen: false).onion,
                  updateNameEventJson);

          final updatePasswordEvent = {
            "EventType": "ChangePassword",
            "Data": {
              "Password": ctrlrOldPass.text,
              "NewPassword": ctrlrPass.text
            }
          };
          final updatePasswordEventJson = jsonEncode(updatePasswordEvent);

          Provider.of<FlwtchState>(context, listen: false)
              .cwtch
              .SendProfileEvent(
                  Provider.of<ProfileInfoState>(context, listen: false).onion,
                  updatePasswordEventJson);

          Navigator.of(context).pop();
        }
      }
    }
  }

  // TODO Stub - wire this into a libCwtch call.
  bool checkCurrentPassword() {
    return ctrlrOldPass.value.text.isEmpty;
  }

}

showAlertDialog(BuildContext context) {
  // set up the buttons
  Widget cancelButton = TextButton(
    child: Text("Cancel"),
    style: ButtonStyle(
        backgroundColor:
            MaterialStateProperty.all(Opaque.current().defaultButtonColor()),
        foregroundColor: MaterialStateProperty.all(
            Opaque.current().defaultButtonTextColor()),
        overlayColor: MaterialStateProperty.all(
            Opaque.current().defaultButtonActiveColor()),
        padding: MaterialStateProperty.all(EdgeInsets.all(20))),
    onPressed: () {
      Navigator.of(context).pop(); // dismiss dialog
    },
  );
  Widget continueButton = TextButton(
    style: ButtonStyle(
        backgroundColor:
            MaterialStateProperty.all(Opaque.current().defaultButtonColor()),
        foregroundColor: MaterialStateProperty.all(
            Opaque.current().defaultButtonTextColor()),
        overlayColor: MaterialStateProperty.all(
            Opaque.current().defaultButtonActiveColor()),
        padding: MaterialStateProperty.all(EdgeInsets.all(20))),
    child: Text(AppLocalizations.of(context).deleteProfileConfirmBtn),
    onPressed: () {
      // TODO Actually Delete the Peer
      Navigator.of(context).pop(); // dismiss dialog
    },
  );

  // set up the AlertDialog
  AlertDialog alert = AlertDialog(
    title: Text(AppLocalizations.of(context).deleteProfileConfirmBtn),
    actions: [
      cancelButton,
      continueButton,
    ],
  );

  // show the dialog
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return alert;
    },
  );
}

