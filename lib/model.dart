import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_app/models/servers.dart';
import 'package:flutter_app/widgets/messagebubble.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:collection';

import 'cwtch/cwtch.dart';
import 'main.dart';

////////////////////
///   UI State   ///
////////////////////

//todo: delete
class ProfileModel {
  String onion;
  String nickname;
  String creationDate;
  String imagePath;
  HashMap<String, ContactModel> contacts;
}

//todo: delete
class ContactModel {
  String onion;
  String nickname;
  bool isGroup;
  bool isInvitation;
  bool isBlocked;
  String status;
  String imagePath;

  ContactModel({this.onion, this.nickname, this.status, this.isInvitation, this.isBlocked, this.imagePath});
}

class ChatMessage {
  final int o;
  final String d;

  ChatMessage({this.o, this.d});

  ChatMessage.fromJson(Map<String, dynamic> json)
      : o = json['o'],
        d = json['d'];

  Map<String, dynamic> toJson() => {
        'o': o,
        'd': d,
      };
}

///////////////////
///  Providers  ///
///////////////////

class ProfileListState extends ChangeNotifier {
  List<ProfileInfoState> _profiles = [];
  int get num => _profiles.length;

  void addAll(Iterable<ProfileInfoState> newProfiles) {
    _profiles.addAll(newProfiles);
    notifyListeners();
  }

  void add(ProfileInfoState newProfile) {
    _profiles.add(newProfile);
    notifyListeners();
  }

  List<ProfileInfoState> get profiles => _profiles.sublist(0); //todo: copy?? dont want caller able to bypass changenotifier

  ProfileInfoState getProfile(String onion) {
    int idx = _profiles.indexWhere((element) => element.onion == onion);
    return idx >= 0 ? _profiles[idx] : null;
  }
}

class ContactListState extends ChangeNotifier {
  List<ContactInfoState> _contacts = [];
  String _filter;
  int get num => _contacts.length;
  int get numFiltered => isFiltered ? filteredList().length : num;
  bool get isFiltered => _filter != null && _filter != "";
  String get filter => _filter;
  set filter(String newVal) {
    _filter = newVal;
    notifyListeners();
  }

  List<ContactInfoState> filteredList() {
    if (!isFiltered) return contacts;
    return _contacts.where((ContactInfoState c) => c.onion.contains(_filter) || (c.nickname != null && c.nickname.contains(_filter))).toList();
  }

  void addAll(Iterable<ContactInfoState> newContacts) {
    _contacts.addAll(newContacts);
    notifyListeners();
  }

  void add(ContactInfoState newContact) {
    _contacts.add(newContact);
    notifyListeners();
  }

  void resort() {
    _contacts.sort((ContactInfoState a, ContactInfoState b) {
      // return -1 = a first in list
      // return 1 = b first in list
      // blocked contacts last
      if (a.isBlocked == true && b.isBlocked != true) return 1;
      if (a.isBlocked != true && b.isBlocked == true) return -1;
      // special sorting for contacts with no messages in either history
      if (a.lastMessageTime.millisecondsSinceEpoch == 0 && b.lastMessageTime.millisecondsSinceEpoch == 0) {
        // online contacts first
        if (a.isOnline() && !b.isOnline()) return -1;
        if (!a.isOnline() && b.isOnline()) return 1;
        // finally resort to onion
        return a.onion.toString().compareTo(b.onion.toString());
      }
      // finally... most recent history first
      if (a.lastMessageTime.millisecondsSinceEpoch == 0) return 1;
      if (b.lastMessageTime.millisecondsSinceEpoch == 0) return -1;
      return b.lastMessageTime.compareTo(a.lastMessageTime);
    });
    //<todo> if(changed) {
    notifyListeners();
    //} </todo>
  }

  void updateLastMessageTime(String forOnion, DateTime newVal) {
    var contact = getContact(forOnion);
    if (contact == null) return;

    contact.lastMessageTime = newVal;
    resort();
  }

  List<ContactInfoState> get contacts => _contacts.sublist(0); //todo: copy?? dont want caller able to bypass changenotifier

  ContactInfoState getContact(String onion) {
    int idx = _contacts.indexWhere((element) => element.onion == onion);
    return idx >= 0 ? _contacts[idx] : null;
  }
}

class ProfileInfoState extends ChangeNotifier {
  ContactListState _contacts = ContactListState();
  ServerListState _servers = ServerListState();
  final String onion;
  String _nickname = "";
  String _imagePath = "";
  int _unreadMessages = 0;
  bool _online = false;

