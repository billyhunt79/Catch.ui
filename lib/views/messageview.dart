import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/views/peersettingsview.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import '../opaque.dart';
import '../settings.dart';
import '../widgets/messagelist.dart';
import 'groupsettingsview.dart';

class MessageView extends StatefulWidget {
  @override
  _MessageViewState createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  final ctrlrCompose = TextEditingController();
  final focusNode = FocusNode();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Provider.of<ContactInfoState>(context, listen: false).unreadMessages > 0) {
      Provider.of<ContactInfoState>(context, listen: false).unreadMessages = 0;
    }
  }

  @override
  void dispose() {
    focusNode.dispose();
    ctrlrCompose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Provider.of<ContactInfoState>(context).nickname),
        actions: [
          IconButton(icon: Icon(Icons.chat), onPressed: _pushContactSettings),
          IconButton(icon: Icon(Icons.list), onPressed: _pushContactSettings),
          IconButton(icon: Icon(Icons.push_pin), onPressed: _pushContactSettings),
          IconButton(icon: Icon(Icons.settings), onPressed: _pushContactSettings),
          IconButton(icon: Icon(Icons.bug_report_outlined), onPressed: _debugResetContact),
        ],
      ),
      body: Padding(padding: EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 108.0), child: MessageList()),
      bottomSheet: _buildComposeBox(),
    );
  }

  void _debugResetContact() {
    Provider.of<FlwtchState>(context, listen: false)
        .cwtch
        .DebugResetContact(Provider.of<ContactInfoState>(context, listen: false).profileOnion, Provider.of<ContactInfoState>(context, listen: false).onion);
  }

  void _pushContactSettings() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext bcontext) {
        if (Provider.of<ContactInfoState>(context, listen: false).isGroup) {
          return MultiProvider(
            providers: [ChangeNotifierProvider.value(value: Provider.of<ContactInfoState>(context))],
            child: GroupSettingsView(),
          );
        } else {
          return MultiProvider(
            providers: [ChangeNotifierProvider.value(value: Provider.of<ContactInfoState>(context))],
            child: PeerSettingsView(),
          );
        }
      },
    ));
  }

  void _sendMessage([String ignoredParam]) {
    ChatMessage cm = new ChatMessage(o: 1, d: ctrlrCompose.value.text);
    Provider.of<FlwtchState>(context, listen: false)
        .cwtch
        .SendMessage(Provider.of<ContactInfoState>(context, listen: false).profileOnion, Provider.of<ContactInfoState>(context, listen: false).onion, jsonEncode(cm));
    ctrlrCompose.clear();
    focusNode.requestFocus();
    if (Provider.of<ContactInfoState>(context, listen: false).isGroup == false) {
      Provider.of<ContactInfoState>(context, listen: false).totalMessages++;
    }
  }

  Widget _buildComposeBox() {
    return Container(
      color: Provider.of<Settings>(context).theme.backgroundMainColor(),
      height: 100,
      padding: EdgeInsets.all(8.0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              key: Key('txtCompose'),
              controller: ctrlrCompose,
              focusNode: focusNode,
              textInputAction: TextInputAction.send,
              onSubmitted: _sendMessage,
          )),
          SizedBox(
            width: 90,
            height: 80,
            child: Column(children: <Widget>[
              Padding(
                  padding: EdgeInsets.fromLTRB(2, 2, 2, 2),
                  child: ElevatedButton(
                    child: Icon(Icons.send, color: Provider.of<Settings>(context).theme.mainTextColor()),
                    style: ButtonStyle(
                      fixedSize: MaterialStateProperty.all(Size(86, 40)),
                      backgroundColor: MaterialStateProperty.all(Provider.of<Settings>(context).theme.defaultButtonColor()),
                    ),
                    onPressed: _sendMessage,
                  )),
              Row(children: <Widget>[
                Padding(
                    padding: EdgeInsets.all(2),
                    child: SizedBox(
                        width: 41,
                        child: ElevatedButton(
                          child: Icon(Icons.emoji_emotions_outlined, color: Provider.of<Settings>(context).theme.mainTextColor()),
                          style: ButtonStyle(
                            fixedSize: MaterialStateProperty.all(Size(41, 40)),
                            backgroundColor: MaterialStateProperty.all(Provider.of<Settings>(context).theme.defaultButtonColor()),
                          ),
                          onPressed: placeHolder,
                        ))),
                Padding(
                    padding: EdgeInsets.all(2),
                    child: SizedBox(
                        width: 41,
                        child: ElevatedButton(
                          child: Icon(Icons.attach_file, color: Provider.of<Settings>(context).theme.mainTextColor()),
                          style: ButtonStyle(
                            fixedSize: MaterialStateProperty.all(Size(41, 40)),
                            backgroundColor: MaterialStateProperty.all(Provider.of<Settings>(context).theme.defaultButtonColor()),
                          ),
                          onPressed: placeHolder,
                        ))),
              ])
            ]),
          ),
        ],
      ),
    );
  }

  void placeHolder() => {};
}
