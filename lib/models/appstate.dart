import 'dart:async';
import 'dart:io';

import 'package:cwtch/config.dart';
import 'package:cwtch/third_party/miniaudio/lib/miniaudio.dart';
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

  StreamController<bool> _profilesUnreadNotifyControler = StreamController<bool>();
  late Stream<bool> profilesUnreadNotify;

  AppState() {
    profilesUnreadNotify = _profilesUnreadNotifyControler.stream.asBroadcastStream();
  }

  void SetCwtchInit() {
    cwtchInit = true;
    var audio = MiniAudio();
    audio.initAudio().then((value) {
      audio.playAudio("assets/sounds_online.wav");
    });
    notifyListeners();
  }

  void SetAppError(String error) {
    appError = error;
    EnvironmentConfig.debugLog("App Error: ${appError}");
    notifyListeners();
  }

  void SetModalState(ModalState newState) {
    modalState = newState;
    EnvironmentConfig.debugLog("Modal State: ${newState}");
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

  bool isLandscape(BuildContext c) => MediaQuery.of(c).size.width > MediaQuery.of(c).size.height;

  void notifyProfileUnread() {
    _profilesUnreadNotifyControler.add(true);
  }

  Stream<bool> getUnreadProfileNotifyStream() {
    return profilesUnreadNotify;
  }
}
