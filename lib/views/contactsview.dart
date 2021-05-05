import 'package:flutter/material.dart';
import 'package:flutter_app/widgets/contactrow.dart';
import 'package:flutter_app/widgets/profileimage.dart';
import 'package:provider/provider.dart';
import '../settings.dart';
import 'addcontactview.dart';
import '../model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ContactsView extends StatefulWidget {
  const ContactsView({Key key}) : super(key: key);

  @override
  _ContactsViewState createState() => _ContactsViewState();
}

class _ContactsViewState extends State<ContactsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          ProfileImage(
            imagePath: Provider.of<ProfileInfoState>(context).imagePath,
            diameter: 42,
            border: Provider.of<Settings>(context).theme.portraitOnlineBorderColor(),
          ),
          SizedBox(
            width: 10,
          ),
          Expanded(
              child: Text(
            "%1 » %2".replaceAll("%1", Provider.of<ProfileInfoState>(context).nickname ?? Provider.of<ProfileInfoState>(context).onion ?? '').replaceAll("%2", "Contacts"),
            overflow: TextOverflow.ellipsis,
          )), //todo
        ]),
        actions: [
          IconButton(
            icon: Icon(Icons.copy),
            onPressed: _copyOnion,
          ),
          IconButton(
            icon: Icon(Icons.bug_report),
            onPressed: _debugFakeMessage,
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pushAddContact,
        tooltip: AppLocalizations.of(context).tooltipAddContact,
        child: const Icon(Icons.person_add_sharp),
      ),
      body: _buildContactList(),
    );
  }

  Widget _buildContactList() {
    final tiles = Provider.of<ContactListState>(context).contacts.map((ContactInfoState contact) {
      return ChangeNotifierProvider<ContactInfoState>.value(value: contact, child: ContactRow());
    });
    final divided = ListTile.divideTiles(
      context: context,
      tiles: tiles,
    ).toList();
    return ListView(children: divided);
  }

  void _pushAddContact() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext bcontext) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: Provider.of<ProfileInfoState>(context)),
          ],
          child: AddContactView(),
        );
      },
    ));
  }

  void _copyOnion() {
    final snackBar = SnackBar(content: Text(AppLocalizations.of(context).copiedClipboardNotification)); //todo
    // Find the Scaffold in the widget tree and use it to show a SnackBar.
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  void _debugFakeMessage() {
    Provider.of<ProfileInfoState>(context, listen: false).contactList.getContact("44pknjvf4ju46nbuyn5getuayb6dj6z6zoppl56syn7pmscptoahlaid").unreadMessages++;
  }
}