  ProfileInfoState({
    this.onion,
    nickname = "",
    imagePath = "",
    unreadMessages = 0,
    contactsJson = "",
    serversJson = "",
    online = false,
  }) {
    this._nickname = nickname;
    this._imagePath = imagePath;
    this._unreadMessages = unreadMessages;
    this._online = online;

    if (contactsJson != null && contactsJson != "" && contactsJson != "null") {
      List<dynamic> contacts = jsonDecode(contactsJson);
      this._contacts.addAll(contacts.map((contact) {
        return ContactInfoState(this.onion, contact["onion"],
            nickname: contact["name"],
            status: contact["status"],
            imagePath: contact["picture"],
            isBlocked: contact["authorization"] == "blocked",
            isInvitation: contact["authorization"] == "unknown",
            savePeerHistory: contact["saveConversationHistory"],
            numMessages: contact["numMessages"],
            numUnread: contact["numUnread"],
            isGroup: contact["isGroup"],
            server: contact["groupServer"],
            lastMessageTime: DateTime.fromMillisecondsSinceEpoch(1000 * int.parse(contact["lastMsgTime"])));
      }));

      // dummy set to invoke sort-on-load
      if (this._contacts.num > 0) {
        this._contacts.updateLastMessageTime(this._contacts._contacts.first.onion, this._contacts._contacts.first.lastMessageTime);
      }
    }

    this.replaceServers(serversJson);
  }

  // Parse out the server list json into our server info state struct...
  void replaceServers(String serversJson) {
    if (serversJson != null && serversJson != "" && serversJson != "null") {
      print("got servers $serversJson");
      List<dynamic> servers = jsonDecode(serversJson);
      this._servers.replace(servers.map((server) {
        // TODO Keys...
        return ServerInfoState(onion: server["onion"], status: server["status"]);
      }));
    }
  }

  //  Getters and Setters for Online Status
  bool get isOnline => this._online;
  set isOnline(bool newValue) {
    this._online = newValue;
    notifyListeners();
  }

  String get nickname => this._nickname;
  set nickname(String newValue) {
    this._nickname = newValue;
    notifyListeners();
  }

  String get imagePath => this._imagePath;
  set imagePath(String newVal) {
    this._imagePath = newVal;
    notifyListeners();
  }

  int get unreadMessages => this._unreadMessages;
  set unreadMessages(int newVal) {
    this._unreadMessages = newVal;
    notifyListeners();
  }

  // Remove a contact from a list. Currently only used when rejecting a group invitation.
  // Eventually will also be used for other removals.
  void removeContact(String handle) {
    int idx = this.contactList._contacts.indexWhere((element) => element.onion == handle);
    this.contactList._contacts.removeAt(idx);
    notifyListeners();
  }

  ContactListState get contactList => this._contacts;
  ServerListState get serverList => this._servers;

  @override
  void dispose() {
    super.dispose();
    print("profileinfostate.dispose()");
  }
}

class ContactInfoState extends ChangeNotifier {
  final String profileOnion;
  final String onion;
  String _nickname;

  bool _isInvitation;
  bool _isBlocked;
  String _status;
  String _imagePath;
  String _savePeerHistory;
  int _unreadMessages = 0;
  int _totalMessages = 0;
  DateTime _lastMessageTime;
  Map<String, GlobalKey> keys;

  // todo: a nicer way to model contacts, groups and other "entities"
  bool _isGroup;
  String _server;

  ContactInfoState(
    this.profileOnion,
    this.onion, {
    nickname = "",
    isGroup = false,
    isInvitation = false,
    isBlocked = false,
    status = "",
    imagePath = "",
    savePeerHistory = "DeleteHistoryConfirmed",
    numMessages = 0,
    numUnread = 0,
    lastMessageTime,
    server = "",
  }) {
    this._nickname = nickname;
    this._isGroup = isGroup;
    this._isInvitation = isInvitation;
    this._isBlocked = isBlocked;
    this._status = status;
    this._imagePath = imagePath;
    this._totalMessages = numMessages;
    this._unreadMessages = numUnread;
    this._savePeerHistory = savePeerHistory;
    this._lastMessageTime = lastMessageTime;
    this._server = server;
    keys = Map<String, GlobalKey>();
  }

  get nickname => this._nickname;

  get savePeerHistory => this._savePeerHistory;
  set savePeerHistory(String newVal) {
    this._savePeerHistory = newVal;
    notifyListeners();
  }

  set nickname(String newVal) {
    this._nickname = newVal;
    notifyListeners();
  }

  get isGroup => this._isGroup;
  set isGroup(bool newVal) {
    this._isGroup = newVal;
    notifyListeners();
  }

  get isBlocked => this._isBlocked;
  set isBlocked(bool newVal) {
    this._isBlocked = newVal;
    notifyListeners();
  }

  get isInvitation => this._isInvitation;
  set isInvitation(bool newVal) {
    this._isInvitation = newVal;
    notifyListeners();
  }

  get status => this._status;
  set status(String newVal) {
    this._status = newVal;
    notifyListeners();
  }

  get unreadMessages => this._unreadMessages;
  set unreadMessages(int newVal) {
    this._unreadMessages = newVal;
    notifyListeners();
  }

  get totalMessages => this._totalMessages;
  set totalMessages(int newVal) {
    this._totalMessages = newVal;
    notifyListeners();
  }

