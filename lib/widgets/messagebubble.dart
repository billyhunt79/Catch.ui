import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model.dart';
import '../opaque.dart';

class MessageBubble extends StatefulWidget {
  @override
  _MessageBubbleState createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(5.0),
      child: Container(
        decoration: BoxDecoration(
          color: Opaque.current().messageFromOtherBackgroundColor(),
          border: Border.all(color: Opaque.current().messageFromOtherBackgroundColor(), width: 1),
          borderRadius: BorderRadius.all(
            Radius.circular(15.0),
          ),
        ),
        child: ListTile(
          title: SelectableText(
            Provider.of<MessageState>(context).message,
            textAlign: TextAlign.left,
          ),
          subtitle: Row(
            children: [
              Text(Provider.of<MessageState>(context).timestamp),
              Provider.of<MessageState>(context).ackd
                  ? Icon(Icons.check_circle_outline, color: Opaque.current().mainTextColor())
                  : Icon(Icons.hourglass_bottom_outlined, color: Opaque.current().mainTextColor())
            ],
          ),
        ),
      ),
    );
  }
}
