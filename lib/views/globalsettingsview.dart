import 'package:flutter/material.dart';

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
        Text("Theme"),
        Text("Experiments enabled"),
        Text("Text magnification reference"),
        Text("Acknowledgements"),
        Text("Version: xxx"),
        Text("Built on: xxx"),
      ]
    ));
  }
}
