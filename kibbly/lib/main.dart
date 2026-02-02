import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'utils/theme.dart';
import 'routes/app_router.dart';
import 'providers/providers.dart';
import 'l10n/locale_provider.dart';

/// Provider that tracks whether age verification has been completed.
final ageVerifiedProvider = StateProvider<bool>((ref) => false);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Firebase App Check — prevents unauthorized API access
  try {
    if (kIsWeb) {
      // Skip App Check on web debug — no reCAPTCHA key configured yet
      if (!kDebugMode) {
        await FirebaseAppCheck.instance.activate(
          webProvider: ReCaptchaEnterpriseProvider('YOUR_RECAPTCHA_SITE_KEY'),
        );
      }
    } else {
      await FirebaseAppCheck.instance.activate(
        androidProvider: kDebugMode
            ? AndroidProvider.debug
            : AndroidProvider.playIntegrity,
        appleProvider: kDebugMode
            ? AppleProvider.debug
            : AppleProvider.deviceCheck,
      );
    }
  } catch (e) {
    debugPrint('App Check activation failed: $e');
  }

  // Check age verification status from SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final isAgeVerified = prefs.getBool('age_verified') ?? false;

  runApp(
    ProviderScope(
      overrides: [
        ageVerifiedProvider.overrideWith((ref) => isAgeVerified),
      ],
      child: const KibblyApp(),
    ),
  );
}

class KibblyApp extends ConsumerWidget {
  const KibblyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final profileState = ref.watch(userProfileProvider);
    final locale = ref.watch(localeProvider);

    final isLoggedIn = authState.valueOrNull != null;
    final hasFamily = profileState.valueOrNull?.hasFamily ?? false;

    final isAgeVerified = ref.watch(ageVerifiedProvider);

    final router = AppRouter.router(
      isLoggedIn: isLoggedIn,
      hasFamily: hasFamily,
      isAgeVerified: isAgeVerified,
    );

    return MaterialApp.router(
      title: 'Kibbly',
      debugShowCheckedModeBanner: false,
      theme: KibblyTheme.lightTheme,
      routerConfig: router,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
