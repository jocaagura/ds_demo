# Design System Switcher Demo

Demo Flutter para mostrar como un sistema de diseno materializa decisiones de producto, usuario, tono, accesibilidad y comunicacion sin cambiar la estructura de la vista.

La idea central es simple:

> La vista no cambia. Cambian las decisiones.

La app carga distintos sistemas de diseno desde archivos JSON y actualiza en vivo el `ThemeData` usado por `MaterialApp`. Esto permite comparar rapidamente como cambian colores, tipografia, espaciado, bordes, feedback y colores semanticos segun la audiencia.

## Que demuestra

- Un sistema de diseno no es decoracion: organiza decisiones reutilizables.
- La misma UI puede comunicar narrativas distintas al cambiar el DS.
- Los tokens, colores semanticos y `TextTheme` impactan directamente la experiencia.
- `BlocDesignSystem`, `dsStream`, `lastGoodDs` y `toThemeData(...)` permiten conectar el modelo del DS con Flutter.
- Una pantalla adicional permite editar el sistema de diseno en vivo.

## Sistemas incluidos

Los sistemas de diseno se cargan desde `assets/design_system/`:

- `ds_default.json`: base neutra y profesional.
- `ds_children.json`: colores vivos, formas amables y componentes mas grandes.
- `ds_teens.json`: estetica mas expresiva, moderna y con modo oscuro.
- `ds_older_adults.json`: alto contraste, mayor legibilidad y menor densidad visual.

## Funcionalidades

- Selector principal con 4 botones para cambiar el DS activo.
- Cover visual dentro de una card que responde a colores y tokens del DS.
- Texto, paneles, botones, SnackBar y AlertDialog alimentados por el tema activo.
- Editor vivo del sistema de diseno con:
  - edicion de `ColorScheme`;
  - edicion de colores semanticos;
  - edicion de tokens;
  - edicion de data viz;
  - edicion de `TextTheme`;
  - selector de fuentes usando todas las familias disponibles en `google_fonts`;
  - import/export del DS.

## Paquetes principales

- [`jocaaguraarchetype`](https://pub.dev/packages/jocaaguraarchetype)
- [`text_responsive`](https://pub.dev/packages/text_responsive)
- [`google_fonts`](https://pub.dev/packages/google_fonts)

## Estructura relevante

```txt
lib/
  domain/
    demo_design_system_loader.dart
    demo_google_font.dart
  ui/
    pages/
      design_system_story_page.dart
      live_design_system_editor_page.dart
    widgets/
      ds_cover_image_widget.dart
      ds_primary_button_widget.dart
      ds_text_widgets.dart
      panel_widget.dart

assets/
  design_system/
    ds_default.json
    ds_children.json
    ds_teens.json
    ds_older_adults.json
  images/
    cover_design_system.png
```

## Ejecutar

```bash
flutter pub get
flutter run -d chrome
```

Para Windows:

```bash
flutter run -d windows
```

Para compilar web:

```bash
flutter build web
```

## Validacion

Comandos recomendados antes de subir cambios:

```bash
dart format lib
flutter analyze
flutter build web
```
