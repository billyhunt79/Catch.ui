import 'package:flutter/material.dart';

class AddContactView extends StatefulWidget {
  @override
  _AddContactViewState createState() => _AddContactViewState();
}

class _AddContactViewState extends State<AddContactView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Contact'),
      ),
      body: _buildForm(),
    );
  }

  Widget _buildForm() {
    return Center(child:Wrap(
      direction: Axis.vertical,
      spacing: 20.0,
      runSpacing: 20.0,
      children: <Widget>[
        Text("display name"),
        Text("peer handle or group invite or server bundle"),
        Text("Create/save"),
      ],
    ));
  }
}
