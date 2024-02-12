import 'package:flutter/cupertino.dart';

/// A "MessageDraft" structure that stores information about in-progress message drafts.
/// MessageDraft stores text, quoted replies, and attached images.
/// Only one draft is stored per conversation.
class MessageDraft extends ChangeNotifier {
  QuotedReference? _quotedReference;
  int? _inviteHandle;
  TextEditingController ctrlCompose = TextEditingController();

  static MessageDraft empty() {
    return MessageDraft();
  }

  bool isEmpty() {
    return (_quotedReference == null) || (messageText.isEmpty);
  }

  String get messageText => ctrlCompose.text;

  set messageText(String text) {
    ctrlCompose.text = text;
    notifyListeners();
  }

  set quotedReference(int index) {
    _quotedReference = QuotedReference(index);
    notifyListeners();
  }

  void attachInvite(int handle) {
    _inviteHandle = handle;
    notifyListeners();
  }

  int? getInviteHandle() {
    return _inviteHandle;
  }

  QuotedReference? getQuotedMessage() {
    return _quotedReference;
  }

  void clearQuotedReference() {
    _quotedReference = null;
    notifyListeners();
  }

  void clearDraft() {
    _quotedReference = null;
    ctrlCompose.clear();
    _inviteHandle = null;
    notifyListeners();
  }

  @override
  void dispose() {
    ctrlCompose.dispose();
    super.dispose();
  }

  void clearInvite() {
    _inviteHandle = null;
  }
}

/// A QuotedReference encapsulates the state of replied-to message.
class QuotedReference {
  int index;
  QuotedReference(this.index);
}
