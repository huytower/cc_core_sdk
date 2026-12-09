import 'package:flutter/material.dart';

import '../../core/config/theme/cc_shadow_token.dart';
import '../../core/config/tokens/cc_padding_params.dart';
import '../../core/extensions/cc_context_extension.dart';
import '../../core/extensions/common/cc_responsive_extension.dart';

class CcTextField extends StatelessWidget {
  const CcTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.prefix,
    this.suffixIcon,
    this.onChanged,
    this.validator,
    this.maxLines = 1,
    this.onTap,
    this.margin,
    this.onSubmitted,
    this.textInputAction,
    this.enabled = true,
    this.height,
    this.borderRadius = 12.0,
    this.borderWidth = 1.0,
    this.textAlign = TextAlign.center,
    this.color,
    this.borderColor,
  });

  final TextEditingController controller;
  final String? hintText;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? prefix;
  final Widget? suffixIcon;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final int? maxLines;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final Function(String)? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;
  final double? height;
  final double borderRadius;
  final double borderWidth;
  final TextAlign textAlign;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? context.respDim(46);
    // A multi-line field grows with its text; the height is its minimum.
    final hasGrowingHeight = maxLines != 1;
    return Container(
      margin:
          margin ??
          EdgeInsets.only(bottom: context.respPadding(CcPaddingParams.PAGE_MD)),
      height: hasGrowingHeight ? null : effectiveHeight,
      constraints: hasGrowingHeight
          ? BoxConstraints(minHeight: effectiveHeight)
          : null,
      decoration: BoxDecoration(
        color: color ?? context.ccColorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color:
              borderColor ??
              context.ccColorScheme.onSurface.withValues(alpha: 0.5),
          width: borderWidth,
        ),
        boxShadow: context.themedShadow(
          const CcShadowToken(opacity: 0.05, blur: 4, offset: Offset(0, 2)),
          color: context.ccColorScheme.shadow,
        ),
      ),
      alignment: hasGrowingHeight ? null : Alignment.center,
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        onChanged: onChanged,
        validator: validator,
        minLines: 1,
        maxLines: maxLines,
        onTap: onTap,
        onFieldSubmitted: onSubmitted,
        textInputAction: textInputAction,
        enabled: enabled,
        textAlign: textAlign,
        textAlignVertical: TextAlignVertical.center,
        style: context.ccTextTheme.bodyMedium?.copyWith(
          height: 1.0,
          color: context.ccColorScheme.onSurface,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: context.ccTextTheme.bodyMedium?.copyWith(
            color: context.ccColorScheme.onSurfaceVariant.withAlpha(50),
          ),
          prefix: prefix,
          suffixIcon: suffixIcon,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.respPadding(CcPaddingParams.PAGE_SM),
            vertical:
                (effectiveHeight -
                        (context.ccTextTheme.bodyMedium?.fontSize ?? 14)) /
                    2 -
                borderWidth,
          ),
          border: InputBorder.none,
          errorStyle: const TextStyle(height: 0, fontSize: 0),
        ),
      ),
    );
  }
}
