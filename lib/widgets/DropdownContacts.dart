import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model.dart';

// Dropdown menu populated from Provider.of<ProfileInfoState>'s contact list
// Includes both peers and groups; begins empty/nothing selected
// Displays nicknames to UI but uses handles as values
// Pass an onChanged handler to access value
class DropdownContacts extends StatefulWidget {
  DropdownContacts({
    required this.onChanged,
  });
  final Function(dynamic) onChanged;

  @override
  _DropdownContactsState createState() => _DropdownContactsState();
}

class _DropdownContactsState extends State<DropdownContacts> {
  late String selected;

  @override
  Widget build(BuildContext context) {
    return DropdownButton(
        value: this.selected,
        items: Provider.of<ProfileInfoState>(context, listen: false).contactList.contacts.map<DropdownMenuItem<String>>((ContactInfoState contact) {
          return DropdownMenuItem<String>(value: contact.onion, child: Text(contact.nickname));
        }).toList(),
        onChanged: (newVal) {
          setState(() {
            this.selected = newVal.toString();
          });
          if (widget.onChanged != null) {
            widget.onChanged(newVal);
          }
        });
  }
}
