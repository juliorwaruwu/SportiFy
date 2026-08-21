import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:shopify_application/firebase_options.dart';
import 'package:shopify_application/config/theme.dart';
import 'package:shopify_application/models/auth_provider.dart' as auth;
import 'package:shopify_application/models/cart_provider.dart';
import 'package:shopify_application/models/wishlist_provider.dart';
import 'package:shopify_application/models/history_provider.dart';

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
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => auth.AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Listen to auth state and wire cart when user logs in
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null && mounted) {
        final cartProvider = Provider.of<CartProvider>(context, listen: false);
        cartProvider.listenCart(user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sportify',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/sign_up': (context) => const SignUpPage(),
        '/home': (context) => const SportyApp(),
        '/home_nav': (context) => const SportyApp(),
      },
    );
  }
}
