import 'package:cwtch/main.dart';
import 'package:cwtch/models/message_draft.dart';
import 'package:cwtch/models/profile.dart';
import 'package:cwtch/models/redaction.dart';
import 'package:cwtch/themes/opaque.dart';
import 'package:cwtch/views/contactsview.dart';
import 'package:cwtch/widgets/messagerow.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'messagecache.dart';

enum ConversationNotificationPolicy {
  Default,
  OptIn,
  Never,
}

extension Nameable on ConversationNotificationPolicy {
  String toName(BuildContext context) {
    switch (this) {
      case ConversationNotificationPolicy.Default:
        return AppLocalizations.of(context)!.conversationNotificationPolicyDefault;
      case ConversationNotificationPolicy.OptIn:
        return AppLocalizations.of(context)!.conversationNotificationPolicyOptIn;
      case ConversationNotificationPolicy.Never:
        return AppLocalizations.of(context)!.conversationNotificationPolicyNever;
    }
  }
}

class ContactInfoState extends ChangeNotifier {
  final String profileOnion;
  final int identifier;
  final String onion;
  late String _nickname;
  late String _localNickname;

  late ConversationNotificationPolicy _notificationPolicy;

  late bool _accepted;
  late bool _blocked;
  late String _status;
  late String _imagePath;
  late String _defaultImagePath;
  late String _savePeerHistory;
  late int _unreadMessages = 0;
  late int _totalMessages = 0;
  late DateTime _lastMessageReceivedTime; // last time we received a message, for sorting
  late DateTime _lastMessageSentTime; // last time a message reported being sent, for display
  late Map<String, GlobalKey<MessageRowState>> keys;
  int _newMarkerMsgIndex = -1;
  late MessageCache messageCache;
  ItemScrollController messageScrollController = ItemScrollController();

  // todo: a nicer way to model contacts, groups and other "entities"
  late bool _isGroup;
  String? _server;
  late bool _archived;
  late bool _pinned;

  int _antispamTickets = 0;
  String? _acnCircuit;
  MessageDraft _messageDraft = MessageDraft.empty();

  var _hoveredIndex = -1;
  var _pendingScroll = -1;

  DateTime _lastRetryTime = DateTime.now();
  DateTime loaded = DateTime.now();

  List<ContactEvent> contactEvents = List.empty(growable: true);

  ContactInfoState(
    this.profileOnion,
    this.identifier,
    this.onion, {
    nickname = "",
    localNickname = "",
    isGroup = false,
    accepted = false,
    blocked = false,
    status = "",
    imagePath = "",
    defaultImagePath = "",
    savePeerHistory = "DeleteHistoryConfirmed",
    numMessages = 0,
    numUnread = 0,
    lastMessageTime,
    server,
    archived = false,
    notificationPolicy = "ConversationNotificationPolicy.Default",
    pinned = false,
  }) {
    _nickname = nickname;
    _localNickname = localNickname;
    _isGroup = isGroup;
    _accepted = accepted;
    _blocked = blocked;
    _status = status;
    _imagePath = imagePath;
    _defaultImagePath = defaultImagePath;
    _totalMessages = numMessages;
    _unreadMessages = numUnread;
    _savePeerHistory = savePeerHistory;
    _lastMessageReceivedTime = lastMessageTime ?? DateTime.fromMillisecondsSinceEpoch(0);
    _lastMessageSentTime = _lastMessageReceivedTime;
    _server = server;
    _archived = archived;
    _notificationPolicy = notificationPolicyFromString(notificationPolicy);
    messageCache = MessageCache(_totalMessages);
    _pinned = pinned;
    keys = <String, GlobalKey<MessageRowState>>{};
  }

  String get nickname {
    if (_localNickname != "") {
      return _localNickname;
    }
    return _nickname;
  }

  String get savePeerHistory => _savePeerHistory;

  String? get acnCircuit => _acnCircuit;

  MessageDraft get messageDraft => _messageDraft;

  DateTime get lastRetryTime => _lastRetryTime;
  set lastRetryTime(DateTime lastRetryTime) {
    _lastRetryTime = lastRetryTime;
    notifyListeners();
  }

  set antispamTickets(int antispamTickets) {
    _antispamTickets = antispamTickets;
    notifyListeners();
  }

  int get antispamTickets => _antispamTickets;

  set acnCircuit(String? acnCircuit) {
    _acnCircuit = acnCircuit;
    notifyListeners();
  }

  // Indicated whether the conversation is archived, in which case it will
  // be moved to the very bottom of the active conversations list until
  // new messages appear
  set isArchived(bool archived) {
    _archived = archived;
    notifyListeners();
  }

  bool get isArchived => _archived;

  set savePeerHistory(String newVal) {
    _savePeerHistory = newVal;
    notifyListeners();
  }

