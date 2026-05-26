import 'package:flutter/material.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

import '../../domain/demo_google_font.dart';
import '../widgets/panel_widget.dart';

class LiveDesignSystemEditorPage extends StatefulWidget {
  const LiveDesignSystemEditorPage({
    required this.dsBloc,
    required this.themeMode,
    required this.selectedFont,
    required this.onThemeModeChanged,
    required this.onGoogleFontChanged,
    super.key,
  });

  final BlocDesignSystem dsBloc;
  final ThemeMode themeMode;
  final String selectedFont;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<String> onGoogleFontChanged;

  @override
  State<LiveDesignSystemEditorPage> createState() =>
      _LiveDesignSystemEditorPageState();
}

class _LiveDesignSystemEditorPageState
    extends State<LiveDesignSystemEditorPage> {
  late ThemeMode _themeMode;
  late String _selectedFont;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.themeMode;
    _selectedFont = widget.selectedFont;
  }

  void _changeThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    widget.onThemeModeChanged(mode);
  }

  void _changeGoogleFont(String font) {
    widget.dsBloc.patchThemeTextTheme(
      target: DsThemeTarget.both,
      builder: (TextTheme current) => DemoGoogleFonts.applyTo(font, current),
    );
    setState(() => _selectedFont = font);
    widget.onGoogleFontChanged(font);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Either<ErrorItem, ModelDesignSystem>>(
      stream: widget.dsBloc.dsStream,
      initialData: Right<ErrorItem, ModelDesignSystem>(
        widget.dsBloc.lastGoodDs,
      ),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<Either<ErrorItem, ModelDesignSystem>> snapshot,
          ) {
            final Either<ErrorItem, ModelDesignSystem> either =
                snapshot.data ??
                Right<ErrorItem, ModelDesignSystem>(widget.dsBloc.lastGoodDs);

            return Scaffold(
              appBar: AppBar(
                title: const Text('Editor vivo del sistema de diseno'),
                actions: <Widget>[
                  IconButton(
                    tooltip: 'SnackBar preview',
                    icon: const Icon(Icons.notifications_active_outlined),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Feedback con el DS actual'),
                      ),
                    ),
                  ),
                ],
              ),
              body: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  if (constraints.maxWidth < 920) {
                    return ListView(
                      padding: EdgeInsets.all(context.dsTokens.spacing),
                      children: <Widget>[
                        _EditorControls(
                          dsBloc: widget.dsBloc,
                          themeMode: _themeMode,
                          selectedFont: _selectedFont,
                          onThemeModeChanged: _changeThemeMode,
                          onGoogleFontChanged: _changeGoogleFont,
                        ),
                        SizedBox(height: context.dsTokens.spacingLg),
                        _PreviewFromEither(either: either),
                      ],
                    );
                  }

                  return Row(
                    children: <Widget>[
                      SizedBox(
                        width: 360,
                        child: _EditorControls(
                          dsBloc: widget.dsBloc,
                          themeMode: _themeMode,
                          selectedFont: _selectedFont,
                          onThemeModeChanged: _changeThemeMode,
                          onGoogleFontChanged: _changeGoogleFont,
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.all(context.dsTokens.spacing),
                          children: <Widget>[
                            _PreviewFromEither(either: either),
                            SizedBox(height: context.dsTokens.spacingLg),
                            DsTokenEditorWidget(dsBloc: widget.dsBloc),
                            SizedBox(height: context.dsTokens.spacingLg),
                            DsDataVizEditorWidget(dsBloc: widget.dsBloc),
                            SizedBox(height: context.dsTokens.spacingLg),
                            DsTextThemeEditorWidget(dsBloc: widget.dsBloc),
                            SizedBox(height: context.dsTokens.spacingLg),
                            DsImportExportWidget(dsBloc: widget.dsBloc),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
    );
  }
}

class _EditorControls extends StatelessWidget {
  const _EditorControls({
    required this.dsBloc,
    required this.themeMode,
    required this.selectedFont,
    required this.onThemeModeChanged,
    required this.onGoogleFontChanged,
  });

  final BlocDesignSystem dsBloc;
  final ThemeMode themeMode;
  final String selectedFont;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<String> onGoogleFontChanged;

  @override
  Widget build(BuildContext context) {
    final ModelDsExtendedTokens tokens = context.dsTokens;

    return ListView(
      padding: EdgeInsets.all(tokens.spacing),
      children: <Widget>[
        Text(
          'Cambios en vivo',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        SizedBox(height: tokens.spacingSm),
        Text(
          'Edita tokens, colores, semantica y tipografia. La vista de preview no cambia de estructura; solo cambia el DS que la gobierna.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        SizedBox(height: tokens.spacingLg),
        _ThemeModeSegmented(value: themeMode, onChanged: onThemeModeChanged),
        SizedBox(height: tokens.spacing),
        _GoogleFontDropdown(
          selectedFont: selectedFont,
          onChanged: onGoogleFontChanged,
        ),
        SizedBox(height: tokens.spacingLg),
        Text('ColorScheme', style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: tokens.spacingSm),
        ..._colorEditorsBuilder(context, dsBloc),
        SizedBox(height: tokens.spacingLg),
        Text(
          'Colores semanticos',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: tokens.spacingSm),
        ..._semanticEditorsBuilder(context, dsBloc),
      ],
    );
  }
}

class _GoogleFontDropdown extends StatelessWidget {
  const _GoogleFontDropdown({
    required this.selectedFont,
    required this.onChanged,
  });

  final String selectedFont;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final List<String> families = DemoGoogleFonts.availableFamilies;

    return DropdownButtonFormField<String>(
      initialValue: selectedFont,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Google Font',
        prefixIcon: Icon(Icons.text_fields),
      ),
      items: families
          .map(
            (String font) => DropdownMenuItem<String>(
              value: font,
              child: _GoogleFontLabel(font),
            ),
          )
          .toList(growable: false),
      selectedItemBuilder: (BuildContext context) {
        return families
            .map((String font) => _GoogleFontLabel(font))
            .toList(growable: false);
      },
      onChanged: (String? value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}

class _GoogleFontLabel extends StatelessWidget {
  const _GoogleFontLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
      ),
    );
  }
}

class _ThemeModeSegmented extends StatelessWidget {
  const _ThemeModeSegmented({required this.value, required this.onChanged});

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ThemeMode>(
      selected: <ThemeMode>{value},
      onSelectionChanged: (Set<ThemeMode> selection) {
        if (selection.isNotEmpty) {
          onChanged(selection.first);
        }
      },
      segments: const <ButtonSegment<ThemeMode>>[
        ButtonSegment<ThemeMode>(
          value: ThemeMode.system,
          icon: Icon(Icons.brightness_auto_outlined),
          label: Text('Sistema'),
        ),
        ButtonSegment<ThemeMode>(
          value: ThemeMode.light,
          icon: Icon(Icons.light_mode_outlined),
          label: Text('Claro'),
        ),
        ButtonSegment<ThemeMode>(
          value: ThemeMode.dark,
          icon: Icon(Icons.dark_mode_outlined),
          label: Text('Oscuro'),
        ),
      ],
    );
  }
}

class _PreviewFromEither extends StatelessWidget {
  const _PreviewFromEither({required this.either});

  final Either<ErrorItem, ModelDesignSystem> either;

  @override
  Widget build(BuildContext context) {
    return either.fold(
      (ErrorItem error) => PanelWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(error.title, style: Theme.of(context).textTheme.titleLarge),
            Text(error.description),
          ],
        ),
      ),
      (ModelDesignSystem _) => const _LivePreview(),
    );
  }
}

