import 'dart:async';

import 'package:cwtch/config.dart';
import 'package:cwtch/main.dart';
import 'package:flutter/widgets.dart';

enum ModalState { none, storageMigration, shutdown }

class AppState extends ChangeNotifier {
  bool cwtchInit = false;
  ModalState modalState = ModalState.none;
  bool cwtchIsClosing = false;
  String appError = "";
  String? _selectedProfile;
  int? _selectedConversation;
  int? _selectedSearchMessage;
  int _initialScrollIndex = 0;
  bool _unreadMessagesBelow = false;
  bool _disableFilePicker = false;
  bool _focus = true;
  bool _settingsLoaded = false;
  bool _themesLoaded = false;

  StreamController<bool> _profilesUnreadNotifyControler = StreamController<bool>();
  late Stream<bool> profilesUnreadNotify;

  AppState() {
    profilesUnreadNotify = _profilesUnreadNotifyControler.stream.asBroadcastStream();
  }

  void SetCwtchInit() {
    cwtchInit = true;
    notifyListeners();
  }

  void SetAppError(String error) {
    appError = error;
    EnvironmentConfig.debugLog("App Error: $appError");
    notifyListeners();
  }

  void SetModalState(ModalState newState) {
    modalState = newState;
    EnvironmentConfig.debugLog("Modal State: $newState");
    notifyListeners();
  }

  String? get selectedProfile => _selectedProfile;
  set selectedProfile(String? newVal) {
    this._selectedConversation = null;
    this._selectedProfile = newVal;
    notifyListeners();
  }

  int? get selectedConversation => _selectedConversation;
  set selectedConversation(int? newVal) {
    this._selectedConversation = newVal;
    notifyListeners();
  }

  int? get selectedSearchMessage => _selectedSearchMessage;
  set selectedSearchMessage(int? newVal) {
    this._selectedSearchMessage = newVal;
    notifyListeners();
  }

  bool get disableFilePicker => _disableFilePicker;
  set disableFilePicker(bool newVal) {
    this._disableFilePicker = newVal;
    notifyListeners();
  }

  bool get unreadMessagesBelow => _unreadMessagesBelow;
  set unreadMessagesBelow(bool newVal) {
    this._unreadMessagesBelow = newVal;
    notifyListeners();
  }

  int get initialScrollIndex => _initialScrollIndex;
  set initialScrollIndex(int newVal) {
    this._initialScrollIndex = newVal;
    notifyListeners();
  }

  bool get focus => _focus;
  set focus(bool newVal) {
    _focus = newVal;
    notifyListeners();
  }

  set settingsLoaded(bool newVal) {
    _settingsLoaded = newVal;
    notifyListeners();
  }

  set themesLoaded(bool newVal) {
    _themesLoaded = newVal;
    notifyListeners();
  }

  bool get loaded => cwtchInit && _settingsLoaded && globalSettings.themeloader.themes.length > 0 && modalState == ModalState.none;

  bool isLandscape(BuildContext c) => MediaQuery.of(c).size.width > MediaQuery.of(c).size.height;

  void notifyProfileUnread() {
    _profilesUnreadNotifyControler.add(true);
  }

  Stream<bool> getUnreadProfileNotifyStream() {
    return profilesUnreadNotify;
  }
}
