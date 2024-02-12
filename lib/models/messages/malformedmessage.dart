import 'package:cwtch/models/message.dart';
import 'package:cwtch/widgets/malformedbubble.dart';
import 'package:cwtch/widgets/messagerow.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class MalformedMessage extends Message {
  final MessageMetadata metadata;
  MalformedMessage(this.metadata);

  @override
  Widget getWidget(BuildContext context, Key key, int index) {
    return ChangeNotifierProvider.value(
        value: metadata,
        builder: (context, child) {
          return MessageRow(const MalformedBubble(), index, key: key);
        });
  }

  @override
  Widget getPreviewWidget(BuildContext context, {BoxConstraints? constraints}) {
    return ChangeNotifierProvider.value(
        value: metadata,
        builder: (bcontext, child) {
          return const MalformedBubble();
        });
  }

  @override
  MessageMetadata getMetadata() {
    return metadata;
  }
}
