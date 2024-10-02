import 'dart:convert';

import 'package:cwtch/config.dart';
import 'package:cwtch/views/filesharingview.dart';
import 'package:test/test.dart';

void main() {
  group('Issue 589: Add date headers to list of files', (){
    final datePool = '[{"DateShared": "2024-10-01 11:00:00"}, {"DateShared": "2024-10-01 09:00:00"}, {"DateShared": "2024-09-30 12:00:00"}, {"DateShared": "2024-09-25 12:00:00"}, {"DateShared": "2024-09-23 11:00:00"}, {"DateShared": "2024-09-21 23:00:59"}, {"DateShared": "2024-09-01 14:20:33"}, {"DateShared": "2024-08-20 11:11:11"}, {"DateShared": "2024-07-11 10:10:10"}, {"DateShared": "2024-01-01 01:01:01"}, {"DateShared": "2023-12-31 12:12:12"}, {"DateShared": "2023-05-01 12:10:01"}, {"DateShared": "2023-04-29 11:12:13"}]';
    final List<dynamic> sharedFiles = jsonDecode(datePool as String);
    
    test('detect timestamp on same day', () {
      final time1 = DateTime.parse(sharedFiles[1]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[0]["DateShared"]);
      expect(isToday(time1, time2), true);
      expect(isYesterday(time1, time2), false);
      expect(isThisWeek(time1, time2), true);
      expect(isLastWeek(time1, time2), false);
      expect(isThisMonth(time1, time2), true);
      expect(isLastMonth(time1, time2), false);
      expect(isThisYear(time1, time2), true);
      expect(isEarlierThanThisYear(time1, time2), false);
    });
    test('detect timestamp yesterday', () {
      final time1 = DateTime.parse(sharedFiles[2]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[0]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), true);
      expect(isThisWeek(time1, time2), true);
      expect(isLastWeek(time1, time2), false);
      expect(isThisMonth(time1, time2), false);
      expect(isLastMonth(time1, time2), true);
      expect(isThisYear(time1, time2), true);
      expect(isEarlierThanThisYear(time1, time2), false);
    });
    test('detect timestamp yesterday when today is january 01', () {
      final time1 = DateTime.parse(sharedFiles[10]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[9]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), true);
      expect(isThisWeek(time1, time2), false);
      expect(isLastWeek(time1, time2), true);
      expect(isThisMonth(time1, time2), false);
      expect(isLastMonth(time1, time2), true);
      expect(isThisYear(time1, time2), false);
      expect(isEarlierThanThisYear(time1, time2), true);
    });
    test('detect timestamp earlier this week', () {
      final time1 = DateTime.parse(sharedFiles[4]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[3]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), false);
      expect(isThisWeek(time1, time2), true);
      expect(isLastWeek(time1, time2), false);
      expect(isThisMonth(time1, time2), true);
      expect(isLastMonth(time1, time2), false);
      expect(isThisYear(time1, time2), true);
      expect(isEarlierThanThisYear(time1, time2), false);
    });
    test('detect timestamp last week in same month', () {
      final time1 = DateTime.parse(sharedFiles[5]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[3]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), false);
      expect(isThisWeek(time1, time2), false);
      expect(isLastWeek(time1, time2), true);
      expect(isThisMonth(time1, time2), true);
      expect(isLastMonth(time1, time2), false);
      expect(isThisYear(time1, time2), true);
      expect(isEarlierThanThisYear(time1, time2), false);
    });
    test('detect timestamp earlier this month', () {
      final time1 = DateTime.parse(sharedFiles[6]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[3]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), false);
      expect(isThisWeek(time1, time2), false);
      expect(isLastWeek(time1, time2), false);
      expect(isThisMonth(time1, time2), true);
      expect(isLastMonth(time1, time2), false);
      expect(isThisYear(time1, time2), true);
      expect(isEarlierThanThisYear(time1, time2), false);
    });
    test('detect timestamp last week in different month', () {
      final time1 = DateTime.parse(sharedFiles[12]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[11]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), false);
      expect(isThisWeek(time1, time2), false);
      expect(isLastWeek(time1, time2), true);
      expect(isThisMonth(time1, time2), false);
      expect(isLastMonth(time1, time2), true);
      expect(isThisYear(time1, time2), true);
      expect(isEarlierThanThisYear(time1, time2), false);
    });
    test('detect timestamp last month', () {
      final time1 = DateTime.parse(sharedFiles[8]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[7]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), false);
      expect(isThisWeek(time1, time2), false);
      expect(isLastWeek(time1, time2), false);
      expect(isThisMonth(time1, time2), false);
      expect(isLastMonth(time1, time2), true);
      expect(isThisYear(time1, time2), true);
      expect(isEarlierThanThisYear(time1, time2), false);
    });
    test('detect timestamp earlier this year', () {
      final time1 = DateTime.parse(sharedFiles[8]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[0]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), false);
      expect(isThisWeek(time1, time2), false);
      expect(isLastWeek(time1, time2), false);
      expect(isThisMonth(time1, time2), false);
      expect(isLastMonth(time1, time2), false);
      expect(isThisYear(time1, time2), true);
      expect(isEarlierThanThisYear(time1, time2), false);
    });
    test('detect timestamp in earlier year', () {
      final time1 = DateTime.parse(sharedFiles[12]["DateShared"]);
      final time2 = DateTime.parse(sharedFiles[0]["DateShared"]);
      expect(isToday(time1, time2), false);
      expect(isYesterday(time1, time2), false);
      expect(isThisWeek(time1, time2), false);
      expect(isLastWeek(time1, time2), false);
      expect(isThisMonth(time1, time2), false);
      expect(isLastMonth(time1, time2), false);
      expect(isThisYear(time1, time2), false);
      expect(isEarlierThanThisYear(time1, time2), true);
    });

    // testing each of these enumerated values seems rather ridiculous,
    // but I'm here, and I'm a new contributor, so may as well be
    // exhaustively thorough when possible.
    test('getPrettyRelativeTime understands Today', () {
      expect(getPrettyRelativeTime(FileRelativeTime.Today), "Today");
    });
    test('getPrettyRelativeTime understands Yesterday', () {
      expect(getPrettyRelativeTime(FileRelativeTime.Yesterday), "Yesterday");
    });
    test('getPrettyRelativeTime understands ThisWeek', () {
      expect(getPrettyRelativeTime(FileRelativeTime.ThisWeek), "This Week");
    });
    test('getPrettyRelativeTime understands LastWeek', () {
      expect(getPrettyRelativeTime(FileRelativeTime.LastWeek), "Last Week");
    });
    test('getPrettyRelativeTime understands ThisMonth', () {
      expect(getPrettyRelativeTime(FileRelativeTime.ThisMonth), "This Month");
    });
    test('getPrettyRelativeTime understands LastMonth', () {
      expect(getPrettyRelativeTime(FileRelativeTime.LastMonth), "Last Month");
    });
    test('getPrettyRelativeTime understands ThisYear', () {
      expect(getPrettyRelativeTime(FileRelativeTime.ThisYear), "This Year");
    });
    test('getPrettyRelativeTime understands Earlier', () {
      expect(getPrettyRelativeTime(FileRelativeTime.Earlier), "Earlier");
    });
  });
}
