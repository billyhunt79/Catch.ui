import 'dart:convert';

import '../errorHandler.dart';
import '../model.dart';
import '../settings.dart';

// Class that handles libcwtch-go events (received either via ffi with an isolate or gomobile over a method channel from kotlin)
//   Takes Notifiers and triggers them on appropriate events
class CwtchNotifier {
  ProfileListState profileCN;
  Settings settings;
  ErrorHandler error;

  CwtchNotifier(ProfileListState pcn, Settings settingsCN, ErrorHandler errorCN) {
    profileCN = pcn;
    settings = settingsCN;
    error = errorCN;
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
        print("xx peercreated $data");
        profileCN.getProfile(data["ProfileOnion"]).contactList.add(ContactInfoState(
              profileOnion: data["ProfileOnion"],
              onion: data["RemotePeer"],
              nickname: data["nick"],
              status: data["status"],
              imagePath: data["picture"],
            ));
        break;
      case "PeerStateChange":
        ContactInfoState contact = profileCN.getProfile(data["ProfileOnion"]).contactList.getContact(data["RemotePeer"]);
        if (contact == null) {
          //todo: stopgap, as lc-g is supposed to handle this
          print("PSC -> adding " + data["ProfileOnion"] + " :: " + data["RemotePeer"]);
          profileCN.getProfile(data["ProfileOnion"]).contactList.add(
              ContactInfoState(profileOnion: data["ProfileOnion"], onion: data["RemotePeer"], nickname: data["name"], status: data["ConnectionState"], isBlocked: data["authorization"] == "blocked", isInvitation: data["authorization"] == "unknown"));
        } else {
          contact.status = data["ConnectionState"];
          if (data["authorization"] != null) {
            contact.isInvitation = data["authorization"] == "unknown";
            contact.isBlocked = data["authorization"] == "blocked";
          }
        }
        break;
      case "NewMessageFromPeer":
        profileCN.getProfile(data["ProfileOnion"]).contactList.getContact(data["RemotePeer"]).unreadMessages++;
        profileCN.getProfile(data["ProfileOnion"]).contactList.getContact(data["RemotePeer"]).totalMessages++;
        break;
      case "AppError":
        print("New App Error: $data");
        error.handleUpdate(data["Data"]);
        break;
      case "UpdateGlobalSettings":
        settings.handleUpdate(jsonDecode(data["Data"]));
        break;
      default:
        print("unhandled event: $type");
    }
  }
}
