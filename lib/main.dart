import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/meal_provider.dart';
import 'providers/weight_provider.dart';
import 'services/weight_service.dart';
import 'utils/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Meal Provider for meal logging state
        ChangeNotifierProvider(create: (_) => MealProvider()),
        // Weight Provider for weight tracking state
        ChangeNotifierProxyProvider<AuthProvider, WeightProvider>(
          create: (context) => WeightProvider(
            weightService: WeightService(),
            userId: context.read<AuthProvider>().user?.uid ?? '',
          ),
          update: (context, auth, previous) {
            if (previous == null || previous.userId != (auth.user?.uid ?? '')) {
              return WeightProvider(
                weightService: WeightService(),
                userId: auth.user?.uid ?? '',
              );
            }
            return previous;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Calorie Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF006B3D),
            brightness: Brightness.light,
            primary: const Color(0xFF006B3D),
            secondary: const Color(0xFF4C6357),
            surface: const Color(0xFFF7FBF6),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF006B3D),
            brightness: Brightness.dark,
            primary: const Color(0xFF7DDA9D),
            secondary: const Color(0xFFB3CCBE),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        themeMode: ThemeMode.system,
        initialRoute: AppRouter.home,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
