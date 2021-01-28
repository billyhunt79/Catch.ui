import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';

class AddEditProfileView extends StatefulWidget {
  const AddEditProfileView({Key key, this.profileOnion}): super(key: key);
  final String profileOnion;

  @override
  _AddEditProfileViewState createState() => _AddEditProfileViewState();
}

class _AddEditProfileViewState extends State<AddEditProfileView> {
  final ctrlrNick = TextEditingController();
  final ctrlrPass = TextEditingController(text:"be gay do crime");
  TextEditingController ctrlrOnion;

  @override
  void initState() {
    super.initState();
    ctrlrOnion = TextEditingController(text:widget.profileOnion);
  }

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
        SizedBox(width:200, height: 60, child: TextField(controller: ctrlrNick,)),
        widget.profileOnion == "" ? SizedBox(width:1,height:1,) : Text("Cwtch Address"),
        widget.profileOnion == "" ? SizedBox(width:1,height:1,) : SizedBox(width:200,height:60,child:TextField(controller: ctrlrOnion)),
        Text("Password/unencrypted"),
        Text("Password"),
        SizedBox(width:200, height: 60, child: TextField(controller: ctrlrPass,)),
        Text("Confirm"),
        ElevatedButton(onPressed: _createPressed, child: Text("do the thing"),),
      ],
    ));
  }

  void _createPressed() {
    Provider.of<FlwtchState>(context, listen: false).cwtch.CreateProfile(ctrlrNick.value.text, ctrlrPass.value.text);
    Navigator.of(context).pop();
  }
}
