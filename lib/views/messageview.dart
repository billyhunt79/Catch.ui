import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';

class MessageView extends StatefulWidget {
  const MessageView({Key key, this.flwtch, this.profileOnion, this.conversationHandle}) : super(key: key);
  final GlobalKey<FlwtchState> flwtch;
  final String profileOnion;
  final String conversationHandle;

  @override
  _MessageViewState createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  int conversationNumMessages = 0;
  Timer timer;

  @override
  Widget build(BuildContext context) {
    return _buildMessageView(context);
  }

  Widget _buildMessageView(BuildContext context) {
    _updateMessageCount(context);
    if (timer == null) {
      timer = Timer.periodic(Duration(seconds: 1), (Timer t) {
        print("tick");
        _updateMessageCount(context);
      });
    }

    return ProxyProvider0(
        update: (_, __) => MessageCounter(conversationNumMessages),
        child: ListView.builder(
      itemCount: conversationNumMessages,
      itemBuilder: (context, index) {
        String jsonMessage = Provider.of<FlwtchState>(context).cwtch.GetMessage(widget.profileOnion, widget.conversationHandle, index);
        //print(jsonMessage);
        dynamic messageWrapper = jsonDecode(jsonMessage);
        dynamic message = jsonDecode(messageWrapper['Message']);

        return ListTile(
            title: Text(message['d']),
            subtitle: Row(
              children: [Text(messageWrapper['Timestamp']), messageWrapper['Acknowledged'] ? Icon(Icons.check_circle_outline) : Icon(Icons.hourglass_bottom_outlined)],
            ));
      },
    ));
  }

  Future _updateMessageCount(BuildContext context) async {
    if (!mounted) {
      if (timer != null && timer.isActive) timer.cancel();
      return;
    }
    setState(() {
      conversationNumMessages = Provider.of<FlwtchState>(context).cwtch.NumMessages(widget.profileOnion,  widget.conversationHandle);
    });
  }
}

class MessageCounter {
  MessageCounter(this.x);
  int x = 0;
}