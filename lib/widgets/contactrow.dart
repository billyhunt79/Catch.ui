import 'package:flutter/material.dart';
import 'package:flutter_app/views/messageview.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import '../opaque.dart';

class ContactRow extends StatefulWidget {
  @override
  _ContactRowState createState() => _ContactRowState();
}

class _ContactRowState extends State<ContactRow> {
  @override
  Widget build(BuildContext context) {
    var contact = Provider.of<ContactInfoState>(context);
    return ListTile(
      leading: SizedBox(
        width: 60,
        height: 60,
        child: ClipOval(
          child: SizedBox(
              width: 60,
              height: 60,
              child: Container(
                  color: Colors.white,
                  width: 60,
                  height: 60,
                  child: Image(
                    image: AssetImage("assets/" + contact.imagePath),
                    width: 50,
                    height: 50,
                  ))),
        ),
      ),
      trailing: contact.isInvitation != null && contact.isInvitation
          ? Wrap(direction: Axis.vertical, children: <Widget>[
            IconButton(padding: EdgeInsets.zero, iconSize: 16, icon: Icon(Icons.favorite, color: Opaque.current().mainTextColor()), onPressed: _btnApprove,),
            IconButton(padding: EdgeInsets.zero, iconSize: 16, icon: Icon(Icons.delete, color: Opaque.current().mainTextColor()), onPressed: _btnReject,)])
          : Text(contact.unreadMessages.toString()), //(nb: Icons.create is a pencil and we use it for "edit", not create)
      title: Text(
        contact.nickname,//(contact.isInvitation ? "invite " : "non-invite ") + (contact.isBlocked ? "blokt" : "nonblokt"),//
        style: Provider.of<FlwtchState>(context).biggerFont,
      ),
      subtitle: Text(contact.status),
      onTap: () {
        setState(() {
          var flwtch = Provider.of<FlwtchState>(context, listen: false);
          flwtch.setState(() => flwtch.selectedConversation = contact.onion);

          // case 2/3 handled by Double/TripleColumnView respectively
          if (flwtch.columns.length == 1) _pushMessageView(contact.onion);
        });
      },
    );
  }

  void _pushMessageView(String handle) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext builderContext) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: Provider.of<ProfileInfoState>(context)),
              ChangeNotifierProvider.value(value: Provider.of<ContactInfoState>(context)),
            ],
            child: MessageView(),
          );
        },
      ),
    );
  }

  void _btnApprove() {
    Provider.of<FlwtchState>(context, listen: false).cwtch.AcceptContact(
        Provider.of<ContactInfoState>(context, listen: false).profileOnion,
        Provider.of<ContactInfoState>(context, listen: false).onion);
  }

  void _btnReject() {
    Provider.of<FlwtchState>(context, listen: false).cwtch.BlockContact(
        Provider.of<ContactInfoState>(context, listen: false).profileOnion,
        Provider.of<ContactInfoState>(context, listen: false).onion);
  }
}
