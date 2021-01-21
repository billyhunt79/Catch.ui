import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';

class TorStatusLabel extends StatefulWidget {
  @override
  _TorStatusState createState() => _TorStatusState();
}

class _TorStatusState extends State<TorStatusLabel> {
  String status = "";

  @override
  Widget build(BuildContext context) {
    return Builder(
        builder: (context2) => StreamBuilder<String>(
      stream: Provider.of<FlwtchState>(context).appStatus.torStatus(),
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        return Text(
          snapshot.hasData ?
          snapshot.data : "Tor not yet Connected",
          style: Theme
              .of(context)
              .textTheme
              .headline4,
        );
      },
    ));
  }

  void _incrementCounter() {
    setState(() {
      var nextEventC = Provider.of<FlwtchState>(context).cwtchAPI.library.lookup<NativeFunction<access_cwtch_eventbus_function>>("NextEvent");
      // ignore: non_constant_identifier_names
      final NextEvent = nextEventC.asFunction<NextEventFn>();
      NextEvent();
    });
  }
}
