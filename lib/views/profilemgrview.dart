import 'dart:convert';
import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/cwtch/cwtch.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../model.dart';
import 'dart:collection';

import 'contactsview.dart';

class ProfileMgrView extends StatefulWidget {
  final Cwtch cwtch;

  ProfileMgrView(this.cwtch);

  @override
  _ProfileMgrViewState createState() => _ProfileMgrViewState(cwtch);
}

class _ProfileMgrViewState extends State<ProfileMgrView> {
  final Cwtch cwtch;

  _ProfileMgrViewState(this.cwtch);

  @override
  Widget build(BuildContext context) {
    print("ProfileMgrViewState.build()");

    return Scaffold (
      appBar: AppBar(
        title: Text('Profiles'),
        actions: [
          IconButton(icon: Icon(Icons.list), onPressed: () {  },),
        ],
      ),
      body: _buildProfileManager(),//_buildSuggestions(),
    );
  }

  void _pushContactList(String profile) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return Provider(
            create: (_) => Provider.of<FlwtchState>(context),
            child: ContactsView(profileOnion: profile, cwtch: cwtch),
          );
        },
      ),
    );
  }

  String getNick(String profile, String contact) {
    return contact == profile ? "me" : Provider.of<FlwtchState>(context).profiles[profile].contacts[contact].nickname;
  }

  Widget _buildProfileManager() {
    final tiles = Provider.of<FlwtchState>(context).profiles.values.map(
          (ProfileModel profile) {
        return ListTile(
          title: Text(
            profile.nickname,
            style: Provider.of<FlwtchState>(context).biggerFont,
          ),
          subtitle: Text(profile.onion),
          onTap: () {
            setState(() {
              Provider.of<FlwtchState>(context, listen:false).cwtch.SelectProfile(profile.onion);
              _pushContactList(profile.onion);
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
  }
}

