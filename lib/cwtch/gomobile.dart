import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:async';
import 'package:path/path.dart' as path;

import 'cwtch.dart';

/*
import 'package:federated_plugin_platform_interface/federated_plugin_platform_interface.dart';

/// It uses [FederatedPluginInterface]
Future startCwtch() async {
  return await FederatedPluginInterface.instance.startCwtch();
}
 */

class CwtchGomobile implements Cwtch {
  static const appInfoPlatform = const MethodChannel('test.flutter.dev/applicationInfo');
  static const cwtchPlatform = const MethodChannel('cwtch');

  Future<String> androidLibraryDir;
  Future<Directory> androidHomeDirectory;

  CwtchGomobile() {
    print("gomobile.dart: CwtchGomobile()");
    androidHomeDirectory = getApplicationDocumentsDirectory();
    androidLibraryDir = appInfoPlatform.invokeMethod('getNativeLibDir');
  }

  Future<void> Start() async {
    print("gomobile.dart: Start()...");
    var cwtchDir = path.join((await androidHomeDirectory).path, ".cwtch/dev/");
    String torPath = path.join(await androidLibraryDir, "libtor.so");
    print("gomobile.dart: Start invokeMethod Start($cwtchDir, $torPath)...");
    cwtchPlatform.invokeMethod("Start", {"appDir": cwtchDir, "torPath": torPath});
  }

  void SelectProfile(String onion) {
  }

  String ACNEvents() {
    return "{}";
  }

  String ContactEvents() {
    return "{}";
  }

  Future<String> GetProfiles() {
    print("gomobile.dart: GetProfiles()");
    return cwtchPlatform.invokeMethod("GetProfiles");
  }

  String GetContacts(String onion) {
    return "{}";
  }

  int NumMessages(String profile, String handle) {
    return 0;
  }

  String GetMessage(String profile, String handle, int index) {
    return "{}";
  }


}