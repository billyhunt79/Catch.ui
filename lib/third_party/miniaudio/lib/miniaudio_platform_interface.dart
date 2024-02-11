import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'miniaudio_method_channel.dart';

abstract class MiniaudioPlatform extends PlatformInterface {
  /// Constructs a MiniaudioPlatform.
  MiniaudioPlatform() : super(token: _token);

  static final Object _token = Object();

  static MiniaudioPlatform _instance = MethodChannelMiniaudio();

  /// The default instance of [MiniaudioPlatform] to use.
  ///
  /// Defaults to [MethodChannelMiniaudio].
  static MiniaudioPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MiniaudioPlatform] when
  /// they register themselves.
  static set instance(MiniaudioPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
