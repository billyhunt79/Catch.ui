import 'dart:convert';
import 'dart:ui';
import 'package:cwtch/config.dart';
import 'package:cwtch/cwtch_icons_icons.dart';
import 'package:cwtch/models/appstate.dart';
import 'package:cwtch/models/contact.dart';
import 'package:cwtch/widgets/camfeed.dart';
import 'package:cwtch/widgets/profileimage.dart';
import 'package:flutter/services.dart';
import 'package:cwtch/widgets/buttontextfield.dart';
import 'package:cwtch/widgets/cwtchlabel.dart';
import 'package:flutter/material.dart';
import 'package:cwtch/settings.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:camera_linux/camera_linux.dart';
import '../main.dart';
import '../themes/opaque.dart';

class VidChatView extends StatefulWidget {
  @override
  _VidChatViewState createState() => _VidChatViewState();
}

class _VidChatViewState extends State<VidChatView> {
  final _cameraLinuxPlugin = CameraLinux();
  bool _isCameraOpen = false;
  late String _base64Image;
  @override
  void dispose() {
    _cameraLinuxPlugin.stopCamera();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var handle = Provider.of<ContactInfoState>(context).nickname;
    if (handle.isEmpty) {
      handle = Provider.of<ContactInfoState>(context).onion;
    }
    return Scaffold(
      appBar: AppBar(
        title: Container(
            height: Provider.of<Settings>(context).fontScaling * 24.0,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(),
            child: Text(handle + " " + AppLocalizations.of(context)!.conversationSettings)),
      ),
      body: _buildVidChat(),
    );
  }

  Widget _buildVidChat() {
    return Column(children: [
      CameraFeed(_cameraLinuxPlugin),
      Image.memory(
        Provider.of<ContactInfoState>(context).vid,
        width: 320,
        height: 240,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          EnvironmentConfig.debugLog("error ${Provider.of<ContactInfoState>(context).vid.length}");
          return Container();
        },
      ),
    ]);
  }
}
