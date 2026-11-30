import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;

import 'package:sint/core/sint_core.dart';
import 'package:sint/injection/sint_injection.dart';
import 'package:sint/translation/sint_translation.dart';
import 'package:sint/navigation/src/domain/enums/transition.dart';
import 'package:sint/navigation/src/router/route_decoder.dart';
import 'package:sint/navigation/src/domain/extensions/event_loop_extension.dart';
import 'package:sint/navigation/src/domain/extensions/navigation_extensions.dart';
import 'package:sint/navigation/src/router/sint_page.dart';
import 'package:sint/navigation/src/sint_navigation_observer.dart';
import 'package:sint/navigation/src/router/sint_information_parser.dart';
import 'package:sint/navigation/src/router/sint_test_mode.dart';
import 'package:sint/navigation/src/domain/extensions/context_extensions.dart';
import 'package:sint/navigation/src/domain/models/config_data.dart';
import 'package:sint/navigation/src/router/sint_delegate.dart';
import 'package:sint/navigation/src/router/router_report_manager.dart';

class SintRoot extends StatefulWidget {
  const SintRoot({super.key, required this.config, required this.child});
  final ConfigData config;
  final Widget child;
  @override
  State<SintRoot> createState() => SintRootState();

  static bool get treeInitialized => SintRootState._controller != null;

  static SintRootState of(BuildContext context) {
    // Handles the case where the input context is a navigator element.
    SintRootState? root;
    if (context is StatefulElement && context.state is SintRootState) {
      root = context.state as SintRootState;
    }
    root = context.findRootAncestorStateOfType<SintRootState>() ?? root;
    assert(() {
      if (root == null) {
        throw FlutterError(
          'SintRoot operation requested with a context that does not include a SintRoot.\n'
          'The context used must be that of a '
          'widget that is a descendant of a SintRoot widget.',
        );
      }
      return true;
    }());
    return root!;
  }
}

class SintRootState extends State<SintRoot> with WidgetsBindingObserver {
  static SintRootState? _controller;
  static SintRootState get controller {
    if (_controller == null) {
      throw Exception('SintRoot is not part of the three');
    } else {
      return _controller!;
    }
  }

  late ConfigData config;
  List<Bind<dynamic>> _rootBinds = const <Bind<dynamic>>[];
  bool? _refreshRoutesAfterReassemble;

  @override
  void initState() {
    config = widget.config;
    SintRootState._controller = this;
    SintEngine.instance.addObserver(this);
    onInit();
    super.initState();
  }

  @override
  void reassemble() {
    super.reassemble();
    _refreshRoutesAfterReassemble = true;
  }

  void onClose() {
    config.onDispose?.call();
    Sint.clearTranslations();
    Sint.pathTranslator = null;
    config.snackBarQueue.disposeControllers();
    for (final nestedDelegate in keys.values) {
      nestedDelegate.clearActiveState();
    }
    keys.clear();
    RouterReportManager.instance.clearRouteKeys();
    RouterReportManager.dispose();
    Sint.resetInstance(clearRouteBindings: true);
    _controller = null;
    SintEngine.instance.removeObserver(this);
  }

