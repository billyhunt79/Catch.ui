import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/cwtch/cwtch.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';

class MessageView extends StatefulWidget {
  const MessageView({Key key, this.flwtch, this.profileOnion, this.conversationHandle, this.cwtch}) : super(key: key);
  final GlobalKey<FlwtchState> flwtch;
  final String profileOnion;
  final String conversationHandle;
  final Cwtch cwtch;

  @override
  _MessageViewState createState() => _MessageViewState(cwtch);
}

class _MessageViewState extends State<MessageView> {
  _MessageViewState(this.cwtch);
  final Cwtch cwtch;
  int conversationNumMessages = 0;
  Timer timer;
  List<MessageModel> messages;

  @override
  initState() {
    messages = [];
  }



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
        return ListTile(
            title: Text(messages[index].Message),
            subtitle: Row(
              children: [Text(messages[index].Timestamp), messages[index].Acknowledged ? Icon(Icons.check_circle_outline) : Icon(Icons.hourglass_bottom_outlined)],
            ));
      },
    ));
  }

  Future _updateMessageCount(BuildContext context) async {
    if (!mounted) {
      if (timer != null && timer.isActive) timer.cancel();
      return;
    }
    cwtch.NumMessages(widget.profileOnion,  widget.conversationHandle).then((numMessages) {
      // don't update/setState -> force redraw if no need to
      if (conversationNumMessages != numMessages) {
        setState(() {
          conversationNumMessages = numMessages;
        });
        cwtch.GetMessages(widget.profileOnion,  widget.conversationHandle, 0, numMessages-1).then((messagesJson) {
          List<dynamic> messages = jsonDecode(messagesJson);
          List<MessageModel> newMessages = [];
          messages.forEach((messageWrapper) {
            dynamic message = jsonDecode(messageWrapper['Message']);
            MessageModel messageModel = new MessageModel();
            messageModel.Acknowledged = messageWrapper['Acknowledged'];
            messageModel.Timestamp = messageWrapper['Timestamp'];
            messageModel.Message = message['d'];

            newMessages.add(messageModel);
          });
          setState(() {
            messages = newMessages;
          });
        });
      }
    });
  }
}

class MessageCounter {
  MessageCounter(this.x);
  int x = 0;
}