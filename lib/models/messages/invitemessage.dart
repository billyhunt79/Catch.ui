import 'dart:convert';

import 'package:cwtch/models/message.dart';
import 'package:cwtch/widgets/invitationbubble.dart';
import 'package:cwtch/widgets/malformedbubble.dart';
import 'package:cwtch/widgets/messagerow.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../profile.dart';

class InviteMessage extends Message {
  final MessageMetadata metadata;
  final String content;
  final int overlay;

  InviteMessage(this.overlay, this.metadata, this.content);

  @override
  Widget getWidget(BuildContext context, Key key, int index) {
    return ChangeNotifierProvider.value(
        value: metadata,
        builder: (bcontext, child) {
          String inviteTarget;
          String inviteNick;
          String invite = content;

          if (content.length == TorV3ContactHandleLength) {
            inviteTarget = content;
            var targetContact = Provider.of<ProfileInfoState>(context).contactList.findContact(inviteTarget);
            inviteNick = targetContact == null ? content : targetContact.nickname;
          } else {
            var parts = content.toString().split("||");
            if (parts.length == 2) {
              try {
                var jsonObj = jsonDecode(utf8.fuse(base64).decode(parts[1].substring(5)));
                inviteTarget = jsonObj['GroupID'];
                inviteNick = jsonObj['GroupName'];
              } catch (e) {
                return MessageRow(const MalformedBubble(), index);
              }
            } else {
              return MessageRow(const MalformedBubble(), index);
            }
          }
          return MessageRow(InvitationBubble(overlay, inviteTarget, inviteNick, invite), index, key: key);
        });
  }

  @override
  Widget getPreviewWidget(BuildContext context, {BoxConstraints? constraints}) {
    return ChangeNotifierProvider.value(
        value: metadata,
        builder: (bcontext, child) {
          String inviteTarget;
          String inviteNick;
          String invite = content;
          if (content.length == TorV3ContactHandleLength) {
            inviteTarget = content;
            var targetContact = Provider.of<ProfileInfoState>(context).contactList.findContact(inviteTarget);
            inviteNick = targetContact == null ? content : targetContact.nickname;
          } else {
            var parts = content.toString().split("||");
            if (parts.length == 2) {
              try {
                var jsonObj = jsonDecode(utf8.fuse(base64).decode(parts[1].substring(5)));
                inviteTarget = jsonObj['GroupID'];
                inviteNick = jsonObj['GroupName'];
              } catch (e) {
                return const MalformedBubble();
              }
            } else {
              return const MalformedBubble();
            }
          }
          return InvitationBubble(overlay, inviteTarget, inviteNick, invite);
        });
  }

  @override
  MessageMetadata getMetadata() {
    return metadata;
  }
}
