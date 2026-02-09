// ignore_for_file: must_be_immutable, file_names
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XTextFormFieldWithLabel extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String label;
  final bool? isPassword;
  String? Function(String?)? validator;

  XTextFormFieldWithLabel({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    required this.validator,
    this.isPassword = false
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const XGap(gap: AppConstant.GAP_SMALL),
        XTextFormField(
          isPassword: isPassword ?? false,
          controller: controller,
          hintText: hintText,
          validator: validator,
        ),
      ],
    );
  }
}
