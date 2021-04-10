import 'package:flutter/material.dart';
import 'package:flutter_app/opaque.dart';
import 'package:provider/provider.dart';

import '../settings.dart';

class ProfileImage extends StatefulWidget {
  ProfileImage({this.imagePath, this.diameter, this.border});
  final double diameter;
  final String imagePath;
  final Color border;

  @override
  _ProfileImageState createState() => _ProfileImageState();
}

class _ProfileImageState extends State<ProfileImage> {
  @override
  Widget build(BuildContext context) {
    return ClipOval(
        clipBehavior: Clip.antiAlias,
        child: Container(
          width: widget.diameter,
          height: widget.diameter,
          color: widget.border,
          child: Padding(
              padding: const EdgeInsets.all(2.0), //border size
              child: ClipOval(
                  clipBehavior: Clip.antiAlias,
                  child: Image(
                    image: AssetImage("assets/" + widget.imagePath),
                    filterQuality: FilterQuality.medium,
                    // We need some theme specific blending here...we might want to consider making this a theme level attribute
                    colorBlendMode: Provider.of<Settings>(context).theme == Opaque.dark ? BlendMode.softLight : BlendMode.darken,
                    color: Provider.of<Settings>(context).theme.backgroundHilightElementColor(),
                    isAntiAlias: true,
                    width: widget.diameter,
                    height: widget.diameter,
                  ))),
        ));
  }
}
