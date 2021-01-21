import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';
import '../opaque.dart';

class MessageList extends StatefulWidget {
  final ProfileModel profile;
  final String conversationHandle;

  const MessageList({Key key, this.profile, this.conversationHandle}) : super(key: key);

  @override
  _MessageListState createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  int conversationNumMessages = 0;
  Timer timer;

  @override
  Widget build(BuildContext context) {
    var numMessagesC = Provider.of<FlwtchState>(context).cwtchAPI.library.lookup<NativeFunction<get_int_from_str_str_function>>("NumMessages");
    // ignore: non_constant_identifier_names
    final NumMessages = numMessagesC.asFunction<GetIntFromStrStrFn>();
    var getMessageC = Provider.of<FlwtchState>(context).cwtchAPI.library.lookup<NativeFunction<get_json_blob_from_str_str_int_function>>("GetMessage");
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
                Utf8.toUtf8(widget.profile.onion), widget.profile.onion.length,
                Utf8.toUtf8(widget.conversationHandle), widget.conversationHandle.length,
                index);
            String jsonMessage = Utf8.fromUtf8(jsonMessageBytes);
            //print(jsonMessage);
            dynamic messageWrapper = jsonDecode(jsonMessage);
            dynamic message = jsonDecode(messageWrapper['Message']);


            return Padding(
              padding: EdgeInsets.all(5.0),
              child: Container(
                color: Opaque.current().messageFromOtherBackgroundColor(),
                decoration: BoxDecoration(
                  border: Border.all(color: Opaque.current().messageFromOtherBackgroundColor(), width: 1),
                  borderRadius: BorderRadius.all(
                    Radius.circular(15.0),
                  ),
                ),
                child: ListTile(
                  title: Text(
                    message['d'],
                    textAlign: TextAlign.left,
                  ),
                  subtitle: Row(
                    children: [Text(messageWrapper['Timestamp']), messageWrapper['Acknowledged'] ? Icon(Icons.check_circle_outline, color: Opaque.current().mainTextColor()) : Icon(Icons.hourglass_bottom_outlined, color: Opaque.current().mainTextColor())],
                  ),
                ),
              ),
            );



            return ListTile(
              title: Text(message['d']),
              subtitle: Row(
                children: [Text(messageWrapper['Timestamp']), messageWrapper['Acknowledged'] ? Icon(Icons.check_circle_outline) : Icon(Icons.hourglass_bottom_outlined)],
              ),
              tileColor: Opaque.current().messageFromOtherBackgroundColor(),
            );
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
        Utf8.toUtf8(widget.profile.onion), widget.profile.onion.length,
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