import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "core/constants/app_constants.dart";
import "core/localization/app_localizations.dart";
import "core/theme/app_theme.dart";
import "core/utils/app_router.dart";
import "features/settings/settings_provider.dart";

void main() {
  runApp(const ProviderScope(child: CookBuddyApp()));
}

class CookBuddyApp extends ConsumerWidget {
  const CookBuddyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: createRouter(),
      locale: locale,
      supportedLocales: const [
        Locale("en"),
        Locale("ta"),
        Locale("ml"),
        Locale("hi"),
      ],
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
