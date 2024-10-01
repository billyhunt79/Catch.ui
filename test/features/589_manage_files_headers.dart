import 'dart:convert';

import 'package:cwtch/config.dart';
import 'package:cwtch/views/filesharingview.dart';
import 'package:test/test.dart';

void main() {
  group('Issue 589: Add date headers to list of files', (){
    test('what is a list tho fr', () {
      var dateshared = '[{"FileKey": "b", "Path": "/other/path/to/thing.xlsx", "DateShared": "2024-09-11", "Active": "false", "Expired": "false"}, {"FileKey": "a", "Path": "/path/to/thing.tsv", "DateShared": "2023-09-17", "Active": "true", "Expired": "false"}]';
      List<dynamic> sharedFiles = jsonDecode(dateshared as String);
      expect(sharedFiles.length, 2);
    });
  });
}
