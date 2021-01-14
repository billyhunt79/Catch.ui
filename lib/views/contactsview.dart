import 'dart:collection';
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/cwtch/cwtch.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'messageview.dart';
import '../model.dart';

class ContactsView extends StatefulWidget {
  const ContactsView({Key key, this.cwtch, this.profileOnion}) : super(key: key);
  final Cwtch cwtch;
  final String profileOnion;

  @override
  _ContactsViewState createState() => _ContactsViewState(cwtch);
}

class _ContactsViewState extends State<ContactsView> {
  final Cwtch cwtch;
  Map<String, ContactModel> _contacts = new HashMap<String, ContactModel>();

  _ContactsViewState(this.cwtch);

  @override
  initState() {
    cwtch.GetContacts(widget.profileOnion).then((jsonContacts) {
      print("got contact: $jsonContacts");
      setState(() {
        List<dynamic> contacts = jsonDecode(jsonContacts);
        contacts.forEach((onion) {
          _contacts.putIfAbsent(onion['onion'], () => ContactModel(onion: onion['onion'], nickname: onion['name'], status: onion['status']));
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Contacts for ' + widget.profileOnion),
      ),
      body: _buildContactList(),
    );
  }


  Widget _buildContactList() {
    return StreamBuilder<String>(
      stream: Provider.of<FlwtchState>(context).appStatus.contactEvents(),
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        final tiles = _contacts.values.map(
              (ContactModel contact) {
            return ListTile(
              title: Text(
                contact.nickname,
                style: Provider.of<FlwtchState>(context).biggerFont,
              ),
              subtitle: Text(contact.status),
              onTap: () {
                setState(() {
                  _pushMessageView(contact.onion);
                });
              },
            );
          },
        );

        final divided = ListTile.divideTiles(
          context: context,
          tiles: tiles,
        ).toList();

        return ListView(children: divided);
      },
    );
  }

  void _pushMessageView(String handle) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return Provider(
              create: (_) => Provider.of<FlwtchState>(context),
              child: Scaffold(
            appBar: AppBar(
              title: Text('Convo: ' + widget.profileOnion),
            ),
            body: MessageView(profileOnion: widget.profileOnion, conversationHandle: handle, cwtch: cwtch),
          ));
        },
      ),
    );
  }

}
