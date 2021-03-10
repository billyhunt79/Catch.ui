import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_app/model.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:async';
import 'package:path/path.dart' as path;

import 'cwtch.dart';
import 'cwtchNotifier.dart';

/*
TODO: make a reusable plugin for other flutter apps

import 'package:federated_plugin_platform_interface/federated_plugin_platform_interface.dart';

/// It uses [FederatedPluginInterface]
Future startCwtch() async {
  return await FederatedPluginInterface.instance.startCwtch();
}
 */

class CwtchGomobile implements Cwtch {
  static const appInfoPlatform =
      const MethodChannel('test.flutter.dev/applicationInfo');
  static const cwtchPlatform = const MethodChannel('cwtch');

  final appbusEventChannelName = 'test.flutter.dev/eventBus';

  Future<String> androidLibraryDir;
  Future<Directory> androidHomeDirectory;
  CwtchNotifier cwtchNotifier;

  CwtchGomobile(CwtchNotifier _cwtchNotifier) {
    print("gomobile.dart: CwtchGomobile()");
    cwtchNotifier = _cwtchNotifier;
    androidHomeDirectory = getApplicationDocumentsDirectory();
    androidLibraryDir = appInfoPlatform.invokeMethod('getNativeLibDir');

    // Method channel to receive libcwtch-go events via Kotlin and dispatch them to _handleAppbusEvent (sends to cwtchNotifier)
    final appbusEventChannel = MethodChannel(appbusEventChannelName);
    appbusEventChannel.setMethodCallHandler(this._handleAppbusEvent);
  }

  Future<void> Start() async {
    print("gomobile.dart: Start()...");
    var cwtchDir = path.join((await androidHomeDirectory).path, ".cwtch/dev/");
    String torPath = path.join(await androidLibraryDir, "libtor.so");
    print("gomobile.dart: Start invokeMethod Start($cwtchDir, $torPath)...");
    cwtchPlatform
        .invokeMethod("Start", {"appDir": cwtchDir, "torPath": torPath});
  }

  // Handle libcwtch-go events (received via kotlin) and dispatch to the cwtchNotifier
  Future<void> _handleAppbusEvent(MethodCall call) async {
    final String json = call.arguments;
    var obj = jsonDecode(json);

    cwtchNotifier.handleMessage(call.method, obj);
  }

  void SelectProfile(String onion) {
    cwtchPlatform.invokeMethod("SelectProfile", {"profile": onion});
  }

  void CreateProfile(String nick, String pass) {
    cwtchPlatform.invokeMethod("CreateProfile", {"nick": nick, "pass": pass});
  }

  void LoadProfiles(String pass) {
    cwtchPlatform.invokeMethod("LoadProfiles", {"pass": pass});
  }

  Future<String> ACNEvents() {
    return cwtchPlatform.invokeMethod("ACNEvents");
  }

  Future<String> ContactEvents() {
    return cwtchPlatform.invokeMethod("ContactEvents");
  }

  Future<String> GetProfiles() {
    print("gomobile.dart: GetProfiles()");
    return cwtchPlatform.invokeMethod("GetProfiles");
  }

  Future<String> GetContacts(String onion) {
    return cwtchPlatform.invokeMethod("GetContacts", {"profile": onion});
  }

  Future<int> NumMessages(String profile, String handle) {
    return cwtchPlatform
        .invokeMethod("NumMessages", {"profile": profile, "contact": handle});
  }

  Future<String> GetMessage(String profile, String handle, int index) {
    print("gomobile.dart GetMessage " + index.toString());
    return cwtchPlatform.invokeMethod(
        "GetMessage", {"profile": profile, "contact": handle, "index": index});
  }

  Future<String> GetMessages(
      String profile, String handle, int start, int end) {
    return cwtchPlatform.invokeMethod("GetMessage",
        {"profile": profile, "contact": handle, "start": start, "end": end});
  }

  @override
  void SendProfileEvent(String onion, String jsonEvent) {
    cwtchPlatform.invokeMethod(
        "SendProfileEvent", {"onion": onion, "jsonEvent": jsonEvent});
  }

  @override
  void SendAppEvent(String jsonEvent) {
    cwtchPlatform.invokeMethod("SendAppEvent", {"jsonEvent": jsonEvent});
  }
}
