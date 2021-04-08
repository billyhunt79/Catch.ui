import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../model.dart';
import 'messagebubble.dart';

class MessageList extends StatefulWidget {
  @override
  _MessageListState createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  ScrollController ctrlr1 = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom(true));
  }

  void _scrollToBottom(bool force) {
    if (force || ctrlr1.position.pixels >= ctrlr1.position.maxScrollExtent - 3) {
      ctrlr1.jumpTo(ctrlr1.position.maxScrollExtent);
    }
  }

  @override
  Widget build(BuildContext outerContext) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom(false));
    return ListView.builder(
      controller: ctrlr1,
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
