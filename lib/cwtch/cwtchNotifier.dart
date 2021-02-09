import '../model.dart';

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
