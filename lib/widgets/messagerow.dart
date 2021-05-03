import 'package:flutter/material.dart';
import 'package:flutter_app/views/messageview.dart';
import 'package:flutter_app/widgets/profileimage.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import '../settings.dart';
import 'messagebubble.dart';

class MessageRow extends StatefulWidget {
  MessageRow({Key key}): super(key: key);

  @override
  _MessageRowState createState() => _MessageRowState();
}

class _MessageRowState extends State<MessageRow> {
  @override
  Widget build(BuildContext context) {
    var fromMe = Provider.of<MessageState>(context).senderOnion == Provider.of<ProfileInfoState>(context).onion;

    Widget wdgBubble = Flexible(flex: 3, fit: FlexFit.loose, child: MessageBubble());
    Widget wdgIcons = Icon(Icons.delete_forever_outlined, color: Provider.of<Settings>(context).theme.dropShadowColor());
    Widget wdgSpacer = Expanded(child: SizedBox(width: 60, height: 10));
    var widgetRow = <Widget>[];

    if (fromMe) {
      widgetRow = <Widget>[
        wdgSpacer,
        wdgIcons,
        wdgBubble,
      ];
    } else {
      var contact = Provider.of<ContactInfoState>(context);
      Widget wdgPortrait = ProfileImage(
          diameter: 48.0,
          imagePath: contact.imagePath,
          //maskOut: contact.status != "Authenticated",
          border: contact.status == "Authenticated" ? Provider.of<Settings>(context).theme.portraitOnlineBorderColor() : Provider.of<Settings>(context).theme.portraitOfflineBorderColor());

      widgetRow = <Widget>[
        wdgPortrait,
        wdgBubble,
        wdgIcons,
        wdgSpacer,
      ];
    }

    return Padding(padding: EdgeInsets.all(2), child: Row(mainAxisAlignment: fromMe ? MainAxisAlignment.end : MainAxisAlignment.start, children: widgetRow));
  }
}
