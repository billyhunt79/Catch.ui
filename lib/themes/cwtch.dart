import 'dart:ui';
import 'dart:core';

import 'package:flutter/material.dart';

import 'opaque.dart';

// hard coded fallback theme
//    - Used if needed briefly at startup before themes loaded
//    - Used as basis for other themes if they don't override all the colors

const cwtch_theme = "cwtch";

const Color darkGreyPurple = Color(0xFF281831);
const Color deepPurple = Color(0xFF422850);
const Color mauvePurple = Color(0xFF8E64A5);
const Color whiteishPurple = Color(0xFFE3DFE4);
const Color lightGrey = Color(0xFF9E9E9E);
const Color softGreen = Color(0xFFA0FFB0);
const Color softRed = Color(0xFFFFA0B0);

const Color whitePurple = Color(0xFFFFFDFF);
const Color softPurple = Color(0xFFFDF3FC);
const Color purple = Color(0xFFDFB9DE);
const Color brightPurple = Color(0xFFD1B0E0); // not in new: portrait badge color
const Color darkPurple = Color(0xFF350052);
const Color greyPurple = Color(0xFF775F84); // not in new: portrait borders
const Color pink = Color(0xFFE85DA1); // not in new: active button color
const Color hotPink = Color(0xFFD20070); // Color(0xFFD01972);
const Color softGrey = Color(0xFFB3B6B3); // not in new theme: blocked

OpaqueThemeType GetCwtchTheme(String mode) {
  if (mode == mode_dark) {
    return CwtchDark();
  } else {
    return CwtchLight();
  }
}

class CwtchDark extends OpaqueThemeType {
  static const Color background = darkGreyPurple;
  static const Color header = darkGreyPurple;
  static const Color userBubble = mauvePurple;
  static const Color peerBubble = deepPurple;
  static const Color font = whiteishPurple;
  static const Color settings = whiteishPurple;
  static const Color accent = hotPink;

  @override
  get theme => cwtch_theme;
  @override
  get mode => mode_dark;

  @override
  get backgroundHilightElementColor => deepPurple;
  @override
  get backgroundMainColor => background; // darkGreyPurple;
  @override
  get backgroundPaneColor => header; //darkGreyPurple;
  @override
  get defaultButtonColor => accent; //hotPink;
  @override
  get defaultButtonDisabledColor => lightGrey;
  get defaultButtonDisabledTextColor => darkGreyPurple;
  @override
  get defaultButtonTextColor => whiteishPurple;
  @override
  get dropShadowColor => mauvePurple;
  @override
  get hilightElementColor => purple;
  @override
  get mainTextColor => font; //whiteishPurple;
  @override
  get messageFromMeBackgroundColor => userBubble; //  mauvePurple;
  @override
  get messageFromMeTextColor => font; //whiteishPurple;
  @override
  get messageFromOtherBackgroundColor => peerBubble; //deepPurple;
  @override
  get messageFromOtherTextColor => font; //whiteishPurple;
  @override
  get messageSelectionColor => accent;
  @override
  get portraitBackgroundColor => deepPurple;
  @override
  get portraitBlockedBorderColor => lightGrey;
  @override
  get portraitBlockedTextColor => lightGrey;
  @override
  get portraitContactBadgeColor => hotPink;
  @override
  get portraitContactBadgeTextColor => whiteishPurple;
  @override
  get portraitOfflineBorderColor => purple;
  @override
  get portraitOnlineBorderColor => whiteishPurple;
  @override
  get portraitOnlineAwayColor => const Color(0xFFFFF59D);
  @override
  get portraitOnlineBusyColor => const Color(0xFFEF9A9A);
  @override
  get portraitProfileBadgeColor => hotPink;
  @override
  get portraitProfileBadgeTextColor => whiteishPurple;
  @override
  get scrollbarDefaultColor => purple;
  @override
  get sendHintTextColor => mauvePurple;
  @override
  get chatReactionIconColor => mauvePurple;
  @override
  get textfieldBackgroundColor => deepPurple;
  @override
  get textfieldBorderColor => deepPurple;
  @override
  get textfieldErrorColor => hotPink;
  @override
  get textfieldHintColor => mainTextColor;
  @override
  get textfieldSelectionColor => accent;
  @override
  get toolbarIconColor => settings; //whiteishPurple;
  @override
  get topbarColor => header; //darkGreyPurple;
  @override
  get menuBackgroundColor => accent;
  get menuTextColor => darkGreyPurple;
  @override
  get snackbarBackgroundColor => accent;
  @override
  get snackbarTextColor => whitePurple;
  @override
  get chatImageColor => purple;
}

class CwtchLight extends OpaqueThemeType {
  static const Color background = whitePurple;
  static const Color header = softPurple;
  static const Color userBubble = purple;
  static const Color peerBubble = softPurple;
  static const Color font = darkPurple;
  static const Color settings = darkPurple;
  static const Color accent = hotPink;

  @override
  get theme => cwtch_theme;
  @override
  get mode => mode_light;

  @override
  get backgroundHilightElementColor => softPurple;
  @override
  get backgroundMainColor => background; //whitePurple;
  @override
  get backgroundPaneColor => background; //whitePurple;
  @override
  get defaultButtonColor => accent; // hotPink;
  @override
  get defaultButtonDisabledColor => softGrey;
  @override
  get defaultButtonTextColor => whitePurple; // ?
  @override
  get dropShadowColor => purple;
  @override
  get hilightElementColor => purple;
  @override
  get mainTextColor => settings;
  @override
  get messageFromMeBackgroundColor => userBubble; //brightPurple;
  @override
  get messageFromMeTextColor => font; //mainTextColor;
  @override
  get messageFromOtherBackgroundColor => peerBubble; //purple;
  @override
  get messageFromOtherTextColor => font; //darkPurple;
  @override
  get messageSelectionColor => accent;
  @override
  get portraitBackgroundColor => softPurple;
  @override
  get portraitBlockedBorderColor => softGrey;
  @override
  get portraitBlockedTextColor => softGrey;
  @override
  get portraitContactBadgeColor => accent;
  @override
  get portraitContactBadgeTextColor => whitePurple;
  @override
  get portraitOfflineBorderColor => greyPurple;
  @override
  get portraitOnlineBorderColor => greyPurple;
  @override
  get portraitOnlineAwayColor => const Color(0xFFFFF59D);
  @override
  get portraitOnlineBusyColor => const Color(0xFFEF9A9A);
  @override
  get portraitProfileBadgeColor => accent;
  @override
  get portraitProfileBadgeTextColor => whitePurple;
  @override
  get scrollbarDefaultColor => accent;
  @override
  get sendHintTextColor => purple;
  @override
  get chatReactionIconColor => purple;
  @override
  get textfieldBackgroundColor => purple;
  @override
  get textfieldBorderColor => purple;
  @override
  get textfieldErrorColor => hotPink;
  @override
  get textfieldHintColor => font;
  @override
  get textfieldSelectionColor => accent;
  @override
  get toolbarIconColor => settings; //darkPurple;
  @override
  get topbarColor => header; //softPurple;
  @override
  get menuBackgroundColor => accent;
  get menuTextColor => whitePurple;
  @override
  get snackbarBackgroundColor => accent;
  @override
  get snackbarTextColor => whitePurple;
  @override
  get chatImageColor => purple;
}
