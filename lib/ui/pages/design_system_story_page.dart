import 'package:flutter/material.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

import '../../domain/demo_design_system_loader.dart';
import '../../domain/demo_google_font.dart';
import '../widgets/ds_cover_image_widget.dart';
import '../widgets/ds_primary_button_widget.dart';
import '../widgets/ds_text_widgets.dart';
import '../widgets/panel_widget.dart';
import 'live_design_system_editor_page.dart';

class DesignSystemStoryApp extends StatefulWidget {
  const DesignSystemStoryApp({
    required this.initialDesignSystem,
    required this.loader,
    super.key,
  });

  final LoadedDemoDesignSystem initialDesignSystem;
  final DemoDesignSystemLoader loader;

  @override
  State<DesignSystemStoryApp> createState() => _DesignSystemStoryAppState();
}

class _DesignSystemStoryAppState extends State<DesignSystemStoryApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  late BlocDesignSystem _dsBloc;
  late DemoDesignSystemType _selectedType;
  late String _selectedFont;
  ThemeMode _themeMode = ThemeMode.light;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialDesignSystem.type;
    _selectedFont = _selectedType.defaultFont;
    _dsBloc = BlocDesignSystem(widget.initialDesignSystem.designSystem);
  }

  @override
  void dispose() {
    _dsBloc.dispose();
    super.dispose();
  }

  Future<void> _changeDesignSystem(DemoDesignSystemType type) async {
    if (_isLoading || type == _selectedType) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final LoadedDemoDesignSystem loaded = await widget.loader.load(type);
      final BlocDesignSystem previousBloc = _dsBloc;

      setState(() {
        _selectedType = loaded.type;
        _selectedFont = loaded.type.defaultFont;
        _themeMode = loaded.type == DemoDesignSystemType.teens
            ? ThemeMode.dark
            : ThemeMode.light;
        _dsBloc = BlocDesignSystem(loaded.designSystem);
        _isLoading = false;
      });

      previousBloc.dispose();
    } catch (error) {
      setState(() => _isLoading = false);
      _messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('No se pudo cargar el DS: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Either<ErrorItem, ModelDesignSystem>>(
      stream: _dsBloc.dsStream,
      initialData: Right<ErrorItem, ModelDesignSystem>(_dsBloc.lastGoodDs),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<Either<ErrorItem, ModelDesignSystem>> snapshot,
          ) {
            final Either<ErrorItem, ModelDesignSystem> either =
                snapshot.data ??
                Right<ErrorItem, ModelDesignSystem>(_dsBloc.lastGoodDs);
            final ModelDesignSystem designSystem = either.fold(
              (ErrorItem _) => _dsBloc.lastGoodDs,
              (ModelDesignSystem value) => value,
            );

            final ThemeData lightTheme = _themeFor(
              designSystem: designSystem,
              font: _selectedFont,
              brightness: Brightness.light,
            );
            final ThemeData darkTheme = _themeFor(
              designSystem: designSystem,
              font: _selectedFont,
              brightness: Brightness.dark,
            );

            return MaterialApp(
              title: 'Design System Switcher',
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: _messengerKey,
              theme: lightTheme,
              darkTheme: darkTheme,
              themeMode: _themeMode,
              home: DesignSystemStoryPage(
                dsBloc: _dsBloc,
                selectedType: _selectedType,
                selectedFont: _selectedFont,
                themeMode: _themeMode,
                isLoading: _isLoading,
                onTypePressed: _changeDesignSystem,
                onGoogleFontChanged: (String font) {
                  setState(() => _selectedFont = font);
                },
                onThemeModeChanged: (ThemeMode mode) {
                  setState(() => _themeMode = mode);
                },
              ),
            );
          },
    );
  }

  ThemeData _themeFor({
    required ModelDesignSystem designSystem,
    required String font,
    required Brightness brightness,
  }) {
    final ThemeData base = designSystem.toThemeData(brightness: brightness);
    final TextTheme googleTextTheme = DemoGoogleFonts.applyTo(
      font,
      base.textTheme,
    );

    return base.copyWith(
      textTheme: googleTextTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          textStyle: googleTextTheme.labelLarge,
        ),
      ),
    );
  }
}

