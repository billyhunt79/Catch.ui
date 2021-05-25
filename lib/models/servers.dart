import 'package:flutter/material.dart';

class ServerListState extends ChangeNotifier {
  List<ServerInfoState> _servers = [];

  void replace(Iterable<ServerInfoState> newServers) {
    _servers.clear();
    _servers.addAll(newServers);
    notifyListeners();
  }

  ServerInfoState getServer(String onion) {
    int idx = _servers.indexWhere((element) => element.onion == onion);
    return idx >= 0 ? _servers[idx] : ServerInfoState(onion: "not found", status: "not found");
  }

  List<ServerInfoState> get servers => _servers.sublist(0); //todo: copy?? dont want caller able to bypass changenotifier

}

class ServerInfoState extends ChangeNotifier {
  final String onion;
  final String status;

  ServerInfoState({required this.onion, required this.status});
}
