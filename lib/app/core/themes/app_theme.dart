// ignore_for_file: deprecated_member_use
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    useMaterial3: true,
    primaryColor: AppConstant.COLOR_WHITE,
    scaffoldBackgroundColor: AppConstant.COLOR_WHITE,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: AppConstant.PRIMARY_COLOR,
      onPrimary: AppConstant.COLOR_BLACK,
      secondary: AppConstant.COLOR_WHITE,
      onSecondary: AppConstant.COLOR_WHITE,
      error: AppConstant.COLOR_WHITE,
      onError: AppConstant.COLOR_ERROR,
      surface: AppConstant.COLOR_WHITE,
      onSurface: AppConstant.COLOR_WHITE,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      extendedPadding: const EdgeInsets.all(16),
      largeSizeConstraints: const BoxConstraints(minWidth: 56, minHeight: 56),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      iconTheme: const IconThemeData(color: AppConstant.COLOR_BLACK),
      backgroundColor: AppConstant.COLOR_WHITE,
      titleTextStyle: TextStyle(
        color: AppConstant.COLOR_BLACK,
        fontSize: AppConstant.APPBAR_TITLE_SIZE,
        fontWeight: FontWeight.bold,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppConstant.COLOR_WHITE,
      elevation: 0,
      selectedItemColor: AppConstant.COLOR_BLACK,
      unselectedItemColor: AppConstant.TERTIARY_COLOR.withOpacity(0.8),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),

    textTheme: TextTheme(
      displayLarge: GoogleFonts.poppins(
        color: AppConstant.COLOR_BLACK,
        fontSize: 22,
        fontWeight: FontWeight.w500,
      ),

      titleLarge: GoogleFonts.poppins(
        color: AppConstant.COLOR_BLACK,
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),

      bodyLarge: GoogleFonts.poppins(
        color: AppConstant.COLOR_BLACK,
        fontSize: 18,
        fontWeight: FontWeight.w400,
      ),

      bodyMedium: GoogleFonts.poppins(
        color: AppConstant.COLOR_BLACK,
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),

      bodySmall: GoogleFonts.poppins(
        color: AppConstant.COLOR_BLACK,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    ),
  );
  static ThemeData get darkTheme => ThemeData(
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    useMaterial3: true,
    primaryColor: AppConstant.COLOR_BLACK,
    scaffoldBackgroundColor: AppConstant.COLOR_BLACK,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: AppConstant.PRIMARY_COLOR,
      onPrimary: AppConstant.COLOR_WHITE,
      secondary: AppConstant.SECONDARY_COLOR,
      onSecondary: AppConstant.COLOR_BLACK,
      error: AppConstant.COLOR_BLACK,
      onError: AppConstant.COLOR_ERROR,
      surface: AppConstant.COLOR_BLACK,
      onSurface: Colors.transparent,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      iconTheme: const IconThemeData(color: AppConstant.COLOR_WHITE),
      backgroundColor: AppConstant.COLOR_BLACK,
      titleTextStyle: GoogleFonts.poppins(
        color: AppConstant.COLOR_WHITE,
        fontSize: AppConstant.APPBAR_TITLE_SIZE,
        fontWeight: FontWeight.bold,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppConstant.COLOR_BLACK,
      elevation: 0,
      selectedItemColor: AppConstant.COLOR_WHITE,
      unselectedItemColor: AppConstant.TERTIARY_COLOR.withOpacity(0.8),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),

    textTheme: TextTheme(
      displayLarge: GoogleFonts.poppins(
        color: AppConstant.COLOR_WHITE,
        fontSize: 22,
        fontWeight: FontWeight.w500,
      ),

      titleLarge: GoogleFonts.poppins(
        color: AppConstant.COLOR_WHITE,
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),

      bodyLarge: GoogleFonts.poppins(
        color: AppConstant.COLOR_WHITE,
        fontSize: 18,
        fontWeight: FontWeight.w400,
      ),

      bodyMedium: GoogleFonts.poppins(
        color: AppConstant.COLOR_WHITE,
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),

      bodySmall: GoogleFonts.poppins(
        color: AppConstant.COLOR_WHITE,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    ),
  );
}
