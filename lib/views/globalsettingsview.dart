import 'package:flutter/material.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/opaque.dart';
import 'package:provider/provider.dart';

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
        title: Text('Cwtch Settings'),
      ),
      body: _buildSettingsList(),
    );
  }

  Widget _buildSettingsList() {
    return Consumer<OpaqueTheme>(
        builder: (context, theme, child) {
          return Center(child: Column(
              children: [
                Text("Language"),
                TextField(
                  controller: myController,
                  onChanged: (text) {
                    print("First text field: $text");
                  },
                ),
                Text("Zoom"),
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
                Text("Experiments enabled"),
                Text("Text magnification reference"),
                Text("Acknowledgements"),
                Text("Version: xxx"),
                Text("Built on: xxx"),
              ]
          ));
        }
    );
  }
}
