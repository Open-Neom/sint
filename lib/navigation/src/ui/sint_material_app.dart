import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sint/core/sint_core.dart';
import 'package:sint/injection/sint_injection.dart';
import 'package:sint/navigation/src/domain/models/sint_snackbar_style.dart';
import 'package:sint/navigation/src/domain/models/config_data.dart';
import 'package:sint/navigation/src/domain/models/routing.dart';
import 'package:sint/translation/sint_translation.dart';
import 'package:sint/navigation/src/router/sint_page.dart';
import 'package:sint/navigation/src/domain/enums/transition.dart';
import 'package:sint/navigation/src/domain/interfaces/custom_transition.dart';
import 'package:sint/navigation/src/domain/interfaces/sint_middleware.dart';
import 'package:sint/navigation/src/ui/sint_root.dart';

/// A SINT application using Material widgets bundled with the Flutter SDK.
///
/// **Migration notice — SDK Material integration.**
/// This API remains supported. Its themes, theme mode and scaffold messenger
/// key use types from `package:flutter/material.dart`, which are distinct from
/// standalone `material_ui` types. Keep SDK types when using this constructor.
///
/// For standalone `material_ui` and `cupertino_ui` packages (Flutter 3.47+),
/// use `SintApp`. See the [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
class SintMaterialApp extends StatelessWidget {
  final GlobalKey<NavigatorState>? navigatorKey;
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  /// **DEPRECATED** — Use [initialRoute] + [sintPages] instead.
  ///
  /// The `home` widget creates an implicit route that conflicts with
  /// the string-based routing system (`initialRoute` + `sintPages`).
  /// When both are provided, priority is ambiguous and the route tree
  /// becomes inconsistent. Always define routes via [sintPages] and
  /// set [initialRoute] to the desired starting route name.
  @Deprecated(
    'Use initialRoute + sintPages instead. '
    'home will be removed in SINT 3.0.0.',
  )
  final Widget? home;

  final Map<String, WidgetBuilder>? routes;
  final String? initialRoute;
  final RouteFactory? onGenerateRoute;
  final InitialRouteListFactory? onGenerateInitialRoutes;
  final RouteFactory? onUnknownRoute;
  final List<NavigatorObserver>? navigatorObservers;
  final TransitionBuilder? builder;
  final String title;
  final GenerateAppTitle? onGenerateTitle;
  final ThemeData? theme;
  final ThemeData? darkTheme;
  final ThemeMode themeMode;
  final CustomTransition? customTransition;
  final Color? color;
  final Map<String, Map<String, String>>? translationsKeys;
  final Translations? translations;
  final TextDirection? textDirection;
  final Locale? locale;
  final Locale? fallbackLocale;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final LocaleListResolutionCallback? localeListResolutionCallback;
  final LocaleResolutionCallback? localeResolutionCallback;
  final Iterable<Locale> supportedLocales;
  final bool showPerformanceOverlay;
  final bool checkerboardRasterCacheImages;
  final bool checkerboardOffscreenLayers;
  final bool showSemanticsDebugger;
  final bool debugShowCheckedModeBanner;
  final Map<LogicalKeySet, Intent>? shortcuts;
  final ScrollBehavior? scrollBehavior;
  final ThemeData? highContrastTheme;
  final ThemeData? highContrastDarkTheme;
  final Map<Type, Action<Intent>>? actions;
  final bool debugShowMaterialGrid;
  final ValueChanged<Routing?>? routingCallback;
  final Transition? defaultTransition;
  final bool? opaqueRoute;
  final VoidCallback? onInit;
  final VoidCallback? onReady;
  final VoidCallback? onDispose;
  final bool? enableLog;
  final LogWriterCallback? logWriterCallback;
  final bool? popGesture;
  final bool? limitedSwipe;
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
  final RouterConfig<Object>? routerConfig;
  final BackButtonDispatcher? backButtonDispatcher;
  final SintSnackBarStyle? snackBarStyle;
  final bool useInheritedMediaQuery;
  final bool translateEndpoints;

