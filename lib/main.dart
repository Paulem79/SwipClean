import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/l10n.dart';
import 'library.dart';
import 'screens/home.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final library = Library(await SharedPreferences.getInstance());
  runApp(
    MaterialApp(
      title: 'SwipClean',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      // Follows the system language; English when it is not supported.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeScreen(library: library),
    ),
  );
}
