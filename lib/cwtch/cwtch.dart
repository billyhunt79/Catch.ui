abstract class Cwtch {
  Future<void> Start();

  void SelectProfile(String onion);

  String ACNEvents();
  String ContactEvents();

  Future<String> GetProfiles();
  String GetContacts(String onion);

  int NumMessages(String profile, String handle);
  String GetMessage(String profile, String handle, int index);
}