  /// Creates an app using SDK Material types.
  ///
  /// **Migration notice:** this integration remains supported; see
  /// [SintMaterialApp] for the planned deprecation and migration guide.
  const SintMaterialApp({
    super.key,
    this.navigatorKey,
    this.scaffoldMessengerKey,
    this.home,
    Map<String, Widget Function(BuildContext)> this.routes =
        const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.useInheritedMediaQuery = false,
    List<NavigatorObserver> this.navigatorObservers =
        const <NavigatorObserver>[],
    this.builder,
    this.textDirection,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.themeMode = ThemeMode.system,
    this.locale,
    this.fallbackLocale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.debugShowMaterialGrid = false,
    this.showPerformanceOverlay = false,
    this.checkerboardRasterCacheImages = false,
    this.checkerboardOffscreenLayers = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.scrollBehavior,
    this.customTransition,
    this.translationsKeys,
    this.translations,
    this.onInit,
    this.onReady,
    this.onDispose,
    this.routingCallback,
    this.defaultTransition,
    this.sintPages,
    this.globalMiddlewares = const [],
    this.opaqueRoute,
    this.enableLog = kDebugMode,
    this.logWriterCallback,
    this.popGesture,
    this.limitedSwipe,
    this.transitionDuration,
    this.defaultGlobalState,
    this.smartManagement = SmartManagement.full,
    this.initialBinding,
    this.binds = const [],
    this.unknownRoute,
    this.snackBarStyle,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.actions,
    this.translateEndpoints = false,
  }) : routeInformationProvider = null,
       backButtonDispatcher = null,
       routeInformationParser = null,
       routerDelegate = null,
       routerConfig = null;

  /// Creates a router app using SDK Material types.
  ///
  /// **Migration notice:** this integration remains supported; see
  /// [SintMaterialApp] for the planned deprecation and migration guide.
  const SintMaterialApp.router({
    super.key,
    this.routeInformationProvider,
    this.scaffoldMessengerKey,
    this.routeInformationParser,
    this.routerDelegate,
    this.routerConfig,
    this.backButtonDispatcher,
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.useInheritedMediaQuery = false,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.themeMode = ThemeMode.system,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.debugShowMaterialGrid = false,
    this.showPerformanceOverlay = false,
    this.checkerboardRasterCacheImages = false,
    this.checkerboardOffscreenLayers = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.scrollBehavior,
    this.actions,
    this.customTransition,
    this.translationsKeys,
    this.translations,
    this.textDirection,
    this.fallbackLocale,
    this.routingCallback,
    this.defaultTransition,
    this.opaqueRoute,
    this.onInit,
    this.onReady,
    this.onDispose,
    this.enableLog = kDebugMode,
    this.logWriterCallback,
    this.popGesture,
    this.limitedSwipe,
    this.smartManagement = SmartManagement.full,
    this.initialBinding,
    this.binds = const [],
    this.transitionDuration,
    this.defaultGlobalState,
    this.sintPages,
    this.globalMiddlewares = const [],
    this.navigatorObservers,
    this.unknownRoute,
    this.snackBarStyle,
    this.translateEndpoints = false,
  }) : navigatorKey = null,
       onGenerateRoute = null,
       // ignore: deprecated_member_use_from_same_package
       home = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       routes = null,
       initialRoute = null;

