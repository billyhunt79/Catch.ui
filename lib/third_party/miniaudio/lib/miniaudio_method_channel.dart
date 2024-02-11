import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'miniaudio_platform_interface.dart';

/// An implementation of [MiniaudioPlatform] that uses method channels.
class MethodChannelMiniaudio extends MiniaudioPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('miniaudio');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
