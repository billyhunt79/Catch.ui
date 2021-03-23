abstract class Cwtch {
  // ignore: non_constant_identifier_names
  Future<void> Start();

  // ignore: non_constant_identifier_names
  void SelectProfile(String onion);
  // ignore: non_constant_identifier_names
  void CreateProfile(String nick, String pass);
  // ignore: non_constant_identifier_names
  void LoadProfiles(String pass);
  // ignore: non_constant_identifier_names
  void SendProfileEvent(String onion, String jsonEvent);
  // ignore: non_constant_identifier_names
  void SendAppEvent(String jsonEvent);

  // ignore: non_constant_identifier_names
  Future<String> ACNEvents();
  // ignore: non_constant_identifier_names
  Future<String> ContactEvents();

  // ignore: non_constant_identifier_names
  Future<String> GetProfiles();

  // ignore: non_constant_identifier_names
  Future<int> NumMessages(String profile, String handle);
  // ignore: non_constant_identifier_names
  Future<String> GetMessage(String profile, String handle, int index);
  // ignore: non_constant_identifier_names
  Future<String> GetMessages(String profile, String handle, int start, int end);

  void dispose();
}
