// import 'package:flutter/material.dart';
// import 'scan_screen.dart';

// void main() => runApp(const FarmerSetuApp());

// class FarmerSetuApp extends StatelessWidget {
//   const FarmerSetuApp({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'FarmerSetu Demo',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.green.shade700),
//         useMaterial3: true,
//         fontFamily: 'Roboto',
//       ),
//       home: const ScanScreen(),
//     );
//   }
// }
// lib/main.dart
// import 'package:farmersetu/l10n/app_localizations.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// // import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'scan_screen.dart'; 

// void main() {
//   WidgetsFlutterBinding.ensureInitialized(); 
//   runApp(const MyApp());
// }

// // -------------------------------------------------------------------
// // MyApp is Stateful to manage the dynamic locale
// // -------------------------------------------------------------------
// class MyApp extends StatefulWidget {
//   const MyApp({super.key});

//   // 👇 STATIC CURRENT LOCALE STATE
//   static Locale currentLocale = const Locale('en'); 

//   // Static method to allow child widgets (like ScanScreen) to trigger a locale change
//   static void setLocale(Locale newLocale) {
//     // We use a GlobalKey to access the State object of MyApp
//     _MyAppState? state = _key.currentState as _MyAppState?;
//     state?.setLocale(newLocale);
//   }

//   static final GlobalKey<_MyAppState> _key = GlobalKey<_MyAppState>();

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   // Method called by the static setter when the user selects a new language
//   void setLocale(Locale newLocale) {
//     setState(() {
//       MyApp.currentLocale = newLocale;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       key: MyApp._key, // Assign the static key
//       title: 'FarmerSetu AI',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//         useMaterial3: true,
//       ),
      
//       // --- LOCALIZATION CONFIGURATION ---
//       locale: MyApp.currentLocale, // Use the current state locale
//       localizationsDelegates: const [
//         AppLocalizations.delegate, // Our custom delegate
//         GlobalMaterialLocalizations.delegate,
//         GlobalWidgetsLocalizations.delegate,
//         GlobalCupertinoLocalizations.delegate,
//       ],
//       supportedLocales: const [
//         Locale('en', ''), 
//         Locale('hi', ''), 
//         Locale('te', ''), // Added Telugu support
//       ],
//       // ----------------------------------
      
//       home: const ScanScreen(),
//     );
//   }
// }
// import 'package:farmersetu/l10n/app_localizations.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'scan_screen.dart'; 

// void main() {
//   WidgetsFlutterBinding.ensureInitialized(); 
//   runApp(const MyApp());
// }

// // -------------------------------------------------------------------
// // MyApp is Stateful to manage the dynamic locale
// // -------------------------------------------------------------------
// class MyApp extends StatefulWidget {
//   const MyApp({super.key});

//   // 👇 STATIC CURRENT LOCALE STATE
//   static Locale currentLocale = const Locale('en'); 

//   // Static method to allow child widgets (like ScanScreen) to trigger a locale change
//   static void setLocale(Locale newLocale) {
//     // We use a GlobalKey to access the State object of MyApp
//     _MyAppState? state = _key.currentState as _MyAppState?;
//     state?.setLocale(newLocale);
//   }

//   // Define the GlobalKey for accessing state
//   static final GlobalKey<_MyAppState> _key = GlobalKey<_MyAppState>();

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   // Method called by the static setter when the user selects a new language
//   void setLocale(Locale newLocale) {
//     setState(() {
//       MyApp.currentLocale = newLocale;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       key: MyApp._key, // Assign the static key
//       title: 'FarmerSetu AI',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//         useMaterial3: true,
//       ),
      
//       // --- LOCALIZATION CONFIGURATION ---
//       locale: MyApp.currentLocale, // Use the current state locale
//       localizationsDelegates: const [
//         AppLocalizations.delegate, // Our custom delegate (generated from ARB files)
//         GlobalMaterialLocalizations.delegate,
//         GlobalWidgetsLocalizations.delegate,
//         GlobalCupertinoLocalizations.delegate,
//       ],
//       supportedLocales: const [
//         Locale('en', ''), 
//         Locale('hi', ''), 
//         Locale('te', ''), 
//       ],
//       // ----------------------------------
      
//       home: const ScanScreen(),
//     );
//   }
// }
import 'package:farmersetu/l10n/app_localizations.dart';
import 'package:farmersetu/landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'scan_screen.dart'; 

void main() {
  WidgetsFlutterBinding.ensureInitialized(); 
  runApp(const MyApp());
}

// -------------------------------------------------------------------
// 🔥 SIMPLIFIED: MyApp manages the state and passes the updater down
// -------------------------------------------------------------------
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // 1. State variable now lives here (private)
  Locale _currentLocale = const Locale('en'); 

  // 2. The function to update the locale, passed to children
  void _setLocale(Locale newLocale) {
    setState(() {
      _currentLocale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FarmerSetu AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      
      // --- LOCALIZATION CONFIGURATION ---
      locale: _currentLocale, // Use the state variable
      localizationsDelegates: const [
        AppLocalizations.delegate, // Our custom delegate
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales, // Use generated list
      // ----------------------------------
      
      // 3. Pass the current locale and the setter function to ScanScreen
      // home: ScanScreen(
      //   currentLocale: _currentLocale, 
      //   onLocaleChange: _setLocale, 
      // ),
      home: LandingScreen(
        currentLocale: _currentLocale, 
        onLocaleChange: _setLocale, 
      ) ,
    );
  }
}