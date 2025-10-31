import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_lms/core/di/injection_container.dart';
import 'package:flutter_lms/core/routing/app_router.dart';
import 'package:flutter_lms/core/theme/app_theme.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase (only if not already initialized)
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    
    // Initialize dependency injection
    await initializeDependencies();
    
    runApp(const LMSApp());
  } catch (e) {
    // If Firebase initialization fails, show error screen
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 24),
                const Text(
                  'Firebase Configuration Required',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error: ${e.toString()}',
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Please configure Firebase:\n\n'
                  '1. Run: flutterfire configure\n'
                  '2. Or manually update firebase_options.dart\n\n'
                  'See README.md for details',
                  style: TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ),);
  }
}

class LMSApp extends StatefulWidget {
  const LMSApp({super.key});

  @override
  State<LMSApp> createState() => _LMSAppState();
}

class _LMSAppState extends State<LMSApp> {
  late final AuthBloc _authBloc;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>()..add(const AuthEvent.checkAuthStatus());
    _appRouter = AppRouter(_authBloc);
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
      ],
      child: MaterialApp.router(
        title: 'Flutter LMS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: _appRouter.router,
        localizationsDelegates: const [
          // Add localization delegates here
        ],
        supportedLocales: const [
          Locale('en', ''),
        ],
      ),
    );
  }
}
