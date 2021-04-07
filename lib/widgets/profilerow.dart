import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_app/views/addeditprofileview.dart';
import 'package:flutter_app/views/contactsview.dart';
import 'package:flutter_app/views/doublecolview.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../main.dart';
import '../model.dart';
import '../settings.dart';

class ProfileRow extends StatefulWidget {
  @override
  _ProfileRowState createState() => _ProfileRowState();
}

class _ProfileRowState extends State<ProfileRow> {
  @override
  Widget build(BuildContext context) {
    var profile = Provider.of<ProfileInfoState>(context);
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
                    excludeFromSemantics: true,
                    image: AssetImage("assets/" + profile.imagePath),
                    width: 50,
                    height: 50,
                  ))),
        ),
      ),

      title: Text(
        profile.nickname,
        semanticsLabel: profile.nickname,
        style: Provider.of<FlwtchState>(context).biggerFont,
      ),
      subtitle: ExcludeSemantics(child: Text(profile.onion)),

      trailing: IconButton(
        enableFeedback: true,
        tooltip: AppLocalizations.of(context).editProfile + " " + profile.nickname,
        icon: Icon(Icons.create, color: Provider.of<Settings>(context).current().mainTextColor()),
        onPressed: () {
          _pushAddEditProfile(onion: profile.onion, displayName: profile.nickname, profileImage: profile.imagePath);
        },
      ), //(nb: Icons.create is a pencil and we use it for "edit", not create)

      onTap: () {
        setState(() {
          var flwtch = Provider.of<FlwtchState>(context, listen: false);
          flwtch.cwtch.SelectProfile(profile.onion);
          flwtch.setState(() {
            flwtch.selectedProfile = profile;
            flwtch.selectedConversation = "";
          });

          switch (flwtch.columns.length) {
            case 1:
              _pushContactList(profile, false);
              break;
            case 2:
              _pushContactList(profile, true);
              break;
          } // case 3: handled by TripleColumnView
        });
      },
    );
  }

  void _pushContactList(ProfileInfoState profile, bool includeDoublePane) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext buildcontext) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider<ProfileInfoState>.value(value: profile),
              ChangeNotifierProvider<ContactListState>.value(value: profile.contactList),
            ],
            builder: (context, widget) => includeDoublePane ? DoubleColumnView() : ContactsView(),
          );
        },
      ),
    );
  }

  void _pushAddEditProfile({onion: "", displayName: "", profileImage: ""}) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext context) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider<ProfileInfoState>(
              create: (_) => ProfileInfoState(onion: onion, nickname: displayName, imagePath: profileImage),
            ),
          ],
          builder: (context, widget) => AddEditProfileView(),
        );
      },
    ));
  }
}
