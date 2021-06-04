import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../model.dart';
import '../settings.dart';
import 'messagerow.dart';

class MessageList extends StatefulWidget {
  @override
  _MessageListState createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  ScrollController ctrlr1 = ScrollController();

  @override
  Widget build(BuildContext outerContext) {
    return RepaintBoundary(
        child: Container(
            child: Column(children: [
      Visibility(
          visible: Provider.of<ContactInfoState>(context).isOnline() == false || Provider.of<ContactInfoState>(context).savePeerHistory != "SaveHistory",
          child: Container(
            padding: EdgeInsets.all(5.0),
            color: Provider.of<Settings>(context).theme.defaultButtonActiveColor(),
            child: Provider.of<ContactInfoState>(context).isOnline() == false
                ? Text(Provider.of<ContactInfoState>(context).isGroup ? AppLocalizations.of(context)!.serverConnectivityDisconnected : AppLocalizations.of(context)!.peerOfflineMessage)
                : (Provider.of<ContactInfoState>(context).savePeerHistory != "SaveHistory" ? Text(AppLocalizations.of(context)!.chatHistoryDefault) : Text("")),
          )),
      Expanded(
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
                    itemCount: Provider.of<ContactInfoState>(outerContext).totalMessages,
                    reverse: true,
                    itemBuilder: (itemBuilderContext, index) {
                      var trueIndex = Provider.of<ContactInfoState>(outerContext).totalMessages - index - 1;
                      return ChangeNotifierProvider(
                          key: ValueKey(trueIndex),
                          create: (x) => MessageState(
                                context: itemBuilderContext,
                                profileOnion: Provider.of<ProfileInfoState>(outerContext, listen: false).onion,
                                // We don't want to listen for updates to the contact handle...
                                contactHandle: Provider.of<ContactInfoState>(x, listen: false).onion,
                                messageIndex: trueIndex,
                              ),
                          builder: (bcontext, child) {
                            String idx = Provider.of<ContactInfoState>(outerContext).isGroup == true && Provider.of<MessageState>(bcontext).signature.isEmpty == false
                                ? Provider.of<MessageState>(bcontext).signature
                                : trueIndex.toString();
                            return RepaintBoundary(child: MessageRow(key: Provider.of<ContactInfoState>(bcontext).getMessageKey(idx)));
                          });
                    },
                  ))))
    ])));
  }
}
