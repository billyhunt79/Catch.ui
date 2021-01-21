import 'dart:convert';
import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'dart:async';
import 'dart:collection';

////////////////////
///   UI State   ///
////////////////////

class ProfileModel {
  String onion;
  String nickname;
  String creationDate;
  String imagePath;
  HashMap<String, ContactModel> contacts;
}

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

  Map<String, dynamic> toJson() =>
      {
        'o': o,
        'd': d,
      };
}


/////////////
///  ACN  ///
/////////////

typedef acn_events_function = Pointer<Utf8> Function();
typedef ACNEventsFn =  Pointer<Utf8> Function();

class AppModel {
  final DynamicLibrary library;
  AppModel({this.library});

  Stream<String> contactEvents() async* {
    var acnEventsC = library.lookup<NativeFunction<acn_events_function>>(
        "ContactEvents");
    // ignore: non_constant_identifier_names
    final ContactEvents = acnEventsC.asFunction<ACNEventsFn>();

    while (true) {
      Pointer<Utf8> result = ContactEvents();
      String event = Utf8.fromUtf8(result);
      if (event != "") {
        print(event);
        yield event;
      } else {
        await Future.delayed(Duration(seconds: 1));
      }
    }
  }


  Stream<String> torStatus() async* {
    var acnEventsC = library.lookup<NativeFunction<acn_events_function>>(
        "ACNEvents");
    // ignore: non_constant_identifier_names
    final ACNEvents = acnEventsC.asFunction<ACNEventsFn>();

    while (true) {
      Pointer<Utf8> result = ACNEvents();
      String event = Utf8.fromUtf8(result);
      if (event != "") {
        yield event;
      } else {
        await Future.delayed(Duration(seconds: 1));
      }
    }
  }
}

/////////////////////
///   Cwtch API   ///
/////////////////////

class CwtchAPI {
  DynamicLibrary library;
  // ignore: non_constant_identifier_names
  var StartCwtch_, GetProfiles_, GetProfileImages_, SelectProfile_, GetContacts_, SendMessage_;

  CwtchAPI.init() {
    library = DynamicLibrary.open("libCwtch.so");

    var startCwtchC = library.lookup<NativeFunction<start_cwtch_function>>("StartCwtch");
    // ignore: non_constant_identifier_names
    StartCwtch_ = startCwtchC.asFunction<StartCwtchFn>();

    var getProfilesC = library.lookup<NativeFunction<get_json_blob_void_function>>("GetProfiles");
    // ignore: non_constant_identifier_names
    GetProfiles_ = getProfilesC.asFunction<GetJsonBlobVoidFn>();
    var getProfileImagesC = library.lookup<NativeFunction<get_json_blob_void_function>>("GetProfileImages");
    // ignore: non_constant_identifier_names
    GetProfileImages_ = getProfileImagesC.asFunction<GetJsonBlobVoidFn>();

    var selectProfileC = library.lookup<NativeFunction<get_json_blob_string_function>>("SelectProfile");
    // ignore: non_constant_identifier_names
    SelectProfile_ = selectProfileC.asFunction<GetJsonBlobStringFn>();

    var getContactsC = library.lookup<NativeFunction<get_json_blob_string_function>>("GetContacts");
    GetContacts_ = getContactsC.asFunction<GetJsonBlobStringFn>();

    var sendMessageC = library.lookup<NativeFunction<void_from_str_str_str_function>>("SendMessage");
    SendMessage_ = sendMessageC.asFunction<VoidFromStrStrStrFn>();
  }

  // ignore: non_constant_identifier_names
  void StartCwtch(String cwtchDir) {
    StartCwtch_(Utf8.toUtf8(cwtchDir), cwtchDir.length);
  }

  // ignore: non_constant_identifier_names
  Map<String, dynamic> GetProfiles() {
    Pointer<Utf8> jsonProfilesBytes = GetProfiles_();
    String jsonProfiles = Utf8.fromUtf8(jsonProfilesBytes);
    return jsonDecode(jsonProfiles);
  }

  // ignore: non_constant_identifier_names
  Map<String, dynamic> GetProfileImages() {
    Pointer<Utf8> jsonProfilesBytes = GetProfileImages_();
    String jsonProfiles = Utf8.fromUtf8(jsonProfilesBytes);
    return jsonDecode(jsonProfiles);
  }

  // ignore: non_constant_identifier_names
  dynamic SelectProfile(String profileOnion) {
    return SelectProfile_(Utf8.toUtf8(profileOnion), profileOnion.length);
  }

  // ignore: non_constant_identifier_names
  List<ContactModel> GetContacts(String profileOnion) {
    Pointer<Utf8> jsonContactBytes = GetContacts_(Utf8.toUtf8(profileOnion), profileOnion.length);
    String jsonContacts = Utf8.fromUtf8(jsonContactBytes);
    List<dynamic> lst = jsonDecode(jsonContacts);
    print(jsonContacts);
    return lst.map((o) => ContactModel(
        onion: o['onion'],
        nickname: o['name'],
        status: o['status'],
        isInvitation: o['invitation'],
        isBlocked: o['blocked'],
        imagePath: "assets/" + o['imagePath'],
    )).toList();
  }

  // ignore: non_constant_identifier_names
  void SendMessage(String from, String to, String message) {
    SendMessage_(Utf8.toUtf8(from), from.length, Utf8.toUtf8(to), to.length, Utf8.toUtf8(message), message.length);
  }
}

typedef start_cwtch_function = Void Function(Pointer<Utf8> str, Int32 length);
typedef StartCwtchFn = void Function(Pointer<Utf8> dir, int len);

typedef access_cwtch_eventbus_function = Void Function();
typedef NextEventFn = void Function();

typedef get_json_blob_void_function = Pointer<Utf8> Function();
typedef GetJsonBlobVoidFn = Pointer<Utf8> Function();

typedef get_json_blob_string_function = Pointer<Utf8> Function(Pointer<Utf8> str, Int32 length);
typedef GetJsonBlobStringFn = Pointer<Utf8> Function(Pointer<Utf8> str,int len);

//func NumMessages(profile_ptr *C.char, profile_len C.int, handle_ptr *C.char, handle_len C.int) (n C.int) {
typedef get_int_from_str_str_function = Int32 Function(Pointer<Utf8>, Int32, Pointer<Utf8>, Int32);
typedef GetIntFromStrStrFn = int Function(Pointer<Utf8>, int, Pointer<Utf8>, int);

//func GetMessage(profile_ptr *C.char, profile_len C.int, handle_ptr *C.char, handle_len C.int, message_index C.int) *C.char {
typedef get_json_blob_from_str_str_int_function = Pointer<Utf8> Function(Pointer<Utf8>, Int32, Pointer<Utf8>, Int32, Int32);
typedef GetJsonBlobFromStrStrIntFn = Pointer<Utf8> Function(Pointer<Utf8>, int, Pointer<Utf8>, int, int);

//func SendMessage(from_ptr *C.char, from_len C.int, to_ptr *C.char, to_len C.int, message_ptr *C.char, message_len C.int) {
typedef void_from_str_str_str_function = Void Function(Pointer<Utf8>, Int32, Pointer<Utf8>, Int32, Pointer<Utf8>, Int32);
typedef VoidFromStrStrStrFn = void Function(Pointer<Utf8>, int, Pointer<Utf8>, int, Pointer<Utf8>, int);
