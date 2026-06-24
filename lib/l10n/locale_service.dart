import 'package:flutter/material.dart';

import 'app_localizations.dart';

class LocaleService extends ChangeNotifier {
  AppLocale _locale = AppLocale.en;

  AppLocale get locale => _locale;
  AppLocalizations get l10n => AppLocalizations(_locale);

  Locale get flutterLocale =>
      _locale == AppLocale.zh ? const Locale('zh', 'CN') : const Locale('en');

  void toggleLocale() {
    _locale = _locale == AppLocale.en ? AppLocale.zh : AppLocale.en;
    notifyListeners();
  }
}

class LocaleScope extends InheritedNotifier<LocaleService> {
  const LocaleScope({
    super.key,
    required LocaleService localeService,
    required super.child,
  }) : super(notifier: localeService);

  static LocaleService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleScope>();
    assert(scope != null, 'LocaleScope not found in widget tree');
    return scope!.notifier!;
  }

  static AppLocalizations l10nOf(BuildContext context) => of(context).l10n;
}
