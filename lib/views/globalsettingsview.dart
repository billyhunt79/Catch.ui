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
    return Center(child:Column(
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
          title: const Text('Theme'),
          value: Provider.of<OpaqueTheme>(context).current() == Opaque.light,
          onChanged: (bool value) {
              if (value) {
                Provider.of<OpaqueTheme>(context, listen: false).setLight();
              } else {
                Provider.of<OpaqueTheme>(context, listen: false).setDark();
              }
          },
          secondary: const Icon(Icons.lightbulb_outline),
        ),
        Text("Experiments enabled"),
        Text("Text magnification reference"),
        Text("Acknowledgements"),
        Text("Version: xxx"),
        Text("Built on: xxx"),
      ]
    ));
  }
}
