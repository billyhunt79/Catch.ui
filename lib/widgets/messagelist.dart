import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model.dart';
import 'messagebubble.dart';

class MessageList extends StatefulWidget {
  @override
  _MessageListState createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  @override
  Widget build(BuildContext outerContext) {
    return ListView.builder(
      itemCount: Provider.of<ContactInfoState>(context).totalMessages,
      itemBuilder: (context, index) {
        return MessageBubble(
          profile: Provider.of<ProfileInfoState>(outerContext),
          contactOnion: Provider.of<ContactInfoState>(outerContext).onion,
          messageIndex: index,
        );
      },
    );
  }
}
