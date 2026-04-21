// ignore_for_file: constant_identifier_names, non_constant_identifier_names, deprecated_member_use
import 'package:flutter/cupertino.dart';

class AppConstant {
  // APP NAME
  static const String APP_NAME = 'BugsDOS';

  // APP LOGO PATH
  static const String APP_LOGO_PATH = 'lib/core/assets/icons/app_logo.png';
  static const double APP_LOGO_SIZE = 60.0;

  // APP COLOR PALLETE
  static const C1 = Color(0xFF9cabff);
  static const C2 = Color(0xFFffcc90);
  static const C3 = Color(0xFFf895c4);
  static const C4 = Color(0xFF7ed9b8);

  static const Color PRIMARY_COLOR = Color(0xFFffbbba);
  static const Color SECONDARY_COLOR = Color(0xFF1c1c1e);
  static const Color TERTIARY_COLOR = Color(0xFF757575);
  // static const Color ON_DARK_SURFACE = Color(0xFF262626);
  // static const Color ON_LIGHT_SURFACE = Color(0xFFFBFBFB);
  static const Color DISABLED_COLOR = CupertinoColors.systemGrey;

  static const Color GREY = Color(0xFFFBFBFB);
  static const Color COLOR_BLACK = Color(0xFF000000);
  static const Color COLOR_WHITE = Color(0xFFFFFFFF);
  static const Color COLOR_ERROR = Color(0xFFF95454);

  // DEVELOPER NAME
  static const String DEVELOPER_NAME = 'Jrco Ocl';
  // ICON SIZE
  static const double ICON_SIZE = 24.0;
  static const double ICON_SIZE_SMALL = 20.0;
  static const double ICON_LARGE = 30.0;
  static const double ICON_EXTRA_LARGE = 60.0;

  // AVATAR SIZE
  static const double AVATAR_SIZE_SMALL = 60.0;
  static const double AVATAR_SIZE_LARGE = 120.0;
  static const double LOGO_SIZE = 40.0;
  static const double AVATAR_SMALL = 25.0;

  // APP SHADOW
  static List<BoxShadow>? appShadow = [
    BoxShadow(
      color: COLOR_BLACK.withOpacity(0.10),
      offset: const Offset(0, 4),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];

  // GAP
  static const double EDGE_GAP = 16;
  static const double GAP_SMALL = 8.0;
  static const double GAP_LARGE = 32;

  // BOOK SIZES
  static const double VIDEO_SIZE = 80.0;

  // VIDEO ASPECT RATION
  static const double ASPECT_RATIO = 16 / 9;

  // APPBAR TITLE SIZE
  static const double APPBAR_TITLE_SIZE = 20.0;

  // BORDER RADIUS
  static const double BORDER_RADIUS_SMALL = 8;
  static const double BORDER_RADIUS_MEDIUM = 12;
  static const double BORDER_RADIUS_LARGE = 16;
  static const double BORDER_RADIUS_MAX = 1000;

  // TOASTIFICATION DURATION
  static const int DURATION = 2;
}
