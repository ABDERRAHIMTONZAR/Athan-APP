import 'package:flutter/material.dart';

class LocaleController extends ChangeNotifier {
  Locale _locale = const Locale('fr');

  Locale get locale => _locale;

  bool get isArabic => _locale.languageCode == 'ar';

  void setFrench() {
    _locale = const Locale('fr');
    notifyListeners();
  }

  void setArabic() {
    _locale = const Locale('ar');
    notifyListeners();
  }

  void toggleLanguage() {
    _locale = isArabic
        ? const Locale('fr')
        : const Locale('ar');
    notifyListeners();
  }
}
