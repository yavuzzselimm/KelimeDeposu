import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/word_list_screen.dart';

class KelimeDeposuApp extends StatelessWidget {
  const KelimeDeposuApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Premium Color Palette
    const primaryColor = Color(0xFF6366F1); // Indigo 500
    const secondaryColor = Color(0xFF10B981); // Emerald 500
    const backgroundColor = Color(0xFFF8FAFC); // Slate 50
    const surfaceColor = Colors.white;
    const textColor = Color(0xFF0F172A); // Slate 900

    return MaterialApp(
      title: 'Kelime Deposu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: secondaryColor,
          surface: surfaceColor,
          background: backgroundColor,
          onSurface: textColor,
          onBackground: textColor,
        ),
        textTheme: GoogleFonts.outfitTextTheme().copyWith(
          displayLarge: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: textColor),
          titleLarge: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: textColor),
          bodyLarge: GoogleFonts.outfit(color: textColor),
        ),
        scaffoldBackgroundColor: backgroundColor,
        cardTheme: CardThemeData(
          color: surfaceColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: Colors.grey.withOpacity(0.12), width: 1),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
          iconTheme: const IconThemeData(color: textColor),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.withOpacity(0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
        ),
      ),
      home: const WordListScreen(),
    );
  }
}