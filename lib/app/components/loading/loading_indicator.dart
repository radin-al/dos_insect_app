// ignore_for_file: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XLoadingIndicator extends StatelessWidget {
  const XLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
          padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
          decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP)),
          child: CupertinoActivityIndicator(
            radius: AppConstant.EDGE_GAP,
            color: Theme.of(context).colorScheme.onPrimary
          )),
    );
  }
}
