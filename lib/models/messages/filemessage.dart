import 'dart:convert';

import 'package:cwtch/models/message.dart';
import 'package:cwtch/widgets/filebubble.dart';
import 'package:cwtch/widgets/malformedbubble.dart';
import 'package:cwtch/widgets/messagerow.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../main.dart';
import '../profile.dart';

class FileMessage extends Message {
  final MessageMetadata metadata;
  final String content;
  final RegExp nonHex = RegExp(r'[^a-f0-9]');

  FileMessage(this.metadata, this.content);

  @override
  Widget getWidget(BuildContext context, Key key, int index) {
    return ChangeNotifierProvider.value(
        value: metadata,
        builder: (bcontext, child) {
          try {
            dynamic shareObj = jsonDecode(content);
            if (shareObj == null) {
              return MessageRow(const MalformedBubble(), index);
            }
            String nameSuggestion = shareObj['f'] as String;
            String rootHash = shareObj['h'] as String;
            String nonce = shareObj['n'] as String;
            int fileSize = shareObj['s'] as int;
            String fileKey = "$rootHash.$nonce";

            if (!Provider.of<ProfileInfoState>(context, listen: false).downloadKnown(fileKey)) {
              Provider.of<FlwtchState>(context, listen: false).cwtch.CheckDownloadStatus(Provider.of<ProfileInfoState>(context, listen: false).onion, fileKey);
            }

            if (!validHash(rootHash, nonce)) {
              return MessageRow(const MalformedBubble(), index);
            }

            return MessageRow(FileBubble(nameSuggestion, rootHash, nonce, fileSize, isAuto: metadata.isAuto), index, key: key);
          } catch (e) {
            return MessageRow(const MalformedBubble(), index);
          }
        });
  }

  @override
  Widget getPreviewWidget(BuildContext context, {BoxConstraints? constraints}) {
    return ChangeNotifierProvider.value(
        value: metadata,
        builder: (bcontext, child) {
          dynamic shareObj = jsonDecode(content);
          if (shareObj == null) {
            return const MalformedBubble();
          }
          String nameSuggestion = shareObj['f'] as String;
          String rootHash = shareObj['h'] as String;
          String nonce = shareObj['n'] as String;
          int fileSize = shareObj['s'] as int;
          if (!validHash(rootHash, nonce)) {
            return const MalformedBubble();
          }
          return Container(
              padding: const EdgeInsets.all(1.0),
              decoration: const BoxDecoration(),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              constraints: const BoxConstraints(minHeight: 50, maxHeight: 50, minWidth: 50, maxWidth: 300),
              alignment: Alignment.centerLeft,
              child: FileBubble(
                nameSuggestion,
                rootHash,
                nonce,
                fileSize,
                isAuto: metadata.isAuto,
                interactive: false,
                isPreview: true,
              ));
        });
  }

  @override
  MessageMetadata getMetadata() {
    return metadata;
  }

  bool validHash(String hash, String nonce) {
    return hash.length == 128 && nonce.length == 48 && !hash.contains(nonHex) && !nonce.contains(nonHex);
  }
}
