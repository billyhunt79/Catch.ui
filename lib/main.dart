import 'package:flutter/material.dart';
import 'package:flutter_app/views/triplecolview.dart';
import 'package:provider/provider.dart';
import 'model.dart';
import 'views/profilemgrview.dart';
import 'opaque.dart';

void main() => runApp(Flwtch());

class Flwtch extends StatefulWidget {
  final Key flwtch = GlobalKey();

  @override
  FlwtchState createState() => FlwtchState();
}

class FlwtchState extends State<Flwtch> {
  final TextStyle biggerFont = const TextStyle(fontSize: 18);
  final CwtchAPI cwtchAPI = CwtchAPI.init();
  ProfileModel selectedProfile;
  String selectedConversation = "";
  var columns = [1, 1, 2];// default or 'single column' mode
  //var columns = [1, 1, 2];
  AppModel appStatus;

  @override
  Widget build(BuildContext context) {
    appStatus = AppModel(library: cwtchAPI.library);
    cwtchAPI.StartCwtch("/home/erinn/.cwtch/dev/");

    final newTextTheme = Theme.of(context).textTheme.apply(
      bodyColor: Opaque.current().mainTextColor(),
      displayColor: Opaque.current().mainTextColor(),
    );

    return Provider<FlwtchState>(
        create: (_) => this,
        child: MaterialApp(
          title: 'Cwtch',
          theme: ThemeData(
            visualDensity: VisualDensity.adaptivePlatformDensity,
            primarySwatch: Colors.red,
            primaryColor: Opaque.current().backgroundMainColor(),
            canvasColor: Opaque.current().backgroundPaneColor(),
            accentColor: Opaque.current().defaultButtonColor(),
            buttonColor: Opaque.current().defaultButtonColor(),
            textTheme: newTextTheme,
          ),
          home: columns.length == 3 ? TripleColumnView() : ProfileMgrView(),
      ));
  }
}