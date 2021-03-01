import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SplashView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    print("SplashView build()");
    return Scaffold(
        appBar: AppBar( title: Text("Cwtch")),
        body: Center(
          child: Column(
              children: <Widget>[
                Text("Loading Cwtch...")
          ])
        ),
    );
  }
}
