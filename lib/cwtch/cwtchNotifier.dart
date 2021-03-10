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
            imagePath: data["picture"]));
        break;
      case "UpdateGlobalSettings":
        settings.handleUpdate(jsonDecode(data["Data"]));
        break;
      default:
        print("unhandled gomobile appbus event: ${type}");
    }
  }
}