class DesignSystemStoryPage extends StatelessWidget {
  const DesignSystemStoryPage({
    required this.dsBloc,
    required this.selectedType,
    required this.selectedFont,
    required this.themeMode,
    required this.isLoading,
    required this.onTypePressed,
    required this.onGoogleFontChanged,
    required this.onThemeModeChanged,
    super.key,
  });

  final BlocDesignSystem dsBloc;
  final DemoDesignSystemType selectedType;
  final String selectedFont;
  final ThemeMode themeMode;
  final bool isLoading;
  final ValueChanged<DemoDesignSystemType> onTypePressed;
  final ValueChanged<String> onGoogleFontChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final ModelDsExtendedTokens tokens = context.dsTokens;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacing,
                tokens.spacing,
                tokens.spacing,
                tokens.spacingXl,
              ),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _Header(selectedType: selectedType),
                        SizedBox(height: tokens.spacing),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (BuildContext context) =>
                                    LiveDesignSystemEditorPage(
                                      dsBloc: dsBloc,
                                      themeMode: themeMode,
                                      selectedFont: selectedFont,
                                      onThemeModeChanged: onThemeModeChanged,
                                      onGoogleFontChanged: onGoogleFontChanged,
                                    ),
                              ),
                            ),
                            icon: const Icon(Icons.construction_outlined),
                            label: const Text('Abrir editor vivo del DS'),
                          ),
                        ),
                        SizedBox(height: tokens.spacingLg),
                        const DsCoverImageWidget(
                          imagePath: 'assets/images/cover_design_system.png',
                          semanticLabel:
                              'Representacion visual de un sistema de diseno',
                        ),
                        SizedBox(height: tokens.spacingLg),
                        PanelWidget(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const DsTextSubtitleWidget(
                                'La vista no cambia. Cambian las decisiones.',
                              ),
                              SizedBox(height: tokens.spacing),
                              _SwitcherButtons(
                                selectedType: selectedType,
                                isLoading: isLoading,
                                onTypePressed: onTypePressed,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: tokens.spacingLg),
                        _NarrativeBlock(selectedType: selectedType),
                        SizedBox(height: tokens.spacingLg),
                        _ActionRow(selectedType: selectedType),
                        SizedBox(height: tokens.spacingXl),
                        Text(
                          selectedType.narrative,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.selectedType});

  final DemoDesignSystemType selectedType;

  @override
  Widget build(BuildContext context) {
    final ModelDsExtendedTokens tokens = context.dsTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Chip(
          label: Text(selectedType.audienceLabel),
          avatar: const Icon(Icons.tune),
        ),
        SizedBox(height: tokens.spacing),
        const DsTextHeaderWidget('Design System Switcher'),
        SizedBox(height: tokens.spacingSm),
        const DsTextSubtitleWidget(
          'Una sola pantalla para demostrar que un sistema de diseno no decora: conecta con una audiencia y materializa decisiones de producto, tono y accesibilidad.',
        ),
      ],
    );
  }
}

class _SwitcherButtons extends StatelessWidget {
  const _SwitcherButtons({
    required this.selectedType,
    required this.isLoading,
    required this.onTypePressed,
  });

  final DemoDesignSystemType selectedType;
  final bool isLoading;
  final ValueChanged<DemoDesignSystemType> onTypePressed;

  @override
  Widget build(BuildContext context) {
    final ModelDsExtendedTokens tokens = context.dsTokens;

    return Wrap(
      spacing: tokens.spacingSm,
      runSpacing: tokens.spacingSm,
      children: DemoDesignSystemType.values
          .map((DemoDesignSystemType type) {
            final bool selected = type == selectedType;

            return DsPrimaryButtonWidget(
              label: type.buttonLabel,
              icon: selected ? Icons.check_circle : Icons.palette_outlined,
              isSelected: selected,
              isEnabled: !isLoading,
              onPressed: () => onTypePressed(type),
            );
          })
          .toList(growable: false),
    );
  }
}

