import 'dart:convert';

typedef AccessControlList = Map<String, AccessControl>;

class AccessControl {
  bool Blocked = false;
  bool AutoConnect = false;
  bool ExchangeAttributes = false;
  bool ShareFiles = false;
  bool RenderImages = false;
  AccessControl({this.Blocked = false, this.AutoConnect = false, this.ExchangeAttributes = false, this.ShareFiles = false, this.RenderImages = false});

  static AccessControlList FromJson(String json) {
    Map<String, dynamic> accessControlList = jsonDecode(json);
    return accessControlList.map((key, value) => MapEntry(
        key,
        AccessControl(
            Blocked: value["Blocked"], ExchangeAttributes: value["ExchangeAttributes"], AutoConnect: value["AutoConnect"], RenderImages: value["RenderImages"], ShareFiles: value["ShareFiles"])));
  }

  Map<String, dynamic> toJson() {
    return {'Blocked': Blocked, 'AutoConnect': AutoConnect, 'ExchangeAttributes': ExchangeAttributes, 'ShareFiles': ShareFiles, 'RenderImages': RenderImages};
  }
}