  set nickname(String newVal) {
    _nickname = newVal;
    notifyListeners();
  }

  set localNickname(String newVal) {
    _localNickname = newVal;
    notifyListeners();
  }

  bool get isGroup => _isGroup;

  set isGroup(bool newVal) {
    _isGroup = newVal;
    notifyListeners();
  }

  bool get isBlocked => _blocked;

  bool get isInvitation => !_blocked && !_accepted;

  set accepted(bool newVal) {
    _accepted = newVal;
    notifyListeners();
  }

  set blocked(bool newVal) {
    _blocked = newVal;
    notifyListeners();
  }

  String get status => _status;

  set status(String newVal) {
    _status = newVal;
    contactEvents.add(ContactEvent("Update Peer Status Received: $newVal"));
    notifyListeners();
  }

  set messageDraft(MessageDraft newVal) {
    _messageDraft = newVal;
    notifyListeners();
  }

  void notifyMessageDraftUpdate() {
    notifyListeners();
  }

  void selected() {
    _newMarkerMsgIndex = _unreadMessages - 1;
    _unreadMessages = 0;
  }

  void unselected() {
    _newMarkerMsgIndex = -1;
  }

  int get unreadMessages => _unreadMessages;

  set unreadMessages(int newVal) {
    _unreadMessages = newVal;
    notifyListeners();
  }

  int get newMarkerMsgIndex {
    return _newMarkerMsgIndex;
  }

  int get totalMessages => _totalMessages;

  set totalMessages(int newVal) {
    _totalMessages = newVal;
    messageCache.storageMessageCount = newVal;
    notifyListeners();
  }

  String get imagePath {
    // don't show custom images for blocked contacts..
    if (!isBlocked) {
      return _imagePath;
    }
    return defaultImagePath;
  }

  set imagePath(String newVal) {
    _imagePath = newVal;
    notifyListeners();
  }

  String get defaultImagePath => _defaultImagePath;

  set defaultImagePath(String newVal) {
    _defaultImagePath = newVal;
    notifyListeners();
  }

  // This is last message received time (local) and to be used for sorting only
  // for instance, group sync, we want to pop to the top, so we set to time.Now() for new messages
  // but it should not be used for display
  DateTime get lastMessageReceivedTime => _lastMessageReceivedTime;

  set lastMessageReceivedTime(DateTime newVal) {
    _lastMessageReceivedTime = newVal;
    notifyListeners();
  }

  // This is last message sent time and is based on message reports of sent times
  // this can be used to display in the contact list a last time a message was received
  DateTime get lastMessageSentTime => _lastMessageSentTime;
  set lastMessageSentTime(DateTime newVal) {
    _lastMessageSentTime = newVal;
    notifyListeners();
  }

  // we only allow callers to fetch the server
  String? get server => _server;

  bool isOnline() {
    if (isGroup == true) {
      // We now have an out of sync warning so we will mark these as online...
      return status == "Authenticated" || status == "Synced";
    } else {
      return status == "Authenticated";
    }
  }

  bool canSend() {
    if (isGroup == true) {
      // We now have an out of sync warning so we will mark these as online...
      return status == "Synced" && antispamTickets > 0;
    } else {
      return isOnline();
    }
  }

  ConversationNotificationPolicy get notificationsPolicy => _notificationPolicy;

  set notificationsPolicy(ConversationNotificationPolicy newVal) {
    _notificationPolicy = newVal;
    notifyListeners();
  }

  GlobalKey<MessageRowState> getMessageKey(int conversation, int message) {
    String index = "c: $conversation m:$message";
    if (keys[index] == null) {
      keys[index] = GlobalKey<MessageRowState>();
    }
    GlobalKey<MessageRowState> ret = keys[index]!;
    return ret;
  }

  GlobalKey<MessageRowState>? getMessageKeyOrFail(int conversation, int message) {
    String index = "c: $conversation m:$message";

    if (keys[index] == null) {
      return null;
    }
    GlobalKey<MessageRowState> ret = keys[index]!;
    return ret;
  }

  void newMessage(int identifier, int messageID, DateTime timestamp, String senderHandle, String senderImage, bool isAuto, String data, String contenthash, bool selectedConversation) {
    if (!selectedConversation) {
      unreadMessages++;
    }
    if (_newMarkerMsgIndex == -1) {
      if (!selectedConversation) {
        _newMarkerMsgIndex = 0;
      }
    } else {
      _newMarkerMsgIndex++;
    }

    _lastMessageReceivedTime = timestamp;
    _lastMessageSentTime = timestamp;
    messageCache.addNew(profileOnion, identifier, messageID, timestamp, senderHandle, senderImage, isAuto, data, contenthash);
    totalMessages += 1;

    // We only ever see messages from authenticated peers.
    // If the contact is marked as offline then override this - can happen when the contact is removed from the front
    // end during syncing.
    if (isOnline() == false) {
      status = "Authenticated";
    }
    notifyListeners();
  }

