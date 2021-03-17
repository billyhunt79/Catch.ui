import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_app/model.dart';
import 'package:flutter_app/widgets/buttontextfield.dart';
import 'package:flutter_app/widgets/cwtchlabel.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/opaque.dart';
import 'package:flutter_app/settings.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../main.dart';

/// Peer Settings View Provides  way to Configure .
class PeerSettingsView extends StatefulWidget {
  @override
  _PeerSettingsViewState createState() => _PeerSettingsViewState();
}

class _PeerSettingsViewState extends State<PeerSettingsView> {
  @override
  void dispose() {
    super.dispose();
  }

  final ctrlrNick = TextEditingController(text: "");

  @override
  void initState() {
    super.initState();
    final nickname = Provider.of<ContactInfoState>(context, listen: false).nickname;
    if (nickname.isNotEmpty) {
      ctrlrNick.text = nickname;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Provider.of<ContactInfoState>(context).onion),
      ),
      body: _buildSettingsList(),
    );
  }

  Widget _buildSettingsList() {
    return Consumer<Settings>(builder: (context, settings, child) {
      return LayoutBuilder(builder: (BuildContext context, BoxConstraints viewportConstraints) {
        return Scrollbar(
            isAlwaysShown: true,
            child: SingleChildScrollView(
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: viewportConstraints.maxHeight,
                    ),
                    child: Container(
                        margin: EdgeInsets.all(30),
                        padding: EdgeInsets.all(20),
                        child: Column(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          // Address Copy Button
                          Column(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SizedBox(
                              height: 20,
                            ),
                            CwtchLabel(label: AppLocalizations.of(context).addressLabel),
                            SizedBox(
                              height: 20,
                            ),
                            CwtchButtonTextField(
                              controller: TextEditingController(text: Provider.of<ContactInfoState>(context, listen: false).onion),
                              onPressed: _copyOnion,
                              icon: Icon(Icons.copy),
                              tooltip: AppLocalizations.of(context).copyBtn,
                            )
                          ]),
                          // Nickname Save Button
                          Column(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SizedBox(
                              height: 20,
                            ),
                            CwtchLabel(label: AppLocalizations.of(context).displayNameLabel),
                            SizedBox(
                              height: 20,
                            ),
                            CwtchButtonTextField(
                              controller: ctrlrNick,
                              readonly: false,
                              onPressed: () {
                                var profileOnion = Provider.of<ContactInfoState>(context, listen: false).profileOnion;
                                var onion = Provider.of<ContactInfoState>(context, listen: false).onion;
                                Provider.of<ContactInfoState>(context, listen: false).nickname = ctrlrNick.text;
                                final setPeerAttribute = {
                                  "EventType": "SetPeerAttribute",
                                  "Data": {"RemotePeer": onion, "Key": "local.name", "Data": ctrlrNick.text},
                                };
                                final setPeerAttributeJson = jsonEncode(setPeerAttribute);
                                Provider.of<FlwtchState>(context, listen: false).cwtch.SendProfileEvent(profileOnion, setPeerAttributeJson);
                              },
                              icon: Icon(Icons.save),
                              tooltip: AppLocalizations.of(context).saveBtn,
                            )
                          ]),
                          Column(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SizedBox(
                              height: 20,
                            ),
                            CwtchLabel(label: AppLocalizations.of(context).conversationSettings),
                            SizedBox(
                              height: 20,
                            ),
                            SwitchListTile(
                              title: Text(AppLocalizations.of(context).blockBtn, style: TextStyle(color: settings.current().mainTextColor())),
                              value: Provider.of<ContactInfoState>(context).isBlocked,
                              onChanged: (bool blocked) {
                                // Save local blocked status
                                Provider.of<ContactInfoState>(context, listen: false).isBlocked = blocked;

                                // Save New peer authorization
                                var profileOnion = Provider.of<ContactInfoState>(context, listen: false).profileOnion;

                                var onion = Provider.of<ContactInfoState>(context, listen: false).onion;
                                Provider.of<ContactInfoState>(context, listen: false).nickname = ctrlrNick.text;

                                if (blocked) {
                                  final setPeerAttribute = {
                                    "EventType": "UpdatePeerAuthorization",
                                    "Data": {"RemotePeer": onion, "Authorization": "blocked"},
                                  };
                                  final setPeerAttributeJson = jsonEncode(setPeerAttribute);
                                  Provider.of<FlwtchState>(context, listen: false).cwtch.SendProfileEvent(profileOnion, setPeerAttributeJson);
                                } else {
                                  final setPeerAttribute = {
                                    "EventType": "UpdatePeerAuthorization",
                                    "Data": {"RemotePeer": onion, "Authorization": "authorized"},
                                  };
                                  final setPeerAttributeJson = jsonEncode(setPeerAttribute);
                                  Provider.of<FlwtchState>(context, listen: false).cwtch.SendProfileEvent(profileOnion, setPeerAttributeJson);
                                }
                              },
                              secondary: Icon(Icons.block, color: settings.current().mainTextColor()),
                            ),
                            ListTile(
                                title: Text(AppLocalizations.of(context).savePeerHistory, style: TextStyle(color: settings.current().mainTextColor())),
                                subtitle: Text(AppLocalizations.of(context).savePeerHistoryDescription),
                                leading: Icon(Icons.history_sharp, color: settings.current().mainTextColor()),
                                trailing: DropdownButton(
                                    value: Provider.of<ContactInfoState>(context).savePeerHistory == "DefaultDeleteHistory"
                                        ? AppLocalizations.of(context).dontSavePeerHistory
                                        : (Provider.of<ContactInfoState>(context).savePeerHistory == "SaveHistory"
                                            ? AppLocalizations.of(context).savePeerHistory
                                            : AppLocalizations.of(context).dontSavePeerHistory),
                                    onChanged: (newValue) {
                                      setState(() {
                                        // Set whether or not to dave the Contact History...
                                        var profileOnion = Provider.of<ContactInfoState>(context, listen: false).profileOnion;
                                        var onion = Provider.of<ContactInfoState>(context, listen: false).onion;
                                        const SaveHistoryKey = "SavePeerHistory";

                                        if (newValue == AppLocalizations.of(context).savePeerHistory) {
                                          Provider.of<ContactInfoState>(context, listen: false).savePeerHistory = "SaveHistory";
                                          final setPeerAttribute = {
                                            "EventType": "SetPeerAttribute",
                                            "Data": {"RemotePeer": onion, "Key": SaveHistoryKey, "Data": "SaveHistory"},
                                          };
                                          final setPeerAttributeJson = jsonEncode(setPeerAttribute);
                                          Provider.of<FlwtchState>(context, listen: false).cwtch.SendProfileEvent(profileOnion, setPeerAttributeJson);
                                        } else {
                                          Provider.of<ContactInfoState>(context, listen: false).savePeerHistory = "DeleteHistoryConfirmed";
                                          final setPeerAttribute = {
                                            "EventType": "SetPeerAttribute",
                                            "Data": {"RemotePeer": onion, "Key": SaveHistoryKey, "Data": "DeleteHistoryConfirmed"},
                                          };

                                          final setPeerAttributeJson = jsonEncode(setPeerAttribute);
                                          Provider.of<FlwtchState>(context, listen: false).cwtch.SendProfileEvent(profileOnion, setPeerAttributeJson);
                                        }
                                      });
                                    },
                                    items: [AppLocalizations.of(context).savePeerHistory, AppLocalizations.of(context).dontSavePeerHistory].map<DropdownMenuItem<String>>((String value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text(value),
                                      );
                                    }).toList())),
                          ]),
                        ])))));
      });
    });
  }

  void _copyOnion() {
    Clipboard.setData(new ClipboardData(text: Provider.of<ContactInfoState>(context, listen: false).onion));
    final snackBar = SnackBar(content: Text(AppLocalizations.of(context).copiedClipboardNotification));
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
