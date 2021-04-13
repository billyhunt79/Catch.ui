import 'package:flutter/material.dart';
import 'package:flutter_app/views/messageview.dart';
import 'package:flutter_app/widgets/profileimage.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import '../opaque.dart';
import '../settings.dart';

class ContactRow extends StatefulWidget {
  @override
  _ContactRowState createState() => _ContactRowState();
}

class _ContactRowState extends State<ContactRow> {
  @override
  Widget build(BuildContext context) {
    var contact = Provider.of<ContactInfoState>(context);
    return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Padding(
              padding: const EdgeInsets.all(2.0), //border size
              child: ProfileImage(
                  badgeCount: contact.unreadMessages,
                  badgeColor: Provider.of<Settings>(context).theme.portraitContactBadgeColor(),
                  badgeTextColor: Provider.of<Settings>(context).theme.portraitContactBadgeTextColor(),
                  diameter: 64.0,
                  imagePath: contact.imagePath,
                  maskOut: contact.status != "Authenticated",
                  border: contact.status == "Authenticated" ? Provider.of<Settings>(context).theme.portraitOnlineBorderColor() : Provider.of<Settings>(context).theme.portraitOfflineBorderColor()),
            ),
            Expanded(
                child: Column(
              children: [
                Text(
                  contact.nickname, //(contact.isInvitation ? "invite " : "non-invite ") + (contact.isBlocked ? "blokt" : "nonblokt"),//
                  style: Provider.of<FlwtchState>(context).biggerFont,
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
                Text(contact.status),
              ],
            )),
            Padding(
              padding: const EdgeInsets.all(5.0),
              child: contact.isInvitation != null && contact.isInvitation
                  ? Wrap(direction: Axis.vertical, children: <Widget>[
                      IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 16,
                        icon: Icon(Icons.favorite, color: Opaque.current().mainTextColor()),
                        onPressed: _btnApprove,
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 16,
                        icon: Icon(Icons.delete, color: Opaque.current().mainTextColor()),
                        onPressed: _btnReject,
                      )
                    ])
                  : (contact.isBlocked != null && contact.isBlocked
                      ? IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: 16,
                          icon: Icon(Icons.block, color: Opaque.current().mainTextColor()),
                          onPressed: () {},
                        )
                      : Text(contact.unreadMessages.toString())),
            ),
          ]),
          onTap: () {
            setState(() {
              var flwtch = Provider.of<FlwtchState>(context, listen: false);
              flwtch.setState(() => flwtch.selectedConversation = contact.onion);
              // case 2/3 handled by Double/TripleColumnView respectively
              if (flwtch.columns.length == 1) _pushMessageView(contact.onion);
            });
          },
        ));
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
