import 'dart:convert';
import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../model.dart';
import 'dart:collection';

import 'contactsview.dart';

class ProfileMgrView extends StatefulWidget {
  @override
  _ProfileMgrViewState createState() => _ProfileMgrViewState();
}

class _ProfileMgrViewState extends State<ProfileMgrView> {
  HashMap<String, ProfileModel> _profiles;

  @override
  Widget build(BuildContext context) {
    if (_profiles == null) {
      _profiles = new HashMap<String, ProfileModel>();
    }

    if (_profiles.length < 1) {
      var getProfilesC = Provider.of<FlwtchState>(context).library.lookup<NativeFunction<get_json_blob_void_function>>("GetProfiles");
      // ignore: non_constant_identifier_names
      final GetProfiles = getProfilesC.asFunction<GetJsonBlobVoidFn>();

      Pointer<Utf8> jsonProfilesBytes = GetProfiles();
      String jsonProfiles = Utf8.fromUtf8(jsonProfilesBytes);
      print(jsonProfiles);

      Map<String, dynamic> profiles = jsonDecode(jsonProfiles);

      profiles.forEach((onion,nick) {
        ProfileModel profile1 = new ProfileModel();
        profile1.onion = onion;
        profile1.nickname = nick;
        profile1.creationDate = "4 jan 2020";
        profile1.contacts = new HashMap<String, ContactModel>();

        _profiles.putIfAbsent(profile1.onion, () => profile1);
      });
    }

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
            child: ContactsView(profileOnion: profile),
          );
        },
      ),
    );
  }

  String getNick(String profile, String contact) {
    return contact == profile ? "me" : _profiles[profile].contacts[contact].nickname;
  }

  Widget _buildProfileManager() {
    final tiles = _profiles.values.map(
          (ProfileModel profile) {
        return ListTile(
          title: Text(
            profile.nickname,
            style: Provider.of<FlwtchState>(context).biggerFont,
          ),
          subtitle: Text(profile.onion),
          onTap: () {
            setState(() {
              var selectProfileC = Provider.of<FlwtchState>(context, listen:false).library.lookup<NativeFunction<get_json_blob_string_function>>("SelectProfile");
              // ignore: non_constant_identifier_names
              final SelectProfile = selectProfileC.asFunction<GetJsonBlobStringFn>();

              SelectProfile(Utf8.toUtf8(profile.onion), profile.onion.length);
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

