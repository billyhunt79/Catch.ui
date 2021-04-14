import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_app/errorHandler.dart';
import 'package:flutter_app/settings.dart';
import 'package:flutter_app/widgets/buttontextfield.dart';
import 'package:flutter_app/widgets/cwtchlabel.dart';
import 'package:flutter_app/widgets/textfield.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../model.dart';

/// Add Contact View is the one-stop shop for adding public keys to a Profiles contact list.
/// We support both Peers and Groups (experiment-pending).
/// NOTE: This view makes use of the global Error Handler to receive events from the Cwtch Library (for validating
/// error states caused by incorrect import string or duplicate requests to add a specific contact)
class AddContactView extends StatefulWidget {
  @override
  _AddContactViewState createState() => _AddContactViewState();
}

class _AddContactViewState extends State<AddContactView> {
  final _formKey = GlobalKey<FormState>();
  final ctrlrOnion = TextEditingController(text: "");
  final ctrlrContact = TextEditingController(text: "");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).titleManageContacts),
      ),
      body: _buildForm(),
    );
  }

  Widget _buildForm() {
    ctrlrOnion.text = Provider.of<ProfileInfoState>(context).onion;

    /// We display a different number of tabs dependening on the experiment setup
    bool groupsEnabled = Provider.of<Settings>(context).experimentsEnabled && Provider.of<Settings>(context).experiments[TapirGroupsExperiment];
    return Consumer<ErrorHandler>(builder: (context, globalErrorHandler, child) {
      return DefaultTabController(
          length: groupsEnabled ? 3 : 1,
          child: Column(children: [
            (groupsEnabled ? getTabBarWithGroups() : getTabBarWithAddPeerOnly()),
            Expanded(
                child: TabBarView(
              children: (groupsEnabled ? [addPeerTab(), addGroupTab(), joinGroupTab()] : [addPeerTab()]),
            )),
          ]));
    });
  }

  void _copyOnion() {
    Clipboard.setData(new ClipboardData(text: Provider.of<ProfileInfoState>(context, listen: false).onion));
    final snackBar = SnackBar(content: Text(AppLocalizations.of(context).copiedClipboardNotification));
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  /// A Tab Bar with only the Add Peer Tab
  TabBar getTabBarWithAddPeerOnly() {
    return TabBar(
      tabs: [
        Tab(
          icon: Icon(Icons.person_add_rounded),
          text: AppLocalizations.of(context).addPeer,
        ),
      ],
    );
  }

  /// The full tab bar with Join and Add Groups
  TabBar getTabBarWithGroups() {
    return TabBar(
      tabs: [
        Tab(
          icon: Icon(Icons.person_add_rounded),
          text: AppLocalizations.of(context).addPeer,
        ),
        Tab(icon: Icon(Icons.group), text: AppLocalizations.of(context).createGroup),
        Tab(icon: Icon(Icons.group_add), text: AppLocalizations.of(context).joinGroup),
      ],
    );
  }

  /// The Add Peer Tab allows a peer to add a specific non-group peer to their contact lists
  /// We also provide a convenient way to copy their onion.
  Widget addPeerTab() {
    return Container(
        margin: EdgeInsets.all(30),
        padding: EdgeInsets.all(20),
        child: Form(
            autovalidateMode: AutovalidateMode.always,
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CwtchLabel(label: AppLocalizations.of(context).profileOnionLabel),
              SizedBox(
                height: 20,
              ),
              CwtchButtonTextField(
                controller: ctrlrOnion,
                onPressed: _copyOnion,
                icon: Icon(Icons.copy),
                tooltip: AppLocalizations.of(context).copyBtn,
              ),
              SizedBox(
                height: 20,
              ),
              CwtchLabel(label: AppLocalizations.of(context).pasteAddressToAddContact),
              SizedBox(
                height: 20,
              ),
              CwtchTextField(
                controller: ctrlrContact,
                validator: (value) {
                  if (value == "") {
                    return null;
                  }
                  if (globalErrorHandler.invalidImportStringError) {
                    return AppLocalizations.of(context).invalidImportString;
                  } else if (globalErrorHandler.contactAlreadyExistsError) {
                    return AppLocalizations.of(context).contactAlreadyExists;
                  } else if (globalErrorHandler.explicitAddContactSuccess) {}
                  return null;
                },
                onChanged: (String peerAddr) async {
                  var profileOnion = Provider.of<ProfileInfoState>(context, listen: false).onion;
                  final setPeerAttribute = {
                    "EventType": "AddContact",
                    "Data": {"ImportString": peerAddr},
                  };
                  final setPeerAttributeJson = jsonEncode(setPeerAttribute);
                  Provider.of<FlwtchState>(context, listen: false).cwtch.SendProfileEvent(profileOnion, setPeerAttributeJson);

                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (globalErrorHandler.explicitAddContactSuccess) {
                      final snackBar = SnackBar(content: Text(AppLocalizations.of(context).successfullAddedContact + peerAddr));
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      Navigator.pop(context);
                    }
                  });
                },
              )
            ])));
  }

  /// TODO Add Group Pane
  Widget addGroupTab() {
    return Icon(Icons.group_add);
  }

  /// TODO Join Group Pane
  Widget joinGroupTab() {
    return Icon(Icons.group);
  }
}
