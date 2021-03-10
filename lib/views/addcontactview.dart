import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AddContactView extends StatefulWidget {
  @override
  _AddContactViewState createState() => _AddContactViewState();
}

class _AddContactViewState extends State<AddContactView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).newConnectionPaneTitle),
      ),
      body: _buildForm(),
    );
  }

  Widget _buildForm() {
    return Center(
        child: Wrap(
      direction: Axis.vertical,
      spacing: 20.0,
      runSpacing: 20.0,
      children: <Widget>[
        Text(AppLocalizations.of(context).profileName),
        Text("peer handle or group invite or server bundle"), //todo
        Text(AppLocalizations.of(context).createGroupBtn),
      ],
    ));
  }
}
