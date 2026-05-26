import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DemoGoogleFonts {
  const DemoGoogleFonts._();

  static const String lato = 'Lato';
  static const String nunito = 'Nunito';
  static const String montserrat = 'Montserrat';
  static const String atkinsonHyperlegible = 'Atkinson Hyperlegible';

  static List<String> get availableFamilies {
    final List<String> families = GoogleFonts.asMap().keys.toList();
    families.sort();
    return families;
  }

  static TextTheme applyTo(String family, TextTheme base) {
    return GoogleFonts.getTextTheme(family, base);
  }
}
