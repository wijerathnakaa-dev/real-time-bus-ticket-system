import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme.dart';
import 'data/app_state.dart';
import 'data/models.dart';
import 'screens/auth/sign_in_screen.dart';
import 'screens/conductor/conductor_shell.dart';
import 'screens/passenger/passenger_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final state = AppState();
  await state.init(); // loads accounts, seats and tickets saved on this phone
  runApp(CityBusApp(state: state));
}

class CityBusApp extends StatelessWidget {
  final AppState state;
  const CityBusApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'CityBus Go',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // Stay signed in after closing the app.
        home: !state.signedIn ? const SignInScreen() : (state.role == Role.conductor ? const ConductorShell() : const PassengerShell()),
        // On a wide screen (Chrome, tablet) keep the phone layout in the middle.
        builder: (context, child) {
          final w = MediaQuery.of(context).size.width;
          if (w <= 600 || child == null) return child ?? const SizedBox();
          return ColoredBox(
            color: const Color(0xFFDDE3EC),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: MediaQuery(data: MediaQuery.of(context).copyWith(size: Size(430, MediaQuery.of(context).size.height)), child: ClipRect(child: child)),
              ),
            ),
          );
        },
      ),
    );
  }
}