  void ackCache(int messageID) {
    messageCache.ackCache(messageID);
    notifyListeners();
  }

  void errCache(int messageID) {
    messageCache.errCache(messageID);
    notifyListeners();
  }

  static ConversationNotificationPolicy notificationPolicyFromString(String val) {
    switch (val) {
      case "ConversationNotificationPolicy.Default":
        return ConversationNotificationPolicy.Default;
      case "ConversationNotificationPolicy.OptIn":
        return ConversationNotificationPolicy.OptIn;
      case "ConversationNotificationPolicy.Never":
        return ConversationNotificationPolicy.Never;
    }
    return ConversationNotificationPolicy.Never;
  }

  bool get pinned {
    return _pinned;
  }

  // Pin the conversation to the top of the conversation list
  // Requires caller tree to contain a FlwtchState and ProfileInfoState provider.
  void pin(context) {
    _pinned = true;
    var profileHandle = Provider.of<ProfileInfoState>(context, listen: false).onion;
    Provider.of<FlwtchState>(context, listen: false).cwtch.SetConversationAttribute(profileHandle, identifier, "profile.pinned", "true");
    notifyListeners();
  }

  // Unpin the conversation from the top of the conversation list
  // Requires caller tree to contain a FlwtchState and ProfileInfoState provider.
  void unpin(context) {
    _pinned = false;
    var profileHandle = Provider.of<ProfileInfoState>(context, listen: false).onion;
    Provider.of<FlwtchState>(context, listen: false).cwtch.SetConversationAttribute(profileHandle, identifier, "profile.pinned", "false");
    notifyListeners();
  }

  // returns true only if the conversation has been accepted, and has not been blocked
  bool isAccepted() {
    return _accepted && !_blocked;
  }

  String summary = "";
  void updateSummaryEvent(String summary) {
    this.summary += summary;
    notifyListeners();
  }

  void updateTranslationEvent(int messageID, String translation) {
    messageCache.updateTranslationEvent(messageID, translation);
    notifyListeners();
  }

  // Contact Attributes. Can be set in Profile Edit View...
  List<String?> attributes = [null, null, null];
  void setAttribute(int i, String? value) {
    attributes[i] = value;
    notifyListeners();
  }

  ProfileStatusMenu availabilityStatus = ProfileStatusMenu.available;
  void setAvailabilityStatus(String status) {
    switch (status) {
      case "available":
        availabilityStatus = ProfileStatusMenu.available;
        break;
      case "busy":
        availabilityStatus = ProfileStatusMenu.busy;
        break;
      case "away":
        availabilityStatus = ProfileStatusMenu.away;
        break;
      default:
        ProfileStatusMenu.available;
    }
    notifyListeners();
  }

  Color getBorderColor(OpaqueThemeType theme) {
    if (isBlocked) {
      return theme.portraitBlockedBorderColor;
    }
    if (isOnline()) {
      switch (availabilityStatus) {
        case ProfileStatusMenu.available:
          return theme.portraitOnlineBorderColor;
        case ProfileStatusMenu.away:
          return theme.portraitOnlineAwayColor;
        case ProfileStatusMenu.busy:
          return theme.portraitOnlineBusyColor;
        default:
          // noop not a valid status...
          break;
      }
    }
    return theme.portraitOfflineBorderColor;
  }

  String augmentedNickname(BuildContext context) {
    var nick = redactedNick(context, onion, nickname);
    return nick + (availabilityStatus == ProfileStatusMenu.available ? "" : " (${statusString(context)})");
  }

  // Never use this for message lookup - can be a non-indexed value
  // e.g. -1
  int get hoveredIndex => _hoveredIndex;
  set hoveredIndex(int newVal) {
    _hoveredIndex = newVal;
    notifyListeners();
  }

  int get pendingScroll => _pendingScroll;
  set pendingScroll(int newVal) {
    _pendingScroll = newVal;
    notifyListeners();
  }

  String statusString(BuildContext context) {
    switch (availabilityStatus) {
      case ProfileStatusMenu.available:
        return AppLocalizations.of(context)!.availabilityStatusAvailable;
      case ProfileStatusMenu.away:
        return AppLocalizations.of(context)!.availabilityStatusAway;
      case ProfileStatusMenu.busy:
        return AppLocalizations.of(context)!.availabilityStatusBusy;
      default:
        throw UnimplementedError("not a valid status");
    }
  }
}

class ContactEvent {
  String summary;
  late DateTime timestamp;
  ContactEvent(this.summary) {
    timestamp = DateTime.now();
  }
}
