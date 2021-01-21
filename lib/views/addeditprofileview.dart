import 'package:flutter/material.dart';

class AddEditProfileView extends StatefulWidget {
  const AddEditProfileView({Key key, this.profileOnion}): super(key: key);
  final String profileOnion;

  @override
  _AddEditProfileViewState createState() => _AddEditProfileViewState();
}

class _AddEditProfileViewState extends State<AddEditProfileView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text((widget.profileOnion == "" ? 'Add' : 'Edit') + ' Profile'),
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
        Text("Display name"),
        Text("Password/unencrypted"),
        Text("Password"),
        Text("Confirm"),
        Text("Create/save"),
      ],
    ));
  }
}
