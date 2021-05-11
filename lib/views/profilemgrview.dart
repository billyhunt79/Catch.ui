import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/settings.dart';
import 'package:flutter_app/views/torstatusview.dart';
import 'package:flutter_app/widgets/passwordfield.dart';
import 'package:flutter_app/widgets/tor_icon.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_app/widgets/profilerow.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../model.dart';
import 'addeditprofileview.dart';
import 'globalsettingsview.dart';

class ProfileMgrView extends StatefulWidget {
  ProfileMgrView();

  @override
  _ProfileMgrViewState createState() => _ProfileMgrViewState();
}

class _ProfileMgrViewState extends State<ProfileMgrView> {
  final ctrlrPassword = TextEditingController();

  @override
  void dispose() {
    ctrlrPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Prevents Android back button from closing the app on the profile manager screen
    // (which would shutdown connections and all kinds of other expensive to generate things)
    // TODO pop up a dialogue regarding closing the app?
    return new WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
          backgroundColor: Provider.of<Settings>(context).theme.backgroundMainColor(),
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).titleManageProfiles),
            actions: [
              IconButton(icon: TorIcon(), onPressed: _pushTorStatus),
              IconButton(icon: Icon(Icons.bug_report_outlined), onPressed: _setLoggingLevelDebug),
              IconButton(
                icon: Icon(Icons.lock_open),
                tooltip: AppLocalizations.of(context).tooltipUnlockProfiles,
                onPressed: _modalUnlockProfiles,
              ),
              IconButton(icon: Icon(Icons.settings), tooltip: AppLocalizations.of(context).tooltipOpenSettings, onPressed: _pushGlobalSettings),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _pushAddEditProfile,
            tooltip: AppLocalizations.of(context).addNewProfileBtn,
            child: Icon(
              Icons.add,
              semanticLabel: AppLocalizations.of(context).addNewProfileBtn,
            ),
          ),
          body: _buildProfileManager(), //_buildSuggestions(),
        ));
  }

  void _setLoggingLevelDebug() {
    final setLoggingLevel = {
      "EventType": "SetLoggingLevel",
      "Data": {"Debug": "true"},
    };
    final setLoggingLevelJson = jsonEncode(setLoggingLevel);
    Provider.of<FlwtchState>(context, listen: false).cwtch.SendAppEvent(setLoggingLevelJson);
  }

  void _pushGlobalSettings() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return Provider(
          create: (_) => Provider.of<FlwtchState>(context, listen: false),
          child: GlobalSettingsView(),
        );
      },
    ));
  }

  void _pushTorStatus() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return MultiProvider(
          providers: [Provider.value(value: Provider.of<FlwtchState>(context))],
          child: TorStatusView(),
        );
      },
    ));
  }

  void _pushAddEditProfile({onion: ""}) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider<ProfileInfoState>(
              create: (_) => ProfileInfoState(onion: onion),
            ),
          ],
          builder: (context, widget) => AddEditProfileView(key: Key('addprofile')),
        );
      },
    ));
  }

  void _modalUnlockProfiles() {
    showModalBottomSheet<void>(
        context: context,
        builder: (BuildContext context) {
          return Container(
              height: 200, // bespoke value courtesy of the [TextField] docs
              child: Center(
                child: Padding(
                    padding: EdgeInsets.all(10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(AppLocalizations.of(context).enterProfilePassword),
                        SizedBox(
                          height: 20,
                        ),
                        CwtchPasswordField(
                          controller: ctrlrPassword,
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        ElevatedButton(
                          child: Text(AppLocalizations.of(context).unlock, semanticsLabel: AppLocalizations.of(context).unlock),
                          onPressed: () {
                            Provider.of<FlwtchState>(context, listen: false).cwtch.LoadProfiles(ctrlrPassword.value.text);
                            ctrlrPassword.text = "";
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    )),
              ));
        });
  }

  Widget _buildProfileManager() {
    final tiles = Provider.of<ProfileListState>(context).profiles.map(
      (ProfileInfoState profile) {
        return ChangeNotifierProvider<ProfileInfoState>.value(
          value: profile,
          builder: (context, child) => ProfileRow(),
        );
      },
    );

    final divided = ListTile.divideTiles(
      context: context,
      tiles: tiles,
    ).toList();

    return ListView(children: divided);
  }
}
