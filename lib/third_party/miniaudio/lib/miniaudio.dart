import 'dart:async';
import 'dart:ffi';
import 'dart:typed_data';
import 'package:miniaudio/miniaudio_bindings_generated.dart';

import 'package:ffi/ffi.dart';

class MiniAudio {
  late MiniAudioBindings _bindings;

  MiniAudio() {
    final dylib = DynamicLibrary.open('libminiaudio.so');
    _bindings = MiniAudioBindings(dylib);
  }

  Future<void> initAudio() async {
    _bindings.initAudio();
  }

  // Open Default Camera
  Future<void> playAudio(String file) async {
     var filePtr = file.toNativeUtf8();
    _bindings.playAudio(filePtr.cast());
     malloc.free(filePtr);
  }

}
