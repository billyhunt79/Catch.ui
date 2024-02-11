
import 'miniaudio_platform_interface.dart';

class Miniaudio {
  Future<String?> getPlatformVersion() {
    return MiniaudioPlatform.instance.getPlatformVersion();
  }
}
