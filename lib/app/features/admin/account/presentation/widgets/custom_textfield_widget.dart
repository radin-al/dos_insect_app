// ignore_for_file: must_be_immutable
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:flutter/material.dart';

class XAccountTextField extends StatelessWidget {
  final TextEditingController controller;
  final String placeholder;
  final bool isReadOnly;

  const XAccountTextField({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.isReadOnly,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstant.GAP_SMALL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            placeholder,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              fontSize: 13,
              color: AppConstant.DISABLED_COLOR,
            ),
          ),
          const XGap(),
          XTextFormField(
            hintText: placeholder,
            controller: controller,
            isReadOnly: isReadOnly,
          ),
        ],
      ),
    );
  }
}