class _NarrativeBlock extends StatelessWidget {
  const _NarrativeBlock({required this.selectedType});

  final DemoDesignSystemType selectedType;

  @override
  Widget build(BuildContext context) {
    final ModelDsExtendedTokens tokens = context.dsTokens;

    return PanelWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const DsTextSubtitleWidget('Que estamos demostrando'),
          SizedBox(height: tokens.spacingSm),
          const DsParagraphText(
            'Un sistema de diseno es una fuente unica de verdad: define estandares, componentes reutilizables y reglas compartidas. Cuando el usuario, el proposito y la identidad estan claros, esas decisiones se convierten en tokens, tipografia, contraste, espaciado, componentes, feedback y mensajes.',
          ),
          SizedBox(height: tokens.spacing),
          _DecisionList(selectedType: selectedType),
        ],
      ),
    );
  }
}

class _DecisionList extends StatelessWidget {
  const _DecisionList({required this.selectedType});

  final DemoDesignSystemType selectedType;

  @override
  Widget build(BuildContext context) {
    final List<String> items = switch (selectedType) {
      DemoDesignSystemType.defaultDs => <String>[
        'Sistema neutro y profesional.',
        'Densidad equilibrada para lectura general.',
        'Tono claro sin exagerar la personalidad visual.',
      ],
      DemoDesignSystemType.children => <String>[
        'Botones grandes y formas redondeadas.',
        'Colores vibrantes para feedback inmediato.',
        'Lenguaje visual amable y de baja friccion.',
      ],
      DemoDesignSystemType.teens => <String>[
        'Modo oscuro y contraste expresivo.',
        'Ritmo visual mas dinamico.',
        'Personalidad fuerte sin cambiar la estructura.',
      ],
      DemoDesignSystemType.olderAdults => <String>[
        'Tipografia mas grande y legible.',
        'Alto contraste y bordes mas claros.',
        'Menor densidad para reducir carga cognitiva.',
      ],
    };

    return Column(
      children: items
          .map(
            (String item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check),
              title: Text(item),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.selectedType});

  final DemoDesignSystemType selectedType;

  @override
  Widget build(BuildContext context) {
    final ModelDsExtendedTokens tokens = context.dsTokens;

    return Wrap(
      spacing: tokens.spacingSm,
      runSpacing: tokens.spacingSm,
      children: <Widget>[
        DsPrimaryButtonWidget(
          label: 'Mostrar toast',
          icon: Icons.notifications_active_outlined,
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Feedback usando el DS: ${selectedType.buttonLabel}',
              ),
            ),
          ),
        ),
        DsPrimaryButtonWidget(
          label: 'Mostrar alerta semantica',
          icon: Icons.info_outline,
          onPressed: () => _showSemanticDialog(context),
        ),
      ],
    );
  }

  void _showSemanticDialog(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DsSemanticColorsExtension? extension =
        theme.extensions[DsSemanticColorsExtension]
            as DsSemanticColorsExtension?;
    final ModelSemanticColors? semantic = extension?.semantic;

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final Color background =
            semantic?.infoContainer ?? theme.colorScheme.primaryContainer;
        final Color foreground =
            semantic?.onInfoContainer ?? theme.colorScheme.onPrimaryContainer;

        return AlertDialog(
          backgroundColor: background,
          icon: Icon(Icons.verified_outlined, color: foreground),
          title: Text(
            'Decision semantica',
            style: theme.textTheme.titleLarge?.copyWith(color: foreground),
          ),
          content: Text(
            'El color, el tono y la jerarquia del mensaje vienen del sistema de diseno activo.',
            style: theme.textTheme.bodyLarge?.copyWith(color: foreground),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Entendido', style: TextStyle(color: foreground)),
            ),
          ],
        );
      },
    );
  }
}
