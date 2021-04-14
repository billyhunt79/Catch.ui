import 'package:flutter/material.dart';
import 'package:flutter_app/views/messageview.dart';
import 'package:flutter_app/widgets/profileimage.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import '../opaque.dart';
import '../settings.dart';
import 'messagebubble.dart';

class MessageRow extends StatefulWidget {
  @override
  _MessageRowState createState() => _MessageRowState();
}

class _MessageRowState extends State<MessageRow> {
  @override
  Widget build(BuildContext context) {
    var fromMe = Provider.of<MessageState>(context).senderOnion == Provider.of<ProfileInfoState>(context).onion;

    Widget wdgBubble = MessageBubble();
    Widget wdgIcons = Icon(Icons.delete_forever_outlined, color: Opaque.current().dropShadowColor());
    Widget wdgSpacer = Expanded(child:SizedBox(width: 60, height: 10));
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
          maskOut: contact.status != "Authenticated",
          border: contact.status == "Authenticated" ? Provider.of<Settings>(context).theme.portraitOnlineBorderColor() : Provider.of<Settings>(context).theme.portraitOfflineBorderColor()
      );

      widgetRow = <Widget>[
        wdgPortrait,
        wdgBubble,
        wdgIcons,
        wdgSpacer,
      ];
    }

    return Padding(padding: EdgeInsets.all(2), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: widgetRow));
  }

  void _pushMessageView(String handle) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext builderContext) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: Provider.of<ProfileInfoState>(context)),
              ChangeNotifierProvider.value(value: Provider.of<ProfileInfoState>(context).contactList.getContact(handle)),
            ],
            child: MessageView(),
          );
        },
      ),
    );
  }

  void _btnApprove() {
    Provider.of<FlwtchState>(context, listen: false)
        .cwtch
        .AcceptContact(Provider.of<ContactInfoState>(context, listen: false).profileOnion, Provider.of<ContactInfoState>(context, listen: false).onion);
  }

  void _btnReject() {
    Provider.of<FlwtchState>(context, listen: false)
        .cwtch
        .BlockContact(Provider.of<ContactInfoState>(context, listen: false).profileOnion, Provider.of<ContactInfoState>(context, listen: false).onion);
  }
}
