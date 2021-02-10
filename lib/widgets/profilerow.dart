import 'package:flutter/material.dart';
import 'package:flutter_app/views/addeditprofileview.dart';
import 'package:flutter_app/views/contactsview.dart';
import 'package:flutter_app/views/doublecolview.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import '../opaque.dart';

class ProfileRow extends StatefulWidget {
  final ProfileInfoState profile;
  ProfileRow(this.profile);

  @override
  _ProfileRowState createState() => _ProfileRowState();
}

class _ProfileRowState extends State<ProfileRow> {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SizedBox(
        width: 60,
        height: 60,
        child: ClipOval(
          child: SizedBox(width:60, height:60, child:Container(color:Colors.white, width: 60, height: 60, child: Image(image: AssetImage("assets/" + widget.profile.imagePath), width:50,height:50,))),
        ),
      ) ,
      trailing: IconButton(
        icon: Icon(Icons.create, color: Provider.of<OpaqueTheme>(context).current().mainTextColor()),
        onPressed: () { _pushAddEditProfile(onion: widget.profile.onion); },
      ),//(nb: Icons.create is a pencil and we use it for "edit", not create)
      title: Text(
        widget.profile.nickname,
        style: Provider.of<FlwtchState>(context).biggerFont,
      ),
      subtitle: Text(widget.profile.onion),
      onTap: () {
        setState(() {
          var flwtch = Provider.of<FlwtchState>(context, listen:false);
          flwtch.cwtch.SelectProfile(widget.profile.onion);
          flwtch.setState(() {
            flwtch.selectedProfile = widget.profile;
            flwtch.selectedConversation = "";
          });

          switch (flwtch.columns.length) {
            case 1: _pushContactList(widget.profile, false); break;
            case 2: _pushContactList(widget.profile, true); break;
          } // case 3: handled by TripleColumnView
        });
      },
    );
  }

  void _pushContactList(ProfileInfoState profile, bool includeDoublePane) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider<ProfileInfoState>(create: (_) => profile),
              ChangeNotifierProvider<ContactListState>(create: (_) => ContactListState(Provider.of<FlwtchState>(context).cwtch, profile.onion),),
            ],
            builder: (context, widget) => includeDoublePane ? DoubleColumnView() : ContactsView(),
          );
        },
      ),
    );
  }

  void _pushAddEditProfile({onion: ""}) {
    Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) {
            return Provider (
              create: (_) => Provider.of<FlwtchState>(context, listen: false),
              child: AddEditProfileView(profileOnion: onion),
            );
          },
        )
    );
  }
}