  @override
  void didUpdateWidget(covariant SintRoot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.config;
    final next = widget.config;
    if (_refreshRoutesAfterReassemble == true &&
        next.sintPages != null &&
        config.routerDelegate is SintDelegate) {
      _refreshRoutesAfterReassemble = false;
      (config.routerDelegate as SintDelegate).refreshRoutes(next.sintPages!);
    }
    if (next.useStandaloneDesign &&
        (previous.useStandaloneDesign != next.useStandaloneDesign ||
            previous.useCupertinoDesign != next.useCupertinoDesign ||
            previous.materialTheme != next.materialTheme ||
            previous.materialDarkTheme != next.materialDarkTheme ||
            previous.materialHighContrastTheme !=
                next.materialHighContrastTheme ||
            previous.materialHighContrastDarkTheme !=
                next.materialHighContrastDarkTheme ||
            previous.materialThemeMode != next.materialThemeMode ||
            previous.cupertinoTheme != next.cupertinoTheme ||
            previous.materialScaffoldMessengerKey !=
                next.materialScaffoldMessengerKey)) {
      // Only changed declarative arguments replace runtime values. Updating a
      // messenger key, for example, must not undo an imperative theme change.
      T? changedValue<T>(T? oldValue, T? newValue, T? runtimeValue) =>
          oldValue != newValue ? newValue : runtimeValue;
      config = config.copyWith(
        designConfiguration: next.copyWith(
          useStandaloneDesign: next.useStandaloneDesign,
          useCupertinoDesign: next.useCupertinoDesign,
          materialTheme: changedValue(
            previous.materialTheme,
            next.materialTheme,
            config.materialTheme,
          ),
          materialDarkTheme: changedValue(
            previous.materialDarkTheme,
            next.materialDarkTheme,
            config.materialDarkTheme,
          ),
          materialHighContrastTheme: changedValue(
            previous.materialHighContrastTheme,
            next.materialHighContrastTheme,
            config.materialHighContrastTheme,
          ),
          materialHighContrastDarkTheme: changedValue(
            previous.materialHighContrastDarkTheme,
            next.materialHighContrastDarkTheme,
            config.materialHighContrastDarkTheme,
          ),
          materialThemeMode: changedValue(
            previous.materialThemeMode,
            next.materialThemeMode,
            config.materialThemeMode,
          ),
          cupertinoTheme: changedValue(
            previous.cupertinoTheme,
            next.cupertinoTheme,
            config.cupertinoTheme,
          ),
          materialScaffoldMessengerKey: changedValue(
            previous.materialScaffoldMessengerKey,
            next.materialScaffoldMessengerKey,
            config.materialScaffoldMessengerKey,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    onClose();
    super.dispose();
  }

  void onInit() {
    Sint.smartManagement = config.smartManagement;
    Sint.isLogEnable = config.enableLog ?? kDebugMode;
    Sint.log = config.logWriterCallback ?? defaultLogWriterCallback;
    SintDiagnostics.instance.registerServiceExtensions();
    final dynamic initialDeps = config.initialBinding?.dependencies();
    if (config.binds.isNotEmpty || initialDeps is List<Bind>) {
      _rootBinds = <Bind<dynamic>>[
        ...config.binds,
        if (initialDeps is List<Bind>) ...initialDeps,
      ];
    }

    // ignore: deprecated_member_use_from_same_package
    if (config.routerDelegate == null &&
        config.sintPages == null &&
        config.home == null) {
      throw ArgumentError(
        'You need to provide sintPages (recommended) or home (deprecated). '
        'Use initialRoute + sintPages for string-based routing.',
      );
    }

    if (config.routerDelegate == null) {
      // ignore: deprecated_member_use_from_same_package
      final resolvedPages =
          config.sintPages ??
          [
            SintPage(
              // ignore: deprecated_member_use_from_same_package
              name: cleanRouteName("/${config.home.runtimeType}"),
              // ignore: deprecated_member_use_from_same_package
              page: () => config.home!,
            ),
          ];
      final newDelegate = SintDelegate.createDelegate(
        pages: resolvedPages,
        globalMiddlewares: config.globalMiddlewares,
        initialRoute: config.initialRoute ?? resolvedPages.first.name,
        notFoundRoute: config.unknownRoute,
        navigatorKey: config.navigatorKey,
        navigatorObservers: (config.navigatorObservers == null
            ? <NavigatorObserver>[
                SintNavigationObserver(config.routingCallback, Sint.routing),
              ]
            : <NavigatorObserver>[
                SintNavigationObserver(config.routingCallback, config.routing),
                ...config.navigatorObservers!,
              ]),
      );
      config = config.copyWith(routerDelegate: newDelegate);
    }

    if (config.routeInformationParser == null &&
        config.routerDelegate is SintDelegate) {
      final newRouteInformationParser =
          SintInformationParser.createInformationParser(
            initialRoute:
                config.initialRoute ??
                config.sintPages?.first.name ??
                // ignore: deprecated_member_use_from_same_package
                cleanRouteName("/${config.home.runtimeType}"),
          );

      config = config.copyWith(
        routeInformationParser: newRouteInformationParser,
      );
    }

    if (config.locale != null) Sint.locale = config.locale;

    if (config.fallbackLocale != null) {
      Sint.fallbackLocale = config.fallbackLocale;
    }

    if (config.translations != null) {
      Sint.addTranslations(config.translations!.keys);
    } else if (config.translationsKeys != null) {
      Sint.addTranslations(config.translationsKeys!);
    }

    // Build path translator for URL segment localization (web).
    if (config.translateEndpoints) {
      if (config.routerDelegate is! SintDelegate) {
        throw ArgumentError('translateEndpoints requires a SintDelegate.');
      }
      final delegate = config.routerDelegate as SintDelegate;
      final segments = PathTranslator.extractSegments(
        delegate.registeredRoutes,
      );
      Sint.pathTranslator = PathTranslator.build(
        translations: Sint.translations,
        routeSegments: segments,
      );
    }

    Sint.smartManagement = config.smartManagement;
    config.onInit?.call();

    Sint.isLogEnable = config.enableLog ?? kDebugMode;
    Sint.log = config.logWriterCallback ?? defaultLogWriterCallback;

    if (config.defaultTransition == null && config.customTransition == null) {
      config = config.copyWith(defaultTransition: getThemeTransition());
    }

    Future(() => onReady());
  }

  set parameters(Map<String, String?> newParameters) {
    config = config.copyWith(parameters: newParameters);
  }

  set testMode(bool isTest) {
    config = config.copyWith(testMode: isTest);
    SintTestMode.active = isTest;
  }

  void onReady() {
    config.onReady?.call();
  }

  Transition? getThemeTransition() {
    // On web, use lightweight fade transitions by default to avoid
    // heavy GPU-intensive animations that can cause jank in browsers.
    if (kIsWeb) return Transition.fade;

    if (config.useStandaloneDesign) {
      if (config.useCupertinoDesign) return Transition.cupertino;
      final theme = config.materialTheme ?? material.ThemeData();
      return switch (theme.pageTransitionsTheme.builders[theme.platform]) {
        cupertino.CupertinoPageTransitionsBuilder() => Transition.cupertino,
        material.ZoomPageTransitionsBuilder() => Transition.zoom,
        material.FadeUpwardsPageTransitionsBuilder() => Transition.fade,
        material.OpenUpwardsPageTransitionsBuilder() => Transition.native,
        _ => null,
      };
    }

    final platform = context.theme.platform;
    final matchingTransition =
        Sint.theme.pageTransitionsTheme.builders[platform];
    switch (matchingTransition) {
      case CupertinoPageTransitionsBuilder():
        return Transition.cupertino;
      case ZoomPageTransitionsBuilder():
        return Transition.zoom;
      case FadeUpwardsPageTransitionsBuilder():
        return Transition.fade;
      case OpenUpwardsPageTransitionsBuilder():
        return Transition.native;
      default:
        return null;
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    Sint.asap(() {
      final locale = Sint.deviceLocale;
      if (locale != null) {
        Sint.updateLocale(locale);
      }
    });
  }

  /// Sets a theme from `package:flutter/material.dart` on the SDK host.
  ///
  /// **Migration notice:** standalone `material_ui.ThemeData` is a different
  /// type. This API remains supported pending a stable standalone replacement.
  /// See the [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
  void setTheme(ThemeData value) {
    if (config.darkTheme == null) {
      config = config.copyWith(theme: value);
    } else {
      if (value.brightness == Brightness.light) {
        config = config.copyWith(theme: value);
      } else {
        config = config.copyWith(darkTheme: value);
      }
    }
    update();
  }

  /// Sets a theme mode from `package:flutter/material.dart` on the SDK host.
  ///
  /// **Migration notice:** standalone `material_ui.ThemeMode` is a different
  /// type. This API remains supported pending a stable standalone replacement.
  /// See the [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
  void setThemeMode(ThemeMode value) {
    config = config.copyWith(themeMode: value);
    update();
  }

  /// Changes the standalone Material theme without converting legacy types.
  void setMaterialTheme(material.ThemeData value) {
    if (!config.useStandaloneDesign) {
      throw StateError('setMaterialTheme requires a standalone SintApp.');
    }
    config =
        config.materialDarkTheme != null && value.brightness == Brightness.dark
        ? config.copyWith(materialDarkTheme: value)
        : config.copyWith(materialTheme: value);
    update();
  }

  /// Changes the standalone Material light/dark selection.
  void setMaterialThemeMode(material.ThemeMode value) {
    if (!config.useStandaloneDesign) {
      throw StateError('setMaterialThemeMode requires a standalone SintApp.');
    }
    config = config.copyWith(materialThemeMode: value);
    update();
  }

  /// Changes the standalone Cupertino theme.
  void setCupertinoTheme(cupertino.CupertinoThemeData value) {
    if (!config.useStandaloneDesign) {
      throw StateError('setCupertinoTheme requires a standalone SintApp.');
    }
    config = config.copyWith(cupertinoTheme: value);
    update();
  }

  void restartApp() {
    config = config.copyWith(unikey: UniqueKey());
    update();
  }

  void update() {
    context.visitAncestorElements((element) {
      element.markNeedsBuild();
      return false;
    });
  }

  GlobalKey<NavigatorState> get key => rootDelegate.navigatorKey;

  SintDelegate get rootDelegate => config.routerDelegate as SintDelegate;

  RouteInformationParser<Object> get informationParser =>
      config.routeInformationParser!;

  GlobalKey<NavigatorState>? addKey(GlobalKey<NavigatorState> newKey) {
    rootDelegate.navigatorKey = newKey;
    return key;
  }

  Map<String, SintDelegate> keys = {};

  SintDelegate? nestedKey(String? key) {
    if (key == null) {
      return rootDelegate;
    }
    keys.putIfAbsent(
      key,
      () => SintDelegate(
        showHashOnUrl: true,
        //debugLabel: 'SINT nested key: ${key.toString()}',
        pages: RouteDecoder.fromRoute(key).currentChildren ?? [],
      ),
    );
    return keys[key];
  }

  @override
  Widget build(BuildContext context) {
    if (_rootBinds.isNotEmpty) {
      return Binds(binds: _rootBinds, child: widget.child);
    }
    return widget.child;
  }

  String cleanRouteName(String name) {
    name = name.replaceAll('() => ', '');

    if (!name.startsWith('/')) {
      name = '/$name';
    }
    return Uri.tryParse(name)?.toString() ?? name;
  }
}
