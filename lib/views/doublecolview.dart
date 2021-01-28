import 'package:flutter/material.dart';
import 'package:flutter_app/views/profilemgrview.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

import '../main.dart';
import 'contactsview.dart';
import 'messageview.dart';

class DoubleColumnView extends StatefulWidget {
  @override
  _DoubleColumnViewState createState() => _DoubleColumnViewState();
}

class _DoubleColumnViewState extends State<DoubleColumnView> {
  @override
  Widget build(BuildContext context) {
    var flwtch = Provider.of<FlwtchState>(context);
    return Flex(
        direction: Axis.horizontal,
        children: <Widget>[
          Flexible(
            flex: flwtch.columns[0],
            child: ContactsView(profile: flwtch.selectedProfile),
          ),
          Flexible(
            flex: flwtch.columns[1],
            child: flwtch.selectedConversation == "" ? Center(child:Text("pick a contact")) : Container(child:MessageView(profile:flwtch.selectedProfile, conversationHandle:flwtch.selectedConversation)),
          ),
        ],
    );
  }
}
