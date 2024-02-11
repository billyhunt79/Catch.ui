import 'package:flutter_test/flutter_test.dart';
import 'package:miniaudio/miniaudio.dart';
import 'package:miniaudio/miniaudio_platform_interface.dart';
import 'package:miniaudio/miniaudio_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockMiniaudioPlatform
    with MockPlatformInterfaceMixin
    implements MiniaudioPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final MiniaudioPlatform initialPlatform = MiniaudioPlatform.instance;

  test('$MethodChannelMiniaudio is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelMiniaudio>());
  });

  test('getPlatformVersion', () async {
    Miniaudio miniaudioPlugin = Miniaudio();
    MockMiniaudioPlatform fakePlatform = MockMiniaudioPlatform();
    MiniaudioPlatform.instance = fakePlatform;

    expect(await miniaudioPlugin.getPlatformVersion(), '42');
  });
}
