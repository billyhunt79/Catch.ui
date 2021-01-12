abstract class Cwtch {
  void Start(String appDir, String torPath) ;

  void SelectProfile(String onion);

  String ACNEvents();
  String ContactEvents();

  String GetProfiles();
  String GetContacts(String onion);

  int NumMessages(String profile, String handle);
  String GetMessage(String profile, String handle, int index);
}