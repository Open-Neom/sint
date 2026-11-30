import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:sint/core/src/domain/typedefs/core_typedefs.dart';
import 'package:sint/core/src/domain/enums/smart_management.dart';
import 'package:sint/injection/src/bind.dart';
import 'package:sint/injection/src/domain/interfaces/bindings_interface.dart';
import 'package:sint/navigation/src/domain/interfaces/sint_middleware.dart';
import 'package:sint/navigation/src/domain/models/routing.dart';
import 'package:sint/navigation/src/domain/models/sint_snackbar_style.dart';
import 'package:sint/navigation/src/router/index.dart';
import 'package:sint/navigation/src/ui/snackbar/snackbar_queue.dart';
import 'package:sint/translation/src/domain/interfaces/translations.dart';

/// Configuration for SINT's current SDK design-system host.
///
/// **Migration notice:** the theme, theme mode and scaffold messenger fields
/// use `package:flutter/material.dart` types. These supported visual contracts
/// are planned for deprecation after a stable standalone SINT replacement.
/// Standalone types cannot be assigned to them. This does not deprecate the
/// state, injection, route or translation configuration; see the
/// [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
class ConfigData {
  final ValueChanged<Routing?>? routingCallback;
  final Transition? defaultTransition;
  final VoidCallback? onInit;
  final VoidCallback? onReady;
  final VoidCallback? onDispose;
  final bool? enableLog;
  final LogWriterCallback? logWriterCallback;
  final SmartManagement smartManagement;
  final BindingsInterface? initialBinding;
  final List<Bind> binds;
  final Duration? transitionDuration;
  final bool? defaultGlobalState;
  final List<SintPage>? sintPages;
  final List<SintMiddleware> globalMiddlewares;
  final SintPage? unknownRoute;
  final RouteInformationProvider? routeInformationProvider;
  final RouteInformationParser<Object>? routeInformationParser;
  final RouterDelegate<Object>? routerDelegate;
  final BackButtonDispatcher? backButtonDispatcher;
  final List<NavigatorObserver>? navigatorObservers;
  final GlobalKey<NavigatorState>? navigatorKey;
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;
  final Map<String, Map<String, String>>? translationsKeys;
  final Translations? translations;
  final Locale? locale;
  final Locale? fallbackLocale;
  final String? initialRoute;
  final CustomTransition? customTransition;

  /// **DEPRECATED** — Use [initialRoute] + [sintPages] instead.
  @Deprecated('Use initialRoute + sintPages instead')
  final Widget? home;

  final bool testMode;
  final Key? unikey;
  final ThemeData? theme;
  final ThemeData? darkTheme;
  final ThemeMode? themeMode;
  final bool useStandaloneDesign;
  final bool useCupertinoDesign;
  final material.ThemeData? materialTheme;
  final material.ThemeData? materialDarkTheme;
  final material.ThemeData? materialHighContrastTheme;
  final material.ThemeData? materialHighContrastDarkTheme;
  final material.ThemeMode? materialThemeMode;
  final cupertino.CupertinoThemeData? cupertinoTheme;
  final GlobalKey<material.ScaffoldMessengerState>?
  materialScaffoldMessengerKey;
  final bool? defaultPopGesture;
  final bool defaultLimitedSwipe;
  final bool defaultOpaqueRoute;
  final Duration defaultTransitionDuration;
  final Curve defaultTransitionCurve;
  final Curve defaultDialogTransitionCurve;
  final Duration defaultDialogTransitionDuration;
  final Routing routing;
  final Map<String, String?> parameters;
  final SintSnackBarStyle? snackBarStyle;
  final bool translateEndpoints;
  final SnackBarQueue snackBarQueue = SnackBarQueue();

