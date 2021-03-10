import 'package:flutter/material.dart';
import 'package:flutter_app/widgets/contactrow.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'addcontactview.dart';
import '../model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
        title: Text("%1's contacts".replaceAll(
            "%1",
            Provider.of<ProfileInfoState>(context).nickname ??
                Provider.of<ProfileInfoState>(context).onion ??
                '')), //todo
        actions: [
          IconButton(
            icon: Icon(Icons.copy),
            onPressed: _copyOnion,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pushAddContact,
        tooltip: AppLocalizations.of(context).newConnectionPaneTitle,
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
            return ChangeNotifierProvider<ContactInfoState>(
              create: (context) => contact,
              builder: (context, child) => ContactRow(),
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

  void _pushAddContact() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return Provider(
          create: (_) => Provider.of<FlwtchState>(context),
          child: AddContactView(),
        );
      },
    ));
  }

  void _copyOnion() {
    final snackBar = SnackBar(
        content: Text(
            AppLocalizations.of(context).copiedClipboardNotification)); //todo
    // Find the Scaffold in the widget tree and use it to show a SnackBar.
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
