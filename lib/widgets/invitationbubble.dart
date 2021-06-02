import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../model.dart';
import 'package:intl/intl.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../settings.dart';
import 'messagebubbledecorations.dart';

// Like MessageBubble but for displaying chat overlay 100/101 invitations
// Offers the user an accept/reject button if they don't have a matching contact already
// todo: Reject buttons currently aren't tracked and will reset when the message is reloaded
class InvitationBubble extends StatefulWidget {
  @override
  InvitationBubbleState createState() => InvitationBubbleState();
}

class InvitationBubbleState extends State<InvitationBubble> {
  bool rejected = false;
  FocusNode _focus = FocusNode();

  @override
  Widget build(BuildContext context) {
    var fromMe = Provider.of<MessageState>(context).senderOnion == Provider.of<ProfileInfoState>(context).onion;
    var isGroup = Provider.of<MessageState>(context).overlay == 101;
    var isAccepted = Provider.of<ProfileInfoState>(context).contactList.getContact(Provider.of<MessageState>(context).inviteTarget) != null;
    var prettyDate = "";
    var borderRadiousEh = 15.0;
    var myKey = Provider.of<MessageState>(context).profileOnion + "::" + Provider.of<MessageState>(context).contactHandle + "::" + Provider.of<MessageState>(context).messageIndex.toString();

    if (Provider.of<MessageState>(context).timestamp != null) {
      // user-configurable timestamps prolly ideal? #todo
      prettyDate = DateFormat.yMd().add_jm().format(Provider.of<MessageState>(context).timestamp);
    }

    // If the sender is not us, then we want to give them a nickname...
    var senderDisplayStr = "";
    if (!fromMe && Provider.of<MessageState>(context).senderOnion != null) {
      ContactInfoState? contact = Provider.of<ProfileInfoState>(context).contactList.getContact(Provider.of<MessageState>(context).senderOnion);
      if (contact != null) {
        senderDisplayStr = contact.nickname;
      } else {
        senderDisplayStr = Provider.of<MessageState>(context).senderOnion;
      }
    }

    var wdgSender = Center(
        widthFactor: 1,
        child: SelectableText(senderDisplayStr + '\u202F',
            style: TextStyle(fontSize: 9.0, color: fromMe ? Provider.of<Settings>(context).theme.messageFromMeTextColor() : Provider.of<Settings>(context).theme.messageFromOtherTextColor())));

    // todo: translations
    var wdgMessage = fromMe
        ? senderInviteChrome("You sent an invitation for", isGroup ? "a group" : Provider.of<MessageState>(context).message, myKey)
        : inviteChrome(isGroup ? AppLocalizations.of(context)!.inviteToGroup : "This is a contact suggestion for:", Provider.of<MessageState>(context).inviteNick,
            Provider.of<MessageState>(context).inviteTarget, myKey);

    Widget wdgDecorations;
    if (fromMe) {
      wdgDecorations = MessageBubbleDecoration(ackd: Provider.of<MessageState>(context).ackd, errored: Provider.of<MessageState>(context).error, fromMe: fromMe, prettyDate: prettyDate);
    } else if (isAccepted) {
      wdgDecorations = Text("Accepted!");
    } else if (this.rejected) {
      wdgDecorations = Text("Rejected.");
    } else {
      wdgDecorations = Center(
          widthFactor: 1,
          child: Row(children: [
            Padding(padding: EdgeInsets.all(5), child: TextButton(child: Text("Reject"), onPressed: _btnReject)),
            Padding(padding: EdgeInsets.all(5), child: TextButton(child: Text("Accept"), onPressed: _btnAccept)),
          ]));
    }

    return LayoutBuilder(builder: (context, constraints) {
      //print(constraints.toString()+", "+constraints.maxWidth.toString());
      return Center(
          widthFactor: 1.0,
          child: Container(
              decoration: BoxDecoration(
                color: fromMe ? Provider.of<Settings>(context).theme.messageFromMeBackgroundColor() : Provider.of<Settings>(context).theme.messageFromOtherBackgroundColor(),
                border:
                    Border.all(color: fromMe ? Provider.of<Settings>(context).theme.messageFromMeBackgroundColor() : Provider.of<Settings>(context).theme.messageFromOtherBackgroundColor(), width: 1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(borderRadiousEh),
                  topRight: Radius.circular(borderRadiousEh),
                  bottomLeft: fromMe ? Radius.circular(borderRadiousEh) : Radius.zero,
                  bottomRight: fromMe ? Radius.zero : Radius.circular(borderRadiousEh),
                ),
              ),
              child: Center(
                  widthFactor: 1.0,
                  child: Padding(
                      padding: EdgeInsets.all(9.0),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Center(widthFactor: 1, child: Padding(padding: EdgeInsets.all(4), child: Icon(Icons.group_add, size: 32))),
                        Center(
                            widthFactor: 1.0,
                            child: Column(
                                crossAxisAlignment: fromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                mainAxisAlignment: fromMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: fromMe ? [wdgMessage, wdgDecorations] : [wdgSender, wdgMessage, wdgDecorations])),
                      ])))));
    });
  }

  void _btnReject() {
    //todo: how should we track inline invite rejections?
    setState(() => this.rejected = true);
  }

  void _btnAccept() {
    var profileOnion = Provider.of<ProfileInfoState>(context, listen: false).onion;
    if (Provider.of<MessageState>(context, listen: false).overlay == 100) {
      final setPeerAttribute = {
        "EventType": "AddContact",
        "Data": {"ImportString": Provider.of<MessageState>(context, listen: false).message},
      };
      final setPeerAttributeJson = jsonEncode(setPeerAttribute);
      Provider.of<FlwtchState>(context, listen: false).cwtch.SendProfileEvent(profileOnion, setPeerAttributeJson);
    } else {
      Provider.of<FlwtchState>(context, listen: false).cwtch.ImportBundle(profileOnion, Provider.of<MessageState>(context, listen: false).message);
    }
  }

  // Construct an invite chrome for the sender
  Widget senderInviteChrome(String chrome, String targetName, String myKey) {
    return Center(
        widthFactor: 1,
        child: Row(children: [
          SelectableText(
            chrome,
            key: Key(myKey),
            focusNode: _focus,
            style: TextStyle(
              color: Provider.of<Settings>(context).theme.messageFromMeTextColor(),
            ),
            textAlign: TextAlign.left,
            textWidthBasis: TextWidthBasis.longestLine,
          ),
          SelectableText(
            targetName + '\u202F',
            key: Key(myKey),
            focusNode: _focus,
            style: TextStyle(
              color: Provider.of<Settings>(context).theme.messageFromMeTextColor(),
            ),
            textAlign: TextAlign.left,
            textWidthBasis: TextWidthBasis.longestLine,
          )
        ]));
  }

  // Construct an invite chrome
  Widget inviteChrome(String chrome, String targetName, String targetId, String myKey) {
    return Center(
        widthFactor: 1,
        child: Row(children: [
          SelectableText(
            chrome,
            key: Key(myKey),
            focusNode: _focus,
            style: TextStyle(
              color: Provider.of<Settings>(context).theme.messageFromOtherTextColor(),
            ),
            textAlign: TextAlign.left,
            textWidthBasis: TextWidthBasis.longestLine,
          ),
          SelectableText(
            targetName,
            key: Key(myKey),
            focusNode: _focus,
            style: TextStyle(color: Provider.of<Settings>(context).theme.messageFromOtherTextColor()),
            textAlign: TextAlign.left,
            textWidthBasis: TextWidthBasis.longestLine,
          )
        ]));
  }
}
