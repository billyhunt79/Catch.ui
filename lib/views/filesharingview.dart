import 'dart:convert';

import 'package:cwtch/main.dart';
import 'package:cwtch/models/contact.dart';
import 'package:cwtch/models/profile.dart';
import 'package:cwtch/settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../cwtch_icons_icons.dart';

bool isToday(DateTime timestamp, DateTime now) {
  return timestamp.month == now.month && timestamp.day == now.day && timestamp.year == now.year;
}

bool isYesterday(DateTime timestamp, DateTime now) {
  // need to find out how inDays handles fractional days.
  return timestamp.day != now.day && timestamp.difference(now).inDays < 1;
}

bool isEarlierThisWeek(DateTime timestamp, DateTime now) {
  // note that dart internally measures weeks starting from Mondays,
  // so the idea of something being earlier this week is finicky.
  return timestamp.difference(now).inDays > 1 && time
}

bool isLastWeek(DateTime timestamp, DateTime now) {

}

bool isEarlierThisMonth(DateTime timestamp, DateTime now) {

}

bool isEarlierThisYear(DateTime timestamp, DateTime now) {

}

bool isEarlierThanThisYear(DateTime timestamp, DateTime now) {

}

List<dynamic> injectTimeHeaders(List<dynamic> sharedFiles) {
  List<dynamic> result = List<dynamic>.empty();
  for (var i = 0; i < sharedFiles.length; ++i) {
    result.insert(sharedFiles[i], result.length);
  }
  return result;
}




class FileSharingView extends StatefulWidget {
  @override
  _FileSharingViewState createState() => _FileSharingViewState();
}

class _FileSharingViewState extends State<FileSharingView> {
  @override
  Widget build(BuildContext context) {
    var handle = Provider.of<ContactInfoState>(context).nickname;
    if (handle.isEmpty) {
      handle = Provider.of<ContactInfoState>(context).onion;
    }

    var profileHandle = Provider.of<ProfileInfoState>(context).onion;

    return Scaffold(
      appBar: AppBar(
        title: Text(handle + " » " + AppLocalizations.of(context)!.manageSharedFiles),
      ),
      body: FutureBuilder(
        future: Provider.of<FlwtchState>(context, listen: false).cwtch.GetSharedFiles(profileHandle, Provider.of<ContactInfoState>(context).identifier),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            List<dynamic> sharedFiles = jsonDecode(snapshot.data as String) ?? List<dynamic>.empty();
            sharedFiles.sort((a, b) {
              return a["DateShared"].toString().compareTo(b["DateShared"].toString());
            });

            var fileList = ScrollablePositionedList.separated(
              itemScrollController: ItemScrollController(),
              itemCount: sharedFiles.length,
              shrinkWrap: true,
              reverse: true,
              physics: BouncingScrollPhysics(),
              semanticChildCount: sharedFiles.length,
              itemBuilder: (context, index) {
                String filekey = sharedFiles[index]["FileKey"];
                // This makes the UI *very* slow when enabled. But can be useful for debugging
                // Uncomment if necessary.
                // EnvironmentConfig.debugLog("$sharedFiles " + sharedFiles[index].toString());
                return SwitchListTile(
                    title: Text(sharedFiles[index]["Path"]),
                    subtitle: Text(sharedFiles[index]["DateShared"]),
                    value: sharedFiles[index]["Active"],
                    activeTrackColor: Provider.of<Settings>(context).theme.defaultButtonColor,
                    inactiveTrackColor: Provider.of<Settings>(context).theme.defaultButtonDisabledColor,
                    secondary: Icon(CwtchIcons.attached_file_3, color: Provider.of<Settings>(context).current().mainTextColor),
                    onChanged: (newValue) {
                      setState(() {
                        if (newValue) {
                          Provider.of<FlwtchState>(context, listen: false).cwtch.RestartSharing(profileHandle, filekey);
                        } else {
                          Provider.of<FlwtchState>(context, listen: false).cwtch.StopSharing(profileHandle, filekey);
                        }
                      });
                    });
              },
              // Here is seemingly approximately the location where date dividers could be injected.
              // See #589 fore description. Seems like this lambda could get refactored out into
              // a testable function that determines time in the past relative to now and emits
              // a localized text banner as necessary. Time and language localization creates
              // a possible difficulty for this one.
              separatorBuilder: (BuildContext context, int index) {
                return Divider(height: 1);
              },
            );
            return fileList;
          }
          return Container();
        },
      ),
    );
  }
}
