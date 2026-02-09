import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier{
  bool _isDark = false;
  bool get isDark => _isDark;

  late SharedPreferences storage;


  void changeThemeToDark(){
    _isDark = true;

    //save the theme value that is set by the user to secure the storage
    storage.setBool('isDark', _isDark);

    notifyListeners();
  }

  void changeThemeToLight(){
    _isDark = false;

    storage.setBool('isDark', _isDark);

    notifyListeners();
  }

  Future<void> init() async {
    storage = await SharedPreferences.getInstance();
    _isDark = storage.getBool('isDark') ?? false;
    notifyListeners();
  }
}
