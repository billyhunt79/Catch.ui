import 'dart:collection';
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'messageview.dart';
import '../model.dart';

class ContactsView extends StatefulWidget {
  const ContactsView({Key key, this.flwtch, this.profileOnion}) : super(key: key);
  final GlobalKey<FlwtchState> flwtch;
  final String profileOnion;

  @override
  _ContactsViewState createState() => _ContactsViewState();
}

class _ContactsViewState extends State<ContactsView> {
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
    var getContactsC = Provider.of<FlwtchState>(context).library.lookup<NativeFunction<get_json_blob_string_function>>("GetContacts");
    // ignore: non_constant_identifier_names
    final GetContacts = getContactsC.asFunction<GetJsonBlobStringFn>();

    return StreamBuilder<String>(
      stream: Provider.of<FlwtchState>(context).appStatus.contactEvents(),
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        Pointer<Utf8> jsonContactBytes = GetContacts(Utf8.toUtf8(widget.profileOnion), widget.profileOnion.length);
        String jsonContacts = Utf8.fromUtf8(jsonContactBytes);
        print(jsonContacts);
        List<dynamic> contacts = jsonDecode(jsonContacts);

        Map<String, ContactModel> _contacts = new HashMap<String, ContactModel>();
        contacts.forEach((onion) {
          _contacts.putIfAbsent(onion['onion'], () => ContactModel(onion: onion['onion'], nickname: onion['name'], status: onion['status']));
        });

        //  Map<String, ContactModel> _contacts = _profiles[currentlySelectedProfile].contacts;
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
            body: MessageView(profileOnion: widget.profileOnion, conversationHandle: handle),
          ));
        },
      ),
    );
  }

}
