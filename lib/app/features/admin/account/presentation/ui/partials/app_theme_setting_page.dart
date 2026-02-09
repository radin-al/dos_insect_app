// ignore_for_file: deprecated_member_use
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/widgets/custom_list_tile_theme_widget.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ripeness_detection_app/app/services/theme/theme_service.dart';

class AdminThemeSettingPage extends StatefulWidget {
  const AdminThemeSettingPage({super.key});

  @override
  State<AdminThemeSettingPage> createState() => _AdminThemeSettingPageState();
}

class _AdminThemeSettingPageState extends State<AdminThemeSettingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Theme'),
        leading: Padding(
          padding: const EdgeInsets.only(left: AppConstant.GAP_SMALL),
          child: XBackButton(),
        ),
      ),
      body: Consumer<ThemeService>(
        builder: (context, ThemeService notifier, child) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppConstant.GAP_SMALL,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP),
                  color: Theme.of(context).colorScheme.secondary,
                  boxShadow: AppConstant.appShadow,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondary,
                        borderRadius: BorderRadius.circular(
                          AppConstant.EDGE_GAP,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // LIGHT MODE
                          XListThemeTile(
                            label: 'Light mode',
                            icon: LucideIcons.sun,
                            trailing: Switch.adaptive(
                              activeColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                              inactiveThumbColor: AppConstant.COLOR_WHITE,
                              inactiveTrackColor: AppConstant.DISABLED_COLOR
                                  .withOpacity(0.5),
                              trackOutlineColor: const WidgetStatePropertyAll(
                                Colors.transparent,
                              ),
                              value: !notifier.isDark,
                              onChanged: (value) =>
                                  notifier.changeThemeToLight(),
                            ),
                          ),

                          // DARK MODE
                          XListThemeTile(
                            label: 'Dark mode',
                            icon: LucideIcons.moon,
                            trailing: Switch.adaptive(
                              activeColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                              inactiveThumbColor: AppConstant.COLOR_WHITE,
                              inactiveTrackColor: AppConstant.DISABLED_COLOR
                                  .withOpacity(0.5),
                              trackOutlineColor: const WidgetStatePropertyAll(
                                Colors.transparent,
                              ),
                              value: notifier.isDark,
                              onChanged: (value) =>
                                  notifier.changeThemeToDark(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
