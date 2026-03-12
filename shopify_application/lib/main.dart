import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:shopify_application/firebase_options.dart';
import 'package:shopify_application/config/theme.dart';
import 'package:shopify_application/models/cart_provider.dart';

// 🧭 Screens
import 'package:shopify_application/screens/splash/splash_page.dart';
import 'package:shopify_application/screens/auth/login_page.dart';
import 'package:shopify_application/screens/auth/register_page.dart';
import 'package:shopify_application/screens/home/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    /// 🧩 Provider untuk global Cart state
    ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Sportify", 
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: "/splash",
      routes: {
        "/splash": (context) => const SplashScreen(),
        "/login": (context) => LoginPage(),
        "/sign_up": (context) => SignUpPage(),
        "/home": (context) => const SportyApp(),   // Halaman utama
        "/home_nav": (context) => const SportyApp(), // Alias
      },
    );
  }
}
