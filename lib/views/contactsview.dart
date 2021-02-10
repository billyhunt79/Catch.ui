import 'dart:collection';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../opaque.dart';
import 'addcontactview.dart';
import 'messageview.dart';
import '../model.dart';

class ContactsView extends StatefulWidget {
  const ContactsView({Key key}) : super(key: key);

  @override
  _ContactsViewState createState() => _ContactsViewState();
}

class _ContactsViewState extends State<ContactsView> {
  _ContactsViewState();
  // Map<String, ContactModel> _contacts = new HashMap<String, ContactModel>();

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //
  //   Provider.of<ContactListState>(context).onions.forEach((contact) {
  //     _contacts.putIfAbsent(contact.onion, () => ContactModel(contact);
  //   });
    // .cwtch.GetContacts(widget.profile.onion).then((jsonContacts) {
    //   print("got contact: $jsonContacts");
    //   setState(() {
    //     List<dynamic> contacts = jsonDecode(jsonContacts);
    //     contacts.forEach((onion) {
    //       _contacts.putIfAbsent(onion['onion'], () => ContactModel(onion: onion['onion'], nickname: onion['name'], status: onion['status']));
    //     });
    //   });
    // });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Provider.of<ProfileInfoState>(context).nickname ?? Provider.of<ProfileInfoState>(context).onion ?? '' + '\'s contacts'),
        actions: [
          IconButton(icon: Icon(Icons.copy), onPressed: _copyOnion,),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pushAddContact,
        tooltip: 'New Contact',
        child: const Icon(Icons.person_add_sharp),
      ),
      body: _buildContactList(),
    );
  }

  Widget _buildContactList() {
    return StreamBuilder<String>(
      stream: Provider.of<FlwtchState>(context).appStatus.contactEvents(),
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        final tiles = Provider.of<ContactListState>(context).onions.map(
              (ContactInfoState contact) {
            return ListTile(
              leading: SizedBox(
                width: 60,
                height: 60,
                child: ClipOval(
                  child: SizedBox(width:60, height:60, child:Container(color:Colors.white, width: 60, height: 60, child: Image(image: AssetImage("assets/profiles/001-centaur.png"), width:50,height:50,))),
                  //child: SizedBox(width:60, height:60, child:Container(color:Colors.white, width: 60, height: 60, child: Image(image: AssetImage(contact.imagePath), width:50,height:50,))),
                ),
              ),
              trailing: contact.isInvitation != null && contact.isInvitation ? Column(children:<Widget>[Icon(Icons.favorite, color: Opaque.current().mainTextColor()),Icon(Icons.delete, color: Opaque.current().mainTextColor())]) : Text("99+"),//(nb: Icons.create is a pencil and we use it for "edit", not create)
              title: Text(
                contact.nickname,
                style: Provider.of<FlwtchState>(context).biggerFont,
              ),
              subtitle: Text(contact.status),
              onTap: () {
                setState(() {
                  var flwtch = Provider.of<FlwtchState>(context, listen:false);
                  flwtch.setState(() => flwtch.selectedConversation = contact.onion);

                  // case 2/3 handled by Double/TripleColumnView respectively
                  if (flwtch.columns.length == 1) _pushMessageView(contact.onion);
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
        builder: (BuildContext builderContext) {
          return MultiProvider(
              providers: [ChangeNotifierProvider<ProfileInfoState>(create: (_) => Provider.of<ProfileInfoState>(context)),],
              child: MessageView(conversationHandle: handle),
          );
        },
      ),
    );
  }

  void _pushAddContact() {
    Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) {
            return Provider (
              create: (_) => Provider.of<FlwtchState>(context),
              child: AddContactView(),
            );
          },
        )
    );
  }

  void _copyOnion() {
    final snackBar = SnackBar(content: Text('NYI:( Copied profile address to clipboard'));//todo
    // Find the Scaffold in the widget tree and use it to show a SnackBar.
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
