import 'dart:convert';
import 'dart:typed_data';

import 'base_85_decoder.dart';
import 'base_85_encoder.dart';

enum AlgoType { ascii85 }

//This is not any official base85 alphabet, because we need one where the json encoder won't have an issue with
// the characters being encoded. For dart that means no angle brackets, and no double quotes
const String ascii85 = '{}&()*+,-./0123456789:;=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[~]^_`abcdefghijklmnopqrstuvwxyz';

class Base85Codec extends Codec<Uint8List, String> {
  final String alphabet;
  Converter<Uint8List, String>? _encoder;
  Converter<String, Uint8List>? _decoder;
  AlgoType algo;

  Base85Codec([this.alphabet = ascii85, this.algo = AlgoType.ascii85]);

  @override
  Converter<Uint8List, String> get encoder {
    _encoder ??= Base85Encoder(alphabet, algo);
    return _encoder!;
  }

  @override
  Converter<String, Uint8List> get decoder {
    _decoder ??= Base85Decoder(alphabet, algo);
    return _decoder!;
  }
}
