abstract class Cwtch {
  Future<void> Start();

  void SelectProfile(String onion);
  void CreateProfile(String nick, String pass);
  void LoadProfiles(String pass);
  void SendProfileEvent(String onion, String jsonEvent);
  void SendAppEvent(String jsonEvent);

  Future<String> ACNEvents();
  Future<String> ContactEvents();

  Future<String> GetProfiles();
  Future<String> GetContacts(String onion);

  Future<int> NumMessages(String profile, String handle);
  Future<String> GetMessage(String profile, String handle, int index);
  Future<String> GetMessages(String profile, String handle, int start, int end);
}