  ConfigData({
    required this.routingCallback,
    required this.defaultTransition,
    required this.onInit,
    required this.onReady,
    required this.onDispose,
    required this.enableLog,
    required this.logWriterCallback,
    required this.smartManagement,
    this.initialBinding,
    required this.binds,
    required this.transitionDuration,
    required this.defaultGlobalState,
    required this.sintPages,
    this.globalMiddlewares = const [],
    required this.unknownRoute,
    required this.routeInformationProvider,
    required this.routeInformationParser,
    required this.routerDelegate,
    required this.backButtonDispatcher,
    required this.navigatorObservers,
    required this.navigatorKey,
    required this.scaffoldMessengerKey,
    required this.translationsKeys,
    required this.translations,
    required this.locale,
    required this.fallbackLocale,
    required this.initialRoute,
    required this.customTransition,
    required this.home,
    this.theme,
    this.darkTheme,
    this.themeMode,
    this.useStandaloneDesign = false,
    this.useCupertinoDesign = false,
    this.materialTheme,
    this.materialDarkTheme,
    this.materialHighContrastTheme,
    this.materialHighContrastDarkTheme,
    this.materialThemeMode,
    this.cupertinoTheme,
    this.materialScaffoldMessengerKey,
    this.unikey,
    this.testMode = false,
    this.defaultOpaqueRoute = true,
    this.defaultTransitionDuration = const Duration(milliseconds: 300),
    this.defaultTransitionCurve = Curves.easeOutQuad,
    this.defaultDialogTransitionCurve = Curves.easeOutQuad,
    this.defaultDialogTransitionDuration = const Duration(milliseconds: 300),
    this.parameters = const {},
    required this.defaultPopGesture,
    this.defaultLimitedSwipe = true,
    this.snackBarStyle,
    this.translateEndpoints = false,
    Routing? routing,
  }) : routing = routing ?? Routing();

