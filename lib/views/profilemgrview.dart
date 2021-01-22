import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../model.dart';
import 'dart:collection';
import '../opaque.dart';
import 'addeditprofileview.dart';
import 'contactsview.dart';
import 'doublecolview.dart';
import 'globalsettingsview.dart';

class ProfileMgrView extends StatefulWidget {
  ProfileMgrView();

  @override
  _ProfileMgrViewState createState() => _ProfileMgrViewState();
}

class _ProfileMgrViewState extends State<ProfileMgrView> {
  HashMap<String, ProfileModel> _profiles;
  final ctrlrPassword = TextEditingController();

  @override
  void dispose() {
    ctrlrPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_profiles == null) {
      _profiles = new HashMap<String, ProfileModel>();
    }

    if (_profiles.length < 1) {
      Provider.of<FlwtchState>(context).cwtch.GetProfiles().then((profilesJson) {
        jsonDecode(profilesJson).forEach((profile) {
          ProfileModel profile1 = new ProfileModel();
          profile1.onion = profile['onion'];
          profile1.nickname = profile['name'];
          profile1.creationDate = "4 jan 2020";
          profile1.contacts = new HashMap<String, ContactModel>();
          profile1.imagePath = profile['imagePath'];

          _profiles.putIfAbsent(profile1.onion, () => profile1);
        });
      });
    }

    return Scaffold (
      appBar: AppBar(
        title: Text('Profiles'),
        actions: [
          IconButton(icon: Icon(Icons.lock_open), onPressed: _modalUnlockProfiles,),
          IconButton(icon: Icon(Icons.settings), onPressed: _pushGlobalSettings),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pushAddEditProfile,
        tooltip: 'New Profile',
        child: const Icon(Icons.add),
      ),
      body: _buildProfileManager(),//_buildSuggestions(),
    );
  }

  void _pushContactList(ProfileModel profile, bool includeDoublePane) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return Provider(
            create: (_) => Provider.of<FlwtchState>(context),
            child: includeDoublePane ? DoubleColumnView() : ContactsView(profile:profile),
          );
        },
      ),
    );
  }

  void _pushGlobalSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return Provider (
            create: (_) => Provider.of<FlwtchState>(context),
            child: GlobalSettingsView(),
          );
        },
      )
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

  void _modalUnlockProfiles() {
    showModalBottomSheet<void>(
        context: context,
        builder: (BuildContext context) {
    return Container(
      height: 200, // bespoke value courtesy of the [TextField] docs
        color: Colors.pink[50],
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text('Enter a password to view your profiles'),
              TextField(
                obscureText: true,
                controller: ctrlrPassword,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Password',
                ),
              ),
              ElevatedButton(
                child: const Text('Unlock'),
                onPressed: () {
                  setState(() => _profiles.clear());
                  Navigator.pop(context);
                },
              ),
            ],
          )
        ),
      );
    });
  }

  String getNick(String profile, String contact) {
    return contact == profile ? "me" : Provider.of<FlwtchState>(context).profiles[profile].contacts[contact].nickname;
  }

  Widget _buildProfileManager() {
    final tiles = Provider.of<FlwtchState>(context).profiles.values.map(
          (ProfileModel profile) {
        return ListTile(
          leading: SizedBox(
            width: 60,
            height: 60,
            child: ClipOval(
              child: SizedBox(width:60, height:60, child:Container(color:Colors.white, width: 60, height: 60, child: Image(image: AssetImage("assets/" + profile.imagePath), width:50,height:50,))),
            ),
          ) ,
          trailing: IconButton(icon: Icon(Icons.create, color: Opaque.current().mainTextColor()), onPressed: () { _pushAddEditProfile(onion: profile.onion); }),//(nb: Icons.create is a pencil and we use it for "edit", not create)
          title: Text(
            profile.nickname,
            style: Provider.of<FlwtchState>(context).biggerFont,
          ),
          subtitle: Text(profile.onion),
          onTap: () {
            setState(() {
              var flwtch = Provider.of<FlwtchState>(context, listen:false);
              flwtch.cwtch.SelectProfile(profile.onion);
              flwtch.setState(() {
                flwtch.selectedProfile = profile;
                flwtch.selectedConversation = "";
              });

              switch (flwtch.columns.length) {
                case 1: _pushContactList(profile, false); break;
                case 2: _pushContactList(profile, true); break;
              } // case 3: handled by TripleColumnView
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

