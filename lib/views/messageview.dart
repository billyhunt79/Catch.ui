
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/cwtch/cwtch.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import '../opaque.dart';
import '../widgets/messagelist.dart';

class MessageView extends StatefulWidget {
  const MessageView({Key key, this.profile, this.conversationHandle}) : super(key: key);
  final ProfileInfoState profile;
  final String conversationHandle;

  @override
  _MessageViewState createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  final ctrlrCompose = TextEditingController();

  @override
  void dispose() {
    ctrlrCompose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold (
      appBar: AppBar(
        title: Text(widget.conversationHandle),
        actions: [
          IconButton(icon: Icon(Icons.chat), onPressed: _pushConvoSettings),
          IconButton(icon: Icon(Icons.list), onPressed: _pushConvoSettings),
          IconButton(icon: Icon(Icons.push_pin), onPressed: _pushConvoSettings),
          IconButton(icon: Icon(Icons.settings), onPressed: _pushConvoSettings),
        ],
      ),
        body: MessageList(profile: widget.profile, conversationHandle: widget.conversationHandle),
      bottomSheet: _buildComposeBox(),
    );
  }

  void _pushConvoSettings(){}

  void _sendMessage() {
    ChatMessage cm = new ChatMessage(o: 1, d: ctrlrCompose.value.text);
    //todo: merge: Provider.of<FlwtchState>(context).cwtch.SendMessage(widget.profile.onion, widget.conversationHandle, jsonEncode(cm));
    ctrlrCompose.clear();
  }

  Widget _buildComposeBox() {
    return Container (
      color: Opaque.current().backgroundMainColor(),
      height: 100,
      child: Row(
        children: <Widget>[
          Expanded (
            child:TextField(controller:ctrlrCompose)
          ),
          SizedBox(
            width: 100,
          height: 80,
          child: Column(
            children: <Widget>[
              ElevatedButton(
                child: Icon(Icons.send, color: Opaque.current().mainTextColor()),
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(Opaque.current().defaultButtonColor()),
                ), onPressed: _sendMessage,
              ),
              Row (
                children: <Widget>[
                  SizedBox(width:45, child:ElevatedButton(
                    child: Icon(Icons.emoji_emotions_outlined, color: Opaque.current().mainTextColor())
                  )),
                  SizedBox(width:45, child:ElevatedButton(
                    child: Icon(Icons.attach_file, color: Opaque.current().mainTextColor())
                  )),
                ]
              )
            ]
          ),
          ),
        ],
      ),
    );
  }
}
