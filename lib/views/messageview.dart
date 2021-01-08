import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';

class MessageView extends StatefulWidget {
  const MessageView({Key key, this.flwtch, this.profileOnion, this.conversationHandle}) : super(key: key);
  final GlobalKey<FlwtchState> flwtch;
  final String profileOnion;
  final String conversationHandle;

  @override
  _MessageViewState createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  int conversationNumMessages = 0;
  Timer timer;

  @override
  Widget build(BuildContext context) {
    return _buildMessageView(context);
  }

  Widget _buildMessageView(BuildContext context) {
    var numMessagesC = Provider.of<FlwtchState>(context).library.lookup<NativeFunction<get_int_from_str_str_function>>("NumMessages");
    // ignore: non_constant_identifier_names
    final NumMessages = numMessagesC.asFunction<GetIntFromStrStrFn>();
    var getMessageC = Provider.of<FlwtchState>(context).library.lookup<NativeFunction<get_json_blob_from_str_str_int_function>>("GetMessage");
    // ignore: non_constant_identifier_names
    final GetMessage = getMessageC.asFunction<GetJsonBlobFromStrStrIntFn>();

    _updateMessageCount(context, NumMessages);
    if (timer == null) {
      timer = Timer.periodic(Duration(seconds: 1), (Timer t) {
        print("tick");
        _updateMessageCount(context, NumMessages);
      });
    }


    return ProxyProvider0(
        update: (_, __) => MessageCounter(conversationNumMessages),
        child: ListView.builder(
      itemCount: conversationNumMessages,
      itemBuilder: (context, index) {
        Pointer<Utf8> jsonMessageBytes = GetMessage(
            Utf8.toUtf8(widget.profileOnion), widget.profileOnion.length,
            Utf8.toUtf8(widget.conversationHandle), widget.conversationHandle.length,
            index);
        String jsonMessage = Utf8.fromUtf8(jsonMessageBytes);
        //print(jsonMessage);
        dynamic messageWrapper = jsonDecode(jsonMessage);
        dynamic message = jsonDecode(messageWrapper['Message']);

        return ListTile(
            title: Text(message['d']),
            subtitle: Row(
              children: [Text(messageWrapper['Timestamp']), messageWrapper['Acknowledged'] ? Icon(Icons.check_circle_outline) : Icon(Icons.hourglass_bottom_outlined)],
            ));
      },
    ));
  }

  Future _updateMessageCount(BuildContext context, GetIntFromStrStrFn cfn) async {
    if (!mounted) {
      if (timer != null && timer.isActive) timer.cancel();
      return;
    }

    setState(() {
      conversationNumMessages = cfn(
        Utf8.toUtf8(widget.profileOnion), widget.profileOnion.length,
        Utf8.toUtf8(widget.conversationHandle),
        widget.conversationHandle.length,
      );
    });
  }
}

class MessageCounter {
  MessageCounter(this.x);
  int x = 0;
}