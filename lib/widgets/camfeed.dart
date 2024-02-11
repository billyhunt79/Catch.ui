import 'package:cwtch/config.dart';
import 'package:cwtch/models/message.dart';
import 'package:cwtch/third_party/base85/base_85_codec.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:camera_linux/camera_linux.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/contact.dart';
import '../models/messages/VidMessage.dart';

class CameraFeed extends StatefulWidget {
  final CameraLinux cameraLinuxPlugin;
  CameraFeed(this.cameraLinuxPlugin, {super.key});

  @override
  State<CameraFeed> createState() => _CameraFeed();
}

class _CameraFeed extends State<CameraFeed> {
  Uint8List _Image = Uint8List(0);
  late Timer timer;
  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    super.dispose();
    timer.cancel();
  }

  // Open Default Camera
  Future<void> _initializeCamera() async {
    await widget.cameraLinuxPlugin.initializeCamera().then((value) {
      timer = new Timer.periodic(
          Duration(milliseconds: 150),
          (Timer t) => widget.cameraLinuxPlugin.captureImage().then((value) {
                if (mounted) {
                  setState(() {
                    _Image = value;
                    try {
                      Provider.of<FlwtchState>(context, listen: false).cwtch.SendMessage(Provider.of<ContactInfoState>(context, listen: false).profileOnion,
                          Provider.of<ContactInfoState>(context, listen: false).identifier, jsonEncode(VidMessage(o: VideoOverlay, d: _Image)));
                    } catch (e) {
                      EnvironmentConfig.debugLog("could not send ${Base85Codec.new().encode(_Image)}: $e");
                    }
                  });
                }
              }));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Image.memory(
      _Image,
      width: 320,
      height: 240,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) {
        return Container();
      },
    );
  }
}