  get imagePath => this._imagePath;
  set imagePath(String newVal) {
    this._imagePath = newVal;
    notifyListeners();
  }

  get lastMessageTime => this._lastMessageTime;
  set lastMessageTime(DateTime newVal) {
    this._lastMessageTime = newVal;
    notifyListeners();
  }

  // we only allow callers to fetch the server
  get server => this._server;

  bool isOnline() {
    if (this.isGroup == true) {
      return this.status == "Synced";
    } else {
      return this.status == "Authenticated";
    }
  }

  GlobalKey<MessageBubbleState> getMessageKey(String index) {
    if (keys[index] == null) {
      keys[index] = GlobalKey<MessageBubbleState>();
    }
    return keys[index];
  }
}

class MessageState extends ChangeNotifier {
  final String profileOnion;
  final String contactHandle;
  final int messageIndex;
  String _message;
  int _overlay;
  String _inviteTarget;
  String _inviteNick;
  DateTime _timestamp;
  String _senderOnion;
  String _senderImage;
  String _signature = "";
  bool _ackd = false;
  bool _error = false;
  bool _loaded = false;
  bool _malformed = false;

  MessageState({
    BuildContext context,
    this.profileOnion,
    this.contactHandle,
    this.messageIndex,
  }) {
    this._senderOnion = profileOnion;
    tryLoad(context);
  }

  get message => this._message;
  get overlay => this._overlay;
  get timestamp => this._timestamp;
  get ackd => this._ackd;
  get error => this._error;
  get malformed => this._malformed;
  get senderOnion => this._senderOnion;
  get senderImage => this._senderImage;
  get loaded => this._loaded;
  get signature => this._signature;
  get isInvite => this.overlay == 100 || this.overlay == 101;
  get inviteTarget => this._inviteTarget;
  get inviteNick => this._inviteNick;

  set ackd(bool newVal) {
    this._ackd = newVal;
    notifyListeners();
  }

  set error(bool newVal) {
    this._error = newVal;
    notifyListeners();
  }

  void tryLoad(BuildContext context) {
    Provider.of<FlwtchState>(context, listen: false).cwtch.GetMessage(profileOnion, contactHandle, messageIndex).then((jsonMessage) {
      try {
        dynamic messageWrapper = jsonDecode(jsonMessage);
        if (messageWrapper['Message'] == null || messageWrapper['Message'] == '' || messageWrapper['Message'] == '{}') {
          this._senderOnion = profileOnion;
          //todo: remove once sent group messages are prestored
          Future.delayed(const Duration(milliseconds: 2), () {
            tryLoad(context);
          });
          return;
        }
        dynamic message = jsonDecode(messageWrapper['Message']);
        this._message = message['d'];
        this._overlay = int.parse(message['o'].toString());
        this._timestamp = DateTime.tryParse(messageWrapper['Timestamp']);
        this._senderOnion = messageWrapper['PeerID'];
        this._senderImage = messageWrapper['ContactImage'];

        // If this is a group, store the signature
        if (contactHandle.length == 32) {
          this._signature = messageWrapper['Signature'];
        }

        // if this is an invite, get the contact handle
        if (this.isInvite) {
          if (message['d'].toString().length == 56) {
            this._inviteTarget = message['d'];
            var targetContact = Provider.of<ProfileInfoState>(context).contactList.getContact(this._inviteTarget);
            this._inviteNick = targetContact == null ? message['d'] : targetContact.nickname;
          } else {
            var parts = message['d'].toString().split("||");
            if (parts.length == 2) {
              print("jsondecoding: " + utf8.fuse(base64).decode(parts[1].substring(5)));
              var jsonObj = jsonDecode(utf8.fuse(base64).decode(parts[1].substring(5)));
              this._inviteTarget = jsonObj['GroupID'];
              this._inviteNick = jsonObj['GroupName'];
            }
          }
        }

        this._loaded = true;

        //update ackd and error last as they are changenotified
        this.ackd = messageWrapper['Acknowledged'];
        if (messageWrapper['Error'] != null) {
          this.error = true;
        }
      } catch (e) {
        this._malformed = true;
      }
    });
  }
}

/////////////
///  ACN  ///
/////////////

class AppModel {
  final Cwtch cwtch;
  AppModel({this.cwtch});

  Stream<String> contactEvents() async* {
    while (true) {
      String event = await cwtch.ContactEvents();
      if (event != "") {
        print(event);
        yield event;
      } else {
        print("TEST TEST FAIL TEST FAIL 123");
        await Future.delayed(Duration(seconds: 1));
      }
    }
  }

  Stream<String> torStatus() async* {
    while (true) {
      String event = await cwtch.ACNEvents();
      if (event != "") {
        yield event;
      } else {
        print("TOR TEST TEST FAIL TEST FAIL 123");
        await Future.delayed(Duration(seconds: 1));
      }
    }
  }
}
