// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:toastification/toastification.dart';

class XToast {
  static void show({
    required BuildContext context,
    required String message,
    required ToastificationType toastType,
    required Color color,
  }) {
    toastification.show(
      foregroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: AppConstant.GAP_SMALL, vertical: AppConstant.GAP_SMALL / 2),
      context: context,
      type: toastType,
      primaryColor: color,
      showIcon: false,
      dismissDirection: DismissDirection.up,
      closeButtonShowType: CloseButtonShowType.none,
      style: ToastificationStyle.simple,
      borderSide: BorderSide.none,
      title: Text(message, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: color, fontWeight: FontWeight.bold)),
      applyBlurEffect: true,
      autoCloseDuration: const Duration(
        seconds: AppConstant.DURATION,
      ),
    );
  }
}
