import 'dart:convert';
import 'dart:io';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/opaque.dart';
import 'package:flutter_app/settings.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../main.dart';

class GlobalSettingsView extends StatefulWidget {
  @override
  _GlobalSettingsViewState createState() => _GlobalSettingsViewState();
}

class _GlobalSettingsViewState extends State<GlobalSettingsView> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).cwtchSettingsTitle),
      ),
      body: _buildSettingsList(),
    );
  }

  Widget _buildSettingsList() {
    return Consumer<Settings>(builder: (context, theme, child) {
      return Center(
          child: Column(children: [
        ListTile(
            title: Text(AppLocalizations.of(context).settingLanguage,
                style: TextStyle(color: theme.current().mainTextColor())),
            leading:
                Icon(Icons.language, color: theme.current().mainTextColor()),
            trailing: DropdownButton(
                value: Provider.of<Settings>(context).locale.languageCode,
                onChanged: (String newValue) {
                  setState(() {
                    var settings =
                        Provider.of<Settings>(context, listen: false);
                    settings.switchLocale(Locale(newValue, ''));
                    saveSettings(context);
                  });
                },
                items: AppLocalizations.supportedLocales
                    .map<DropdownMenuItem<String>>((Locale value) {
                  return DropdownMenuItem<String>(
                    value: value.languageCode,
                    child: Text(getLanguageFull(context, value.languageCode)),
                  );
                }).toList())),
        SwitchListTile(
          title: Text(AppLocalizations.of(context).settingTheme,
              style: TextStyle(color: theme.current().mainTextColor())),
          value: theme.current() == Opaque.light,
          onChanged: (bool value) {
            if (value) {
              theme.setLight();
            } else {
              theme.setDark();
            }

            // Save Settings...
            saveSettings(context);
          },
          secondary: Icon(Icons.lightbulb_outline,
              color: theme.current().mainTextColor()),
        ),
        AboutListTile(
          icon: Icon(Icons.info, color: theme.current().mainTextColor()),
          applicationIcon: Padding(
              padding: EdgeInsets.all(20),
              child: Image(
                image: AssetImage("assets/knott.png"),
                width: 128,
                height: 128,
              )),
          applicationName: "Cwtch (Flutter UI)",
          applicationVersion: AppLocalizations.of(context).version.replaceAll(
              "%1",
              constructVersionString(
                  Provider.of<Settings>(context).packageInfo)),
          applicationLegalese: '\u{a9} 2021 Open Privacy Research Society',
        ),
      ]));
    });
  }
}

String constructVersionString(PackageInfo pinfo) {
  if (pinfo == null) {
    return "";
  }
  return pinfo.version + "." + pinfo.buildNumber;
}

String getLanguageFull(context, String languageCode) {
  if (languageCode == "en") {
    return AppLocalizations.of(context).localeEn;
  }
  if (languageCode == "es") {
    return AppLocalizations.of(context).localeEs;
  }
  if (languageCode == "fr") {
    return AppLocalizations.of(context).localeFr;
  }
  if (languageCode == "pt") {
    return AppLocalizations.of(context).localePt;
  }
  if (languageCode == "de") {
    return AppLocalizations.of(context).localeDe;
  }
  if (languageCode == "it") {
    return AppLocalizations.of(context).localeIt;
  }
  return languageCode;
}

saveSettings(context) {
  var settings = Provider.of<Settings>(context, listen: false);
  final updateSettingsEvent = {
    "EventType": "UpdateGlobalSettings",
    "Data": {"Data": jsonEncode(settings.asJson())},
  };
  final updateSettingsEventJson = jsonEncode(updateSettingsEvent);
  Provider.of<FlwtchState>(context, listen: false)
      .cwtch
      .SendAppEvent(updateSettingsEventJson);
}
