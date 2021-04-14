import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model.dart';
import 'package:intl/intl.dart';

import '../settings.dart';

class MessageBubble extends StatefulWidget {
  @override
  _MessageBubbleState createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  @override
  Widget build(BuildContext context) {
    var fromMe = Provider.of<MessageState>(context).senderOnion == Provider.of<ProfileInfoState>(context).onion;
    var prettyDate = "";
    var borderRadiousEh = 15.0;

    if (Provider.of<MessageState>(context).timestamp != null) {
      // user-configurable timestamps prolly ideal? #todo
      prettyDate = DateFormat.yMd().add_jm().format(Provider.of<MessageState>(context).timestamp);
    }
    return Container(
      decoration: BoxDecoration(
        color: fromMe ? Provider.of<Settings>(context).theme.messageFromMeBackgroundColor() : Provider.of<Settings>(context).theme.messageFromOtherBackgroundColor(),
        border: Border.all(color: fromMe ? Provider.of<Settings>(context).theme.messageFromMeBackgroundColor() : Provider.of<Settings>(context).theme.messageFromOtherBackgroundColor(), width: 1),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(borderRadiousEh),
          topRight: Radius.circular(borderRadiousEh),
          bottomLeft: fromMe ? Radius.circular(borderRadiousEh) : Radius.zero,
          bottomRight: fromMe ? Radius.zero : Radius.circular(borderRadiousEh),
        ),
      ),
      child: Padding(
          padding: EdgeInsets.all(9.0),
          child: Column(crossAxisAlignment: fromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
            SelectableText(
              Provider.of<MessageState>(context).message,
              style: TextStyle(
                color: fromMe ? Provider.of<Settings>(context).theme.messageFromMeTextColor() : Provider.of<Settings>(context).theme.messageFromOtherTextColor(),
              ),
              textAlign: TextAlign.left,
            ),
            Row(
              children: [
                Text(prettyDate,
                    style: TextStyle(
                      fontSize: 9.0,
                      color: fromMe ? Provider.of<Settings>(context).theme.messageFromMeTextColor() : Provider.of<Settings>(context).theme.messageFromOtherTextColor(),
                    ),
                    textAlign: fromMe ? TextAlign.right : TextAlign.left),
                Provider.of<MessageState>(context).ackd
                    ? Icon(Icons.check_circle_outline, color: Provider.of<Settings>(context).theme.messageFromMeTextColor(), size: 12)
                    : Icon(Icons.hourglass_bottom_outlined, color: Provider.of<Settings>(context).theme.messageFromMeTextColor(), size: 12)
              ],
            )
          ])),
    );
  }
}
