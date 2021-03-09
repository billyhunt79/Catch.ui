import 'dart:ui';
import 'dart:core';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class Settings extends ChangeNotifier {
  Locale locale;

  PackageInfo packageInfo;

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

  Settings(this.locale);
}