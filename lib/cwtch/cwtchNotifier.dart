import 'dart:convert';

import 'package:provider/provider.dart';
import 'package:provider/provider.dart';

import '../model.dart';
import '../settings.dart';

// Class that handles libcwtch-go events (received either via ffi with an isolate or gomobile over a method channel from kotlin)
//   Takes Notifiers and triggers them on appropriate events
class CwtchNotifier {
  ProfileListState profileCN;
  Settings settings;

  CwtchNotifier(ProfileListState pcn, Settings settingsCN) {
    profileCN = pcn;
    settings = settingsCN;
  }

  void handleMessage(String type, dynamic data) {
    switch (type) {
      case "NewPeer":
        profileCN.add(ProfileInfoState(
          onion: data["Identity"],
          nickname: data["name"],
          imagePath: data["picture"],
          contactsJson: data["ContactsJson"],
        ));
        break;
      case "PeerCreated":
        print("xx peercreated");
        profileCN.getProfile(data["ProfileOnion"]).contactList.add(ContactInfoState(
              profileOnion: data["ProfileOnion"],
              onion: data["RemotePeer"],
              nickname: data["nick"],
              status: data["status"],
            ));
        break;
      case "PeerStateChange":
        ContactInfoState contact = profileCN.getProfile(data["ProfileOnion"]).contactList.getContact(data["RemotePeer"]);
        if (contact == null) {
          //todo: stopgap, as lc-g is supposed to handle this
          print("PSC -> adding " + data["ProfileOnion"] + " :: " + data["RemotePeer"]);
          profileCN.getProfile(data["ProfileOnion"]).contactList.add(ContactInfoState(
                profileOnion: data["ProfileOnion"],
                onion: data["RemotePeer"],
                nickname: data["nick"],
                status: data["ConnectionState"],
              ));
        } else {
          contact.status = data["ConnectionState"];
        }
        break;
      case "UpdateGlobalSettings":
        settings.handleUpdate(jsonDecode(data["Data"]));
        break;
      default:
        print("unhandled event: $type");
    }
  }
}
