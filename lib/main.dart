import 'package:flutter/material.dart';

import 'data/data_store.dart';
import 'l10n/locale_service.dart';
import 'screen/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const RallyOSApp());
}

class RallyOSApp extends StatefulWidget {
  const RallyOSApp({super.key});

  @override
  State<RallyOSApp> createState() => _RallyOSAppState();
}

class _RallyOSAppState extends State<RallyOSApp> {
  final _localeService = LocaleService();
  final _dataStore = DataStore();

  @override
  void dispose() {
    _localeService.dispose();
    _dataStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DataScope(
      store: _dataStore,
      child: LocaleScope(
        localeService: _localeService,
        child: ListenableBuilder(
          listenable: _localeService,
          builder: (context, _) {
            return MaterialApp(
              title: 'RallyOS',
              debugShowCheckedModeBanner: false,
              locale: _localeService.flutterLocale,
              theme: AppTheme.light,
              home: const LoginScreen(),
            );
          },
        ),
      ),
    );
  }
}
