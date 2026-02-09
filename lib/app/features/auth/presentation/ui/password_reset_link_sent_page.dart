// ignore_for_file: deprecated_member_use
import 'package:ripeness_detection_app/app/components/button/primary_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/UI/login_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PasswordResetLinkSentPage extends StatelessWidget {
  const PasswordResetLinkSentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP),
                ),
                child: Icon(
                  CupertinoIcons.mail_solid,
                  size: AppConstant.APP_LOGO_SIZE,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const XGap(gap: AppConstant.GAP_LARGE),
              Text(
                'Check your mail',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold),
              ),
              const XGap(gap: AppConstant.GAP_SMALL),
              Text(
                textAlign: TextAlign.center,
                'We have sent a password reset link\n to your email.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const XGap(gap: AppConstant.GAP_LARGE),
              XButton(
                label: 'Go to log in',
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
