import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:cwtch/views/addeditprofileview.dart';
import 'package:cwtch/views/contactsview.dart';
import 'package:cwtch/views/doublecolview.dart';
import 'package:cwtch/widgets/profileimage.dart';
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
    return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                  padding: const EdgeInsets.all(2.0), //border size
                  child: ProfileImage(
                      badgeCount: 0,
                      badgeColor: Provider.of<Settings>(context).theme.portraitProfileBadgeColor(),
                      badgeTextColor: Provider.of<Settings>(context).theme.portraitProfileBadgeTextColor(),
                      diameter: 64.0,
                      imagePath: profile.imagePath,
                      border: profile.isOnline ? Provider.of<Settings>(context).theme.portraitOnlineBorderColor() : Provider.of<Settings>(context).theme.portraitOfflineBorderColor())),
              Expanded(
                  child: Column(
                children: [
                  Text(
                    profile.nickname,
                    semanticsLabel: profile.nickname,
                    style: Provider.of<FlwtchState>(context).biggerFont,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                  ),
                  ExcludeSemantics(
                      child: Text(
                    profile.onion,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                  ))
                ],
              )),
              IconButton(
                enableFeedback: true,
                tooltip: AppLocalizations.of(context)!.editProfile + " " + profile.nickname,
                icon: Icon(Icons.create, color: Provider.of<Settings>(context).current().mainTextColor()),
                onPressed: () {
                  _pushAddEditProfile(onion: profile.onion, displayName: profile.nickname, profileImage: profile.imagePath);
                },
              )
            ],
          ),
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
        ));
  }

  void _pushContactList(ProfileInfoState profile, bool includeDoublePane) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: "conversations"),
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
