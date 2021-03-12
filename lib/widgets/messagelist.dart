import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import 'messagebubble.dart';

class MessageList extends StatefulWidget {
  final ProfileInfoState profile;
  final String conversationHandle;

  const MessageList({Key key, this.profile, this.conversationHandle})
      : super(key: key);

  @override
  _MessageListState createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  int conversationNumMessages = 0;
  Timer timer;

  @override
  Widget build(BuildContext context) {
    _updateMessageCount(context);
    if (timer == null) {
      timer = Timer.periodic(Duration(seconds: 1), (Timer t) {
        _updateMessageCount(context);
      });
    }

    return ProxyProvider0(
        update: (_, __) => MessageCounter(conversationNumMessages),
        child: ListView.builder(
          itemCount: conversationNumMessages,
          itemBuilder: (context, index) {
            return MessageBubble(
              profile: Provider.of<ProfileInfoState>(context),
              contactOnion: widget.conversationHandle,
              messageIndex: index,
            );
          },
        ));
  }

  Future _updateMessageCount(BuildContext context) async {
    if (!mounted) {
      if (timer != null && timer.isActive) timer.cancel();
      return;
    }

    Provider.of<FlwtchState>(context, listen: false)
        .cwtch
        .NumMessages(
            Provider.of<ProfileInfoState>(context, listen: false).onion,
            widget.conversationHandle)
        .then((n) {
      if (n != conversationNumMessages)
        setState(() => conversationNumMessages = n);
    });
  }
}

class MessageCounter {
  MessageCounter(this.x);
  int x = 0;
}