  @override
  Widget build(BuildContext context) {
    return SintRoot(
      config: ConfigData(
        backButtonDispatcher:
            routerConfig?.backButtonDispatcher ?? backButtonDispatcher,
        binds: binds,
        customTransition: customTransition,
        defaultGlobalState: defaultGlobalState,
        defaultTransition: defaultTransition,
        enableLog: enableLog,
        fallbackLocale: fallbackLocale,
        sintPages: sintPages,
        globalMiddlewares: globalMiddlewares,
        // ignore: deprecated_member_use_from_same_package
        home: home,
        initialRoute: initialRoute,
        locale: locale,
        logWriterCallback: logWriterCallback,
        navigatorKey: navigatorKey,
        navigatorObservers: navigatorObservers,
        onDispose: onDispose,
        onInit: onInit,
        onReady: onReady,
        routeInformationParser:
            routerConfig?.routeInformationParser ?? routeInformationParser,
        routeInformationProvider:
            routerConfig?.routeInformationProvider ?? routeInformationProvider,
        routerDelegate: routerConfig?.routerDelegate ?? routerDelegate,
        routingCallback: routingCallback,
        scaffoldMessengerKey: scaffoldMessengerKey,
        smartManagement: smartManagement,
        initialBinding: initialBinding,
        transitionDuration: transitionDuration,
        translations: translations,
        translationsKeys: translationsKeys,
        unknownRoute: unknownRoute,
        theme: theme,
        darkTheme: darkTheme,
        themeMode: themeMode,
        defaultPopGesture: popGesture,
        defaultLimitedSwipe: limitedSwipe ?? true,
        defaultOpaqueRoute: opaqueRoute ?? true,
        snackBarStyle: snackBarStyle,
        translateEndpoints: translateEndpoints,
      ),
      child: Builder(
        builder: (context) {
          final controller = SintRoot.of(context);
          return MaterialApp.router(
            routerConfig: routerConfig,
            routerDelegate: routerConfig == null
                ? controller.config.routerDelegate
                : null,
            routeInformationParser: routerConfig == null
                ? controller.config.routeInformationParser
                : null,
            backButtonDispatcher: routerConfig == null
                ? backButtonDispatcher
                : null,
            routeInformationProvider: routerConfig == null
                ? routeInformationProvider
                : null,
            key: controller.config.unikey,
            builder: (context, child) => Directionality(
              textDirection:
                  textDirection ??
                  (rtlLanguages.contains(Sint.locale?.languageCode)
                      ? TextDirection.rtl
                      : TextDirection.ltr),
              child: builder == null
                  ? (child ?? const Material())
                  : builder!(context, child ?? const Material()),
            ),
            title: title,
            onGenerateTitle: onGenerateTitle,
            color: color,
            theme: controller.config.theme ?? ThemeData.fallback(),
            darkTheme:
                controller.config.darkTheme ??
                controller.config.theme ??
                ThemeData.fallback(),
            highContrastTheme: highContrastTheme,
            highContrastDarkTheme: highContrastDarkTheme,
            themeMode: controller.config.themeMode,
            locale: Sint.locale ?? locale,
            scaffoldMessengerKey: controller.config.scaffoldMessengerKey,
            localizationsDelegates: localizationsDelegates,
            localeListResolutionCallback: localeListResolutionCallback,
            localeResolutionCallback: localeResolutionCallback,
            supportedLocales: supportedLocales,
            debugShowMaterialGrid: debugShowMaterialGrid,
            showPerformanceOverlay: showPerformanceOverlay,
            checkerboardRasterCacheImages: checkerboardRasterCacheImages,
            checkerboardOffscreenLayers: checkerboardOffscreenLayers,
            showSemanticsDebugger: showSemanticsDebugger,
            debugShowCheckedModeBanner: debugShowCheckedModeBanner,
            shortcuts: shortcuts,
            actions: actions,
            // On web, enable drag scrolling + mouse wheel for all pointer types.
            // Flutter web defaults to mouse-only scrolling which feels broken
            // when users expect touch-like drag behavior in embedded webviews.
            scrollBehavior:
                scrollBehavior ??
                (kIsWeb
                    ? const MaterialScrollBehavior().copyWith(
                        scrollbars: true,
                        dragDevices: {
                          ui.PointerDeviceKind.touch,
                          ui.PointerDeviceKind.mouse,
                          ui.PointerDeviceKind.trackpad,
                        },
                      )
                    : null),
          );
        },
      ),
    );
  }
}
