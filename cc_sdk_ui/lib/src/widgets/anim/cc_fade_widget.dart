import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/config/theme/cc_motion_theme.dart';

class CcFadeWidget extends StatelessWidget {
  const CcFadeWidget({Key? key, required this.child, this.visible = true})
    : super(key: key);

  final bool visible;

  final Widget child;

  @override
  AnimatedOpacity build(BuildContext context) => AnimatedOpacity(
    duration: CcMotionTheme.of(context).long,
    opacity: visible ? 1.0 : 0.0,
    child: visible ? child : const SizedBox(),
  );
}