class _LivePreview extends StatefulWidget {
  const _LivePreview();

  @override
  State<_LivePreview> createState() => _LivePreviewState();
}

class _LivePreviewState extends State<_LivePreview> {
  bool _enabled = true;
  double _progress = 0.58;
  final TextEditingController _controller = TextEditingController(
    text: 'Sistema de diseno',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ModelDsExtendedTokens tokens = context.dsTokens;
    final DsSemanticColorsExtension? semanticExtension =
        theme.extensions[DsSemanticColorsExtension]
            as DsSemanticColorsExtension?;
    final ModelSemanticColors? semantic = semanticExtension?.semantic;

    return PanelWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Preview vivo', style: theme.textTheme.headlineMedium),
          SizedBox(height: tokens.spacingSm),
          Text(
            'Mismos componentes. Nuevas decisiones.',
            style: theme.textTheme.titleMedium,
          ),
          SizedBox(height: tokens.spacing),
          Wrap(
            spacing: tokens.spacing,
            runSpacing: tokens.spacing,
            children: <Widget>[
              _PreviewCard(
                title: 'Tipografia',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Display', style: theme.textTheme.displaySmall),
                    Text('Title medium', style: theme.textTheme.titleMedium),
                    Text(
                      'Body large aplicado desde ThemeData.',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              _PreviewCard(
                title: 'Componentes',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        labelText: 'Campo editable',
                        helperText: 'InputDecorationTheme activo',
                      ),
                    ),
                    SizedBox(height: tokens.spacing),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Estado activo'),
                      value: _enabled,
                      onChanged: (bool value) =>
                          setState(() => _enabled = value),
                    ),
                    Slider(
                      value: _progress,
                      onChanged: (double value) =>
                          setState(() => _progress = value),
                    ),
                  ],
                ),
              ),
              _PreviewCard(
                title: 'Acciones',
                child: Wrap(
                  spacing: tokens.spacingSm,
                  runSpacing: tokens.spacingSm,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Primaria'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.tune),
                      label: const Text('Secundaria'),
                    ),
                    TextButton(onPressed: () {}, child: const Text('Texto')),
                  ],
                ),
              ),
              if (semantic != null)
                _PreviewCard(
                  title: 'Semantica',
                  child: Wrap(
                    spacing: tokens.spacingSm,
                    runSpacing: tokens.spacingSm,
                    children: <Widget>[
                      _SemanticChip(
                        label: 'Success',
                        background: semantic.successContainer,
                        foreground: semantic.onSuccessContainer,
                        icon: Icons.check_circle,
                      ),
                      _SemanticChip(
                        label: 'Warning',
                        background: semantic.warningContainer,
                        foreground: semantic.onWarningContainer,
                        icon: Icons.warning_amber_rounded,
                      ),
                      _SemanticChip(
                        label: 'Info',
                        background: semantic.infoContainer,
                        foreground: semantic.onInfoContainer,
                        icon: Icons.info,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ModelDsExtendedTokens tokens = context.dsTokens;

    return SizedBox(
      width: 340,
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: theme.textTheme.titleMedium),
              SizedBox(height: tokens.spacingSm),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _SemanticChip extends StatelessWidget {
  const _SemanticChip({
    required this.label,
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, color: foreground),
      label: Text(label, style: TextStyle(color: foreground)),
      backgroundColor: background,
    );
  }
}

List<Widget> _colorEditorsBuilder(
  BuildContext context,
  BlocDesignSystem dsBloc,
) {
  final Brightness brightness = Theme.of(context).brightness;
  final DsThemeTarget target = dsBloc.dsThemeTargetFromBrightness(brightness);
  final ColorScheme scheme = dsBloc
      .dsThemeFromBrightness(brightness)
      .colorScheme;

  return <Widget>[
    ColorPaletteEditWidget(
      label: 'primary',
      color: scheme.primary,
      onChangeColorAttempt: (Color color) => dsBloc.patchThemeScheme(
        target: target,
        builder: (ColorScheme current) => current.copyWith(primary: color),
      ),
    ),
    ColorPaletteEditWidget(
      label: 'primaryContainer',
      color: scheme.primaryContainer,
      onChangeColorAttempt: (Color color) => dsBloc.patchThemeScheme(
        target: target,
        builder: (ColorScheme current) =>
            current.copyWith(primaryContainer: color),
      ),
    ),
    ColorPaletteEditWidget(
      label: 'secondary',
      color: scheme.secondary,
      onChangeColorAttempt: (Color color) => dsBloc.patchThemeScheme(
        target: target,
        builder: (ColorScheme current) => current.copyWith(secondary: color),
      ),
    ),
    ColorPaletteEditWidget(
      label: 'tertiary',
      color: scheme.tertiary,
      onChangeColorAttempt: (Color color) => dsBloc.patchThemeScheme(
        target: target,
        builder: (ColorScheme current) => current.copyWith(tertiary: color),
      ),
    ),
    ColorPaletteEditWidget(
      label: 'surface',
      color: scheme.surface,
      onChangeColorAttempt: (Color color) => dsBloc.patchThemeScheme(
        target: target,
        builder: (ColorScheme current) => current.copyWith(surface: color),
      ),
    ),
    ColorPaletteEditWidget(
      label: 'onSurface',
      color: scheme.onSurface,
      onChangeColorAttempt: (Color color) => dsBloc.patchThemeScheme(
        target: target,
        builder: (ColorScheme current) => current.copyWith(onSurface: color),
      ),
    ),
    ColorPaletteEditWidget(
      label: 'outline',
      color: scheme.outline,
      onChangeColorAttempt: (Color color) => dsBloc.patchThemeScheme(
        target: target,
        builder: (ColorScheme current) => current.copyWith(outline: color),
      ),
    ),
  ];
}

List<Widget> _semanticEditorsBuilder(
  BuildContext context,
  BlocDesignSystem dsBloc,
) {
  final Brightness brightness = Theme.of(context).brightness;
  final ModelSemanticColors semantic = dsBloc.semanticFor(brightness);

  return <Widget>[
    ColorPaletteEditWidget(
      label: 'success',
      color: semantic.success,
      onChangeColorAttempt: (Color color) => dsBloc.patchSemanticPairFor(
        brightness: brightness,
        pairKey: ModelSemanticColorsKeys.success,
        background: color,
      ),
    ),
    ColorPaletteEditWidget(
      label: 'warning',
      color: semantic.warning,
      onChangeColorAttempt: (Color color) => dsBloc.patchSemanticPairFor(
        brightness: brightness,
        pairKey: ModelSemanticColorsKeys.warning,
        background: color,
      ),
    ),
    ColorPaletteEditWidget(
      label: 'info',
      color: semantic.info,
      onChangeColorAttempt: (Color color) => dsBloc.patchSemanticPairFor(
        brightness: brightness,
        pairKey: ModelSemanticColorsKeys.info,
        background: color,
      ),
    ),
    ColorPaletteEditWidget(
      label: 'infoContainer',
      color: semantic.infoContainer,
      onChangeColorAttempt: (Color color) => dsBloc.patchSemanticPairFor(
        brightness: brightness,
        pairKey: ModelSemanticColorsKeys.infoContainer,
        background: color,
      ),
    ),
  ];
}
