import 'package:cwtch/third_party/base85/base_85_encoder.dart';
import 'package:flutter/foundation.dart';

import '../../third_party/base85/base_85_codec.dart';

class VidMessage {
  final int o;
  final Uint8List d;
  DateTime? s;
  DateTime? r;
  DateTime? t;

  VidMessage({required this.o, required this.d});

  VidMessage.fromJson(Map<String, dynamic> json)
      : o = json['o'],
        d = Base85Codec.new().decode(json['d']),
        s = DateTime.tryParse(json['s'] ?? ""),
        t = DateTime.tryParse(json['t'] ?? ""),
        r = DateTime.tryParse(json['r'] ?? "");

  Map<String, dynamic> toJson() => {'o': o, 'd': Base85Codec.new().encode(d), 's': DateTime.now().toUtc().toIso8601String()};
}
