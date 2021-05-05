import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model.dart';
import '../settings.dart';
import 'messagerow.dart';

class MessageList extends StatefulWidget {
  @override
  _MessageListState createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  ScrollController ctrlr1 = ScrollController();
  int lastMessageCount = 0;
  double lastMaxScroll = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom(true));
  }

  void _scrollToBottom(bool force) {
    if (ctrlr1.hasClients) {
      if (force || Provider.of<ContactInfoState>(context, listen: false).totalMessages > lastMessageCount) {
        if (ctrlr1.position.pixels == lastMaxScroll) {
          ctrlr1.jumpTo(ctrlr1.position.maxScrollExtent);
          Provider.of<ContactInfoState>(context, listen: false).unreadMessages = 0;
        }

        setState(() {
          lastMessageCount = Provider.of<ContactInfoState>(context, listen: false).totalMessages;
          lastMaxScroll = ctrlr1.position.maxScrollExtent;
        });
      }
    } else {
      //setState(() => null);
    }
  }

  @override
  Widget build(BuildContext outerContext) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom(false));
    return Card(
        child: Scrollbar(
            isAlwaysShown: true,
            controller: ctrlr1,
            child: Container(
              // Only show broken heart is the contact is offline...
              decoration: BoxDecoration(
                  image: Provider.of<ContactInfoState>(outerContext).isOnline()
                      ? null
                      : DecorationImage(
                          fit: BoxFit.contain,
                          image: AssetImage("assets/core/negative_heart_512px.png"),
                          colorFilter: ColorFilter.mode(Provider.of<Settings>(context).theme.mainTextColor(), BlendMode.srcIn))),
              child: ListView.builder(
                controller: ctrlr1,
                itemCount: Provider.of<ContactInfoState>(context).totalMessages,
                itemBuilder: (context, index) {
                  return ChangeNotifierProvider(
                      create: (_) => MessageState(
                            context: context,
                            profileOnion: Provider.of<ProfileInfoState>(outerContext).onion,
                            contactHandle: Provider.of<ContactInfoState>(outerContext).onion,
                            messageIndex: index,
                          ),
                      builder: (bcontext, child) {
                        String idx = Provider.of<ContactInfoState>(outerContext).isGroup == true && Provider.of<MessageState>(bcontext).signature.isEmpty == false
                            ? Provider.of<MessageState>(bcontext).signature
                            : index.toString();
                        return MessageRow(key: Provider.of<ContactInfoState>(bcontext).getMessageKey(idx));
                      });
                },
              ),
            )));
  }
}
