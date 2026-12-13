import 'package:flutter/material.dart';
import 'package:violin_design_system/violin_design_system.dart';
import 'package:violin_l10n/violin_l10n.dart';

import 'controllers/app_controller.dart';
import 'extensions/theme_data_extensions.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  void init() {}

  ThemeData get lightTheme =>
      ThemeData.light(useMaterial3: true).withAppTheme();

  ThemeData get darkTheme => ThemeData.dark(useMaterial3: true).withAppTheme();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.controller.store,
      builder: (context, value, child) {
        return MaterialApp.router(
          title: 'Violin App',
          locale: value.locale,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: value.themeMode,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: widget.controller.appRoutes.routes,
          builder: (context, child) {
            return ThemeRegistryWidget(
              lightTheme: lightTheme,
              darkTheme: darkTheme,
              child: child ?? const Offstage(),
            );
          },
        );
      },
    );
  }
}
