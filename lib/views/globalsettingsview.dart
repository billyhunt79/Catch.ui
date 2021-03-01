import 'package:flutter/material.dart';
import 'package:flutter_app/opaque.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class GlobalSettingsView extends StatefulWidget {
  @override
  _GlobalSettingsViewState createState() => _GlobalSettingsViewState();
}

class _GlobalSettingsViewState extends State<GlobalSettingsView> {
  final myController = TextEditingController();

  @override
  void dispose() {
    myController.dispose();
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
    return Consumer<OpaqueTheme>(
        builder: (context, theme, child) {
          return Center(child: Column(
              children: [
                Text(AppLocalizations.of(context).settingLanguage),
                TextField(
                  controller: myController,
                  onChanged: (text) {
                    print("First text field: $text");
                  },
                ),
                Text(AppLocalizations.of(context).settingInterfaceZoom),
                SwitchListTile(
                  title: Text('Theme',
                      style: TextStyle(color: theme.current().mainTextColor())),
                  value: theme.current() == Opaque.light,
                  onChanged: (bool value) {
                    if (value) {
                      theme.setLight();
                    } else {
                      theme.setDark();
                    }
                  },
                  secondary: Icon(Icons.lightbulb_outline,
                      color: theme.current().mainTextColor()),
                ),
                Text(AppLocalizations.of(context).experimentsEnabled),
                Text("Text magnification reference"),//dev
                Text("Acknowledgements"),//todo
                Text(AppLocalizations.of(context).version),
                Text(AppLocalizations.of(context).builddate),
              ]
          ));
        }
    );
  }
}
