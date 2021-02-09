import '../model.dart';

// Class that handles libcwtch-go events (received either via ffi with an isolate or gomobile over a method channel from kotlin)
//   Takes Notifiers and triggers them on appropriate events
class CwtchNotifier {
  ProfileListState profileCN;

  CwtchNotifier(ProfileListState pcn) {
    profileCN = pcn;
  }

  void handleMessage(String type, dynamic data) {
    switch (type) {
      case "NewPeer":
        profileCN.add(ProfileInfoState(onion: data["Identity"], nickname: data["name"], imagePath: data["picture"]));
        break;
      default:
        print("unhandled gomobile appbus event: ${type}");
    }
  }
}
