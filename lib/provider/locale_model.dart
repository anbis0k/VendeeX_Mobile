import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vendeex_mobile_app/data/storage/storage.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';

class LocaleModel extends ChangeNotifier {
  static const localeValueList = ['en'];

  static final storage = serviceLocator<Storage>();
  String? _localeIndex;

  String? get localeIndex => _localeIndex;

  Locale? get locale {
    if (_localeIndex != null && _localeIndex!.isNotEmpty) {
      //var value = storage.getLanguage();
      return Locale(localeIndex!);
    }

    return null;
  }

  LocaleModel() {
    String language = storage.getLanguage();

    // If not in the preferences, get the current locale (as defined at the device settings level)
    if (language == '') {
      var c = 0;
      while (Platform.localeName==null&&c<=3){
        Future.delayed(const Duration(milliseconds: 200));
        c++;
      }
      String currentLocale;
      try{
        currentLocale = Platform.localeName.toLowerCase();
      }catch(e){
        currentLocale= 'en';
      }
      if (currentLocale != null && currentLocale.isNotEmpty) {
        currentLocale = currentLocale.toLowerCase();
      }
      if (currentLocale.length > 2) {
        if (currentLocale[2] == "-" || currentLocale[2] == "_") {
          language = currentLocale.substring(0, 2);
          storage.saveLanguage(language);
        }
      }
    }
    // Check if we are supporting the language
    // if not consider the default one
    if (!localeValueList.contains(language)) {
      language = "en";
      storage.saveLanguage(language);
    }
    _localeIndex = language;
  }

  switchLocale(String index) {
    _localeIndex = index;
    notifyListeners();
    storage.saveLanguage(index);
  }

  static String localeName(index, context) {
    switch (index) {
      case 0:
        return 'English';
      case 1:
        return 'Українська';
      case 2:
        return 'Русский';
      default:
        return '';
    }
  }
}
