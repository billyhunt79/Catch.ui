import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
                  snapshot.hasData
                      ? snapshot.data
                      : AppLocalizations.of(context).loadingTor,
                  style: Theme.of(context).textTheme.headline4,
                );
              },
            ));
  }
}
