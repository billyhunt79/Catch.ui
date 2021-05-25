import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../settings.dart';
import '../torstatus.dart';

/// A reusable Tor Icon Widget that displays the current status of the underlying Tor connections
class TorIcon extends StatefulWidget {
  TorIcon();

  @override
  State<StatefulWidget> createState() => _TorIconState();
}

class _TorIconState extends State<TorIcon> {
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
        child: Image(
      image: AssetImage(Provider.of<TorStatus>(context).progress == 0
          ? "assets/core/Tor_OFF.png"
          : (Provider.of<TorStatus>(context).progress == 100 ? "assets/core/Tor_icon.png" : "assets/core/Tor_Booting_up.png")),
      // Color the onion per the text color...
      color: Provider.of<Settings>(context).theme.mainTextColor(),
      colorBlendMode: BlendMode.srcIn,
      semanticLabel: Provider.of<TorStatus>(context).progress == 100
          ? AppLocalizations.of(context)!.networkStatusOnline
          : (Provider.of<TorStatus>(context).progress == 0 ? AppLocalizations.of(context)!.networkStatusDisconnected : AppLocalizations.of(context)!.networkStatusAttemptingTor),
    ));
  }
}
