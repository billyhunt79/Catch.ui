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
                    image: AssetImage("assets/profiles/001-centaur.png"),
                    width: 50,
                    height: 50,
                  ))),
          //child: SizedBox(width:60, height:60, child:Container(color:Colors.white, width: 60, height: 60, child: Image(image: AssetImage(contact.imagePath), width:50,height:50,))),
        ),
      ),
      trailing: contact.isInvitation != null && contact.isInvitation
          ? Column(children: <Widget>[
              Icon(Icons.favorite, color: Opaque.current().mainTextColor()),
              Icon(Icons.delete, color: Opaque.current().mainTextColor())
            ])
          : Text(
              "99+"), //(nb: Icons.create is a pencil and we use it for "edit", not create)
      title: Text(
        contact.nickname,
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
              ChangeNotifierProvider<ProfileInfoState>(
                  create: (_) => Provider.of<ProfileInfoState>(context)),
            ],
            child: MessageView(conversationHandle: handle),
          );
        },
      ),
    );
  }
}