  ConfigData copyWith({
    // Replaces the complete standalone design configuration, including nulls.
    // Used when the application supplies new declarative theme arguments.
    ConfigData? designConfiguration,
    ValueChanged<Routing?>? routingCallback,
    Transition? defaultTransition,
    VoidCallback? onInit,
    VoidCallback? onReady,
    VoidCallback? onDispose,
    bool? enableLog,
    LogWriterCallback? logWriterCallback,
    SmartManagement? smartManagement,
    BindingsInterface? initialBinding,
    List<Bind>? binds,
    Duration? transitionDuration,
    bool? defaultGlobalState,
    List<SintPage>? pages,
    List<SintMiddleware>? globalMiddlewares,
    SintPage? unknownPage,
    RouteInformationProvider? routeInformationProvider,
    RouteInformationParser<Object>? routeInformationParser,
    RouterDelegate<Object>? routerDelegate,
    BackButtonDispatcher? backButtonDispatcher,
    List<NavigatorObserver>? navigatorObservers,
    GlobalKey<NavigatorState>? navigatorKey,
    GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey,
    Map<String, Map<String, String>>? translationsKeys,
    Translations? translations,
    Locale? locale,
    Locale? fallbackLocale,
    String? initialRoute,
    CustomTransition? customTransition,
    Widget? home,
    bool? testMode,
    Key? unikey,
    ThemeData? theme,
    ThemeData? darkTheme,
    ThemeMode? themeMode,
    bool? useStandaloneDesign,
    bool? useCupertinoDesign,
    material.ThemeData? materialTheme,
    material.ThemeData? materialDarkTheme,
    material.ThemeData? materialHighContrastTheme,
    material.ThemeData? materialHighContrastDarkTheme,
    material.ThemeMode? materialThemeMode,
    cupertino.CupertinoThemeData? cupertinoTheme,
    GlobalKey<material.ScaffoldMessengerState>? materialScaffoldMessengerKey,
    bool? defaultPopGesture,
    bool? defaultLimitedSwipe,
    bool? defaultOpaqueRoute,
    Duration? defaultTransitionDuration,
    Curve? defaultTransitionCurve,
    Curve? defaultDialogTransitionCurve,
    Duration? defaultDialogTransitionDuration,
    SintSnackBarStyle? snackBarStyle,
    bool? translateEndpoints,
    Routing? routing,
    Map<String, String?>? parameters,
  }) {
    return ConfigData(
      routingCallback: routingCallback ?? this.routingCallback,
      defaultTransition: defaultTransition ?? this.defaultTransition,
      onInit: onInit ?? this.onInit,
      onReady: onReady ?? this.onReady,
      onDispose: onDispose ?? this.onDispose,
      enableLog: enableLog ?? this.enableLog,
      logWriterCallback: logWriterCallback ?? this.logWriterCallback,
      smartManagement: smartManagement ?? this.smartManagement,
      initialBinding: initialBinding ?? this.initialBinding,
      binds: binds ?? this.binds,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      defaultGlobalState: defaultGlobalState ?? this.defaultGlobalState,
      sintPages: pages ?? sintPages,
      globalMiddlewares: globalMiddlewares ?? this.globalMiddlewares,
      unknownRoute: unknownPage ?? unknownRoute,
      routeInformationProvider:
          routeInformationProvider ?? this.routeInformationProvider,
      routeInformationParser:
          routeInformationParser ?? this.routeInformationParser,
      routerDelegate: routerDelegate ?? this.routerDelegate,
      backButtonDispatcher: backButtonDispatcher ?? this.backButtonDispatcher,
      navigatorObservers: navigatorObservers ?? this.navigatorObservers,
      navigatorKey: navigatorKey ?? this.navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey ?? this.scaffoldMessengerKey,
      translationsKeys: translationsKeys ?? this.translationsKeys,
      translations: translations ?? this.translations,
      locale: locale ?? this.locale,
      fallbackLocale: fallbackLocale ?? this.fallbackLocale,
      initialRoute: initialRoute ?? this.initialRoute,
      customTransition: customTransition ?? this.customTransition,
      // ignore: deprecated_member_use_from_same_package
      home: home ?? this.home, // Kept for backward compat until SINT 2.0
      testMode: testMode ?? this.testMode,
      unikey: unikey ?? this.unikey,
      theme: theme ?? this.theme,
      darkTheme: darkTheme ?? this.darkTheme,
      themeMode: themeMode ?? this.themeMode,
      useStandaloneDesign:
          designConfiguration?.useStandaloneDesign ??
          useStandaloneDesign ??
          this.useStandaloneDesign,
      useCupertinoDesign:
          designConfiguration?.useCupertinoDesign ??
          useCupertinoDesign ??
          this.useCupertinoDesign,
      materialTheme: designConfiguration != null
          ? designConfiguration.materialTheme
          : materialTheme ?? this.materialTheme,
      materialDarkTheme: designConfiguration != null
          ? designConfiguration.materialDarkTheme
          : materialDarkTheme ?? this.materialDarkTheme,
      materialHighContrastTheme: designConfiguration != null
          ? designConfiguration.materialHighContrastTheme
          : materialHighContrastTheme ?? this.materialHighContrastTheme,
      materialHighContrastDarkTheme: designConfiguration != null
          ? designConfiguration.materialHighContrastDarkTheme
          : materialHighContrastDarkTheme ?? this.materialHighContrastDarkTheme,
      materialThemeMode: designConfiguration != null
          ? designConfiguration.materialThemeMode
          : materialThemeMode ?? this.materialThemeMode,
      cupertinoTheme: designConfiguration != null
          ? designConfiguration.cupertinoTheme
          : cupertinoTheme ?? this.cupertinoTheme,
      materialScaffoldMessengerKey: designConfiguration != null
          ? designConfiguration.materialScaffoldMessengerKey
          : materialScaffoldMessengerKey ?? this.materialScaffoldMessengerKey,
      defaultPopGesture: defaultPopGesture ?? this.defaultPopGesture,
      defaultLimitedSwipe: defaultLimitedSwipe ?? this.defaultLimitedSwipe,
      defaultOpaqueRoute: defaultOpaqueRoute ?? this.defaultOpaqueRoute,
      defaultTransitionDuration:
          defaultTransitionDuration ?? this.defaultTransitionDuration,
      defaultTransitionCurve:
          defaultTransitionCurve ?? this.defaultTransitionCurve,
      defaultDialogTransitionCurve:
          defaultDialogTransitionCurve ?? this.defaultDialogTransitionCurve,
      defaultDialogTransitionDuration:
          defaultDialogTransitionDuration ??
          this.defaultDialogTransitionDuration,
      snackBarStyle: snackBarStyle ?? this.snackBarStyle,
      translateEndpoints: translateEndpoints ?? this.translateEndpoints,
      routing: routing ?? this.routing,
      parameters: parameters ?? this.parameters,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ConfigData &&
        other.routingCallback == routingCallback &&
        other.defaultTransition == defaultTransition &&
        other.onInit == onInit &&
        other.onReady == onReady &&
        other.onDispose == onDispose &&
        other.enableLog == enableLog &&
        other.logWriterCallback == logWriterCallback &&
        other.smartManagement == smartManagement &&
        other.initialBinding == initialBinding &&
        listEquals(other.binds, binds) &&
        other.transitionDuration == transitionDuration &&
        other.defaultGlobalState == defaultGlobalState &&
        listEquals(other.sintPages, sintPages) &&
        listEquals(other.globalMiddlewares, globalMiddlewares) &&
        other.unknownRoute == unknownRoute &&
        other.routeInformationProvider == routeInformationProvider &&
        other.routeInformationParser == routeInformationParser &&
        other.routerDelegate == routerDelegate &&
        other.backButtonDispatcher == backButtonDispatcher &&
        listEquals(other.navigatorObservers, navigatorObservers) &&
        other.navigatorKey == navigatorKey &&
        other.scaffoldMessengerKey == scaffoldMessengerKey &&
        mapEquals(other.translationsKeys, translationsKeys) &&
        other.translations == translations &&
        other.locale == locale &&
        other.fallbackLocale == fallbackLocale &&
        other.initialRoute == initialRoute &&
        other.customTransition == customTransition &&
        // ignore: deprecated_member_use_from_same_package
        other.home == home &&
        other.testMode == testMode &&
        other.unikey == unikey &&
        other.theme == theme &&
        other.darkTheme == darkTheme &&
        other.themeMode == themeMode &&
        other.useStandaloneDesign == useStandaloneDesign &&
        other.useCupertinoDesign == useCupertinoDesign &&
        other.materialTheme == materialTheme &&
        other.materialDarkTheme == materialDarkTheme &&
        other.materialHighContrastTheme == materialHighContrastTheme &&
        other.materialHighContrastDarkTheme == materialHighContrastDarkTheme &&
        other.materialThemeMode == materialThemeMode &&
        other.cupertinoTheme == cupertinoTheme &&
        other.materialScaffoldMessengerKey == materialScaffoldMessengerKey &&
        other.defaultPopGesture == defaultPopGesture &&
        other.defaultLimitedSwipe == defaultLimitedSwipe &&
        other.defaultOpaqueRoute == defaultOpaqueRoute &&
        other.defaultTransitionDuration == defaultTransitionDuration &&
        other.defaultTransitionCurve == defaultTransitionCurve &&
        other.defaultDialogTransitionCurve == defaultDialogTransitionCurve &&
        other.defaultDialogTransitionDuration ==
            defaultDialogTransitionDuration &&
        other.routing == routing &&
        other.snackBarStyle == snackBarStyle &&
        other.translateEndpoints == translateEndpoints &&
        mapEquals(other.parameters, parameters);
  }

  @override
  int get hashCode {
    return routingCallback.hashCode ^
        defaultTransition.hashCode ^
        onInit.hashCode ^
        onReady.hashCode ^
        onDispose.hashCode ^
        enableLog.hashCode ^
        logWriterCallback.hashCode ^
        smartManagement.hashCode ^
        initialBinding.hashCode ^
        binds.hashCode ^
        transitionDuration.hashCode ^
        defaultGlobalState.hashCode ^
        sintPages.hashCode ^
        globalMiddlewares.hashCode ^
        unknownRoute.hashCode ^
        routeInformationProvider.hashCode ^
        routeInformationParser.hashCode ^
        routerDelegate.hashCode ^
        backButtonDispatcher.hashCode ^
        navigatorObservers.hashCode ^
        navigatorKey.hashCode ^
        scaffoldMessengerKey.hashCode ^
        translationsKeys.hashCode ^
        translations.hashCode ^
        locale.hashCode ^
        fallbackLocale.hashCode ^
        initialRoute.hashCode ^
        customTransition.hashCode ^
        // ignore: deprecated_member_use_from_same_package
        home.hashCode ^
        testMode.hashCode ^
        unikey.hashCode ^
        theme.hashCode ^
        darkTheme.hashCode ^
        themeMode.hashCode ^
        useStandaloneDesign.hashCode ^
        useCupertinoDesign.hashCode ^
        materialTheme.hashCode ^
        materialDarkTheme.hashCode ^
        materialHighContrastTheme.hashCode ^
        materialHighContrastDarkTheme.hashCode ^
        materialThemeMode.hashCode ^
        cupertinoTheme.hashCode ^
        materialScaffoldMessengerKey.hashCode ^
        defaultPopGesture.hashCode ^
        defaultLimitedSwipe.hashCode ^
        defaultOpaqueRoute.hashCode ^
        defaultTransitionDuration.hashCode ^
        defaultTransitionCurve.hashCode ^
        defaultDialogTransitionCurve.hashCode ^
        defaultDialogTransitionDuration.hashCode ^
        routing.hashCode ^
        snackBarStyle.hashCode ^
        translateEndpoints.hashCode ^
        parameters.hashCode;
  }
}
