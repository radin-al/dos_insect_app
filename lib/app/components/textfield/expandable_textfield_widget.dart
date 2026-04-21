// ignore_for_file: deprecated_member_use

import 'package:auto_size_text_field/auto_size_text_field.dart';
import 'package:flutter/material.dart';
import 'package:dos_insect_app/app/config/constant.dart';

class XAutoSizeTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int? maxLines;
  final bool isReadOnly;

  const XAutoSizeTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.maxLines,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return AutoSizeTextField(
      controller: controller,
      readOnly: isReadOnly,
      fullwidth: true,
      minFontSize: 12,
      maxFontSize: 18,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.bodySmall,
      keyboardType: TextInputType.multiline,
      textAlignVertical: TextAlignVertical.top,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: Theme.of(context)
            .textTheme
            .bodySmall!
            .copyWith(color: AppConstant.DISABLED_COLOR),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstant.EDGE_GAP,
          vertical: AppConstant.EDGE_GAP * 1.2,
        ),
        fillColor: Theme.of(context).colorScheme.secondary,
        filled: true,
        border:  OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
          borderSide: !isReadOnly ? BorderSide(
            width: 1.5,
            color: AppConstant.DISABLED_COLOR.withOpacity(0.5),
          ) : BorderSide.none,
        ),
        enabledBorder:  OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
          borderSide: !isReadOnly ?  BorderSide(
            width: 1.5,
            color: AppConstant.DISABLED_COLOR.withOpacity(0.2),
          ) : BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
          borderSide: !isReadOnly ?  BorderSide(
            color: AppConstant.DISABLED_COLOR.withOpacity(0.5),
            width: 1.5,
          ) : BorderSide.none,
        ),
      ),
    );
  }
}
