import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

import 'demo_google_font.dart';

enum DemoDesignSystemType { defaultDs, children, teens, olderAdults }

extension DemoDesignSystemTypeLabel on DemoDesignSystemType {
  String get assetPath {
    return switch (this) {
      DemoDesignSystemType.defaultDs => 'assets/design_system/ds_default.json',
      DemoDesignSystemType.children => 'assets/design_system/ds_children.json',
      DemoDesignSystemType.teens => 'assets/design_system/ds_teens.json',
      DemoDesignSystemType.olderAdults =>
        'assets/design_system/ds_older_adults.json',
    };
  }

  String get buttonLabel {
    return switch (this) {
      DemoDesignSystemType.defaultDs => 'Default',
      DemoDesignSystemType.children => 'Ninos',
      DemoDesignSystemType.teens => 'Adolescentes',
      DemoDesignSystemType.olderAdults => 'Adultos mayores',
    };
  }

  String get audienceLabel {
    return switch (this) {
      DemoDesignSystemType.defaultDs => 'Sistema neutro',
      DemoDesignSystemType.children => 'Producto infantil',
      DemoDesignSystemType.teens => 'Producto adolescente',
      DemoDesignSystemType.olderAdults => 'Accesibilidad prioritaria',
    };
  }

  String get narrative {
    return switch (this) {
      DemoDesignSystemType.defaultDs =>
        'Equilibrio, consistencia y lenguaje profesional.',
      DemoDesignSystemType.children =>
        'Colores vivos, formas amables y componentes mas grandes.',
      DemoDesignSystemType.teens =>
        'Identidad, energia visual y una lectura mas dinamica.',
      DemoDesignSystemType.olderAdults =>
        'Alto contraste, tipografia amplia y menor densidad visual.',
    };
  }

  String get defaultFont {
    return switch (this) {
      DemoDesignSystemType.defaultDs => DemoGoogleFonts.lato,
      DemoDesignSystemType.children => DemoGoogleFonts.nunito,
      DemoDesignSystemType.teens => DemoGoogleFonts.montserrat,
      DemoDesignSystemType.olderAdults => DemoGoogleFonts.atkinsonHyperlegible,
    };
  }
}

class LoadedDemoDesignSystem {
  const LoadedDemoDesignSystem({
    required this.type,
    required this.designSystem,
  });

  final DemoDesignSystemType type;
  final ModelDesignSystem designSystem;
}

class DemoDesignSystemLoader {
  const DemoDesignSystemLoader();

  /// Loads a design system JSON asset and converts it into the archetype model.
  Future<LoadedDemoDesignSystem> load(DemoDesignSystemType type) async {
    final String rawJson = await rootBundle.loadString(type.assetPath);
    final Map<String, dynamic> json =
        jsonDecode(rawJson) as Map<String, dynamic>;

    return LoadedDemoDesignSystem(
      type: type,
      designSystem: ModelDesignSystem.fromJson(json),
    );
  }
}
