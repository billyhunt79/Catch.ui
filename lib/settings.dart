import 'dart:ui';
import 'dart:core';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'opaque.dart';

class Settings extends ChangeNotifier {
  Locale locale;

  PackageInfo packageInfo;

  OpaqueThemeType theme;

  void setDark() {
    theme = Opaque.dark;
    notifyListeners();
  }

  void setLight() {
    theme = Opaque.light;
    notifyListeners();
  }

  OpaqueThemeType current() {
    return theme;
  }

  handleUpdate(dynamic settings) {
    print("Settings ${settings}");
    switchLocale(Locale(settings["Locale"]));
    if (settings["Theme"] == "light") {
      this.setLight();
    } else {
      this.setDark();
    }
    notifyListeners();
  }

  initPackageInfo() {
    PackageInfo.fromPlatform().then((PackageInfo newPackageInfo) {
      packageInfo = newPackageInfo;
      notifyListeners();
    });
  }

  switchLocale(Locale newLocale) {
    locale = newLocale;
    notifyListeners();
  }

  Settings(this.locale, this.theme);

  dynamic asJson() {
    var themeString = "light";
    if (theme == Opaque.dark) {
      themeString = "dark";
    }

    return {
      "Locale": this.locale.languageCode,
      "Theme": themeString,
      "PreviousPid": -1,
      "ExperimentsEnabled": false,
      "Experiments": {},
      "StateRootPane": 0,
      "FirstTime": false
    };
  }
}
