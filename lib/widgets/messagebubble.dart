import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../model.dart';
import '../opaque.dart';

class MessageBubble extends StatefulWidget {
  MessageBubble({Key key, this.profile, this.contactOnion, this.messageIndex});
  final ProfileInfoState profile;
  final String contactOnion;
  final int messageIndex;

  @override
  _MessageBubbleState createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  String d = "", ts = "";
  bool ack = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    print("requesting message " + widget.messageIndex.toString());
    Provider.of<FlwtchState>(context)
        .cwtch
        .GetMessage(
            widget.profile.onion, widget.contactOnion, widget.messageIndex)
        .then((jsonMessage) {
      print("got message: " +
          widget.messageIndex.toString() +
          ": " +
          jsonMessage);
      dynamic messageWrapper = jsonDecode(jsonMessage);
      dynamic message = jsonDecode(messageWrapper['Message']);
      setState(() {
        d = message['d'];
        ts = messageWrapper['Timestamp'];
        ack = messageWrapper['Acknowledged'];
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(5.0),
      child: Container(
        decoration: BoxDecoration(
          color: Opaque.current().messageFromOtherBackgroundColor(),
          border: Border.all(
              color: Opaque.current().messageFromOtherBackgroundColor(),
              width: 1),
          borderRadius: BorderRadius.all(
            Radius.circular(15.0),
          ),
        ),
        child: ListTile(
          title: Text(
            d,
            textAlign: TextAlign.left,
          ),
          subtitle: Row(
            children: [
              Text("" + widget.messageIndex.toString()),
              ack
                  ? Icon(Icons.check_circle_outline,
                      color: Opaque.current().mainTextColor())
                  : Icon(Icons.hourglass_bottom_outlined,
                      color: Opaque.current().mainTextColor())
            ],
          ),
        ),
      ),
    );
  }
}
