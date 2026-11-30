import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sint/core/sint_core.dart';
import 'package:sint/injection/sint_injection.dart';
import 'package:sint/navigation/src/domain/models/routing.dart';
import 'package:sint/translation/sint_translation.dart';
import 'package:sint/navigation/src/router/sint_page.dart';
import 'package:sint/navigation/src/domain/enums/transition.dart';
import 'package:sint/navigation/src/domain/interfaces/custom_transition.dart';
import 'package:sint/navigation/src/domain/interfaces/sint_middleware.dart';
import 'package:sint/navigation/src/ui/sint_root.dart';
import 'package:sint/navigation/src/domain/models/config_data.dart';

/// A SINT application using Cupertino widgets bundled with the Flutter SDK.
///
/// **Migration notice — SDK Cupertino integration.**
/// This API remains supported. Its theme uses `package:flutter/cupertino.dart`;
/// its Material configuration uses `package:flutter/material.dart`. Standalone
/// `cupertino_ui` and `material_ui` types cannot replace these parameter types.
///
/// For standalone `cupertino_ui` and `material_ui` packages (Flutter 3.47+),
/// use `SintApp`. See the [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
class SintCupertinoApp extends StatelessWidget {
  final GlobalKey<NavigatorState>? navigatorKey;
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
  final ThemeData? highContrastTheme;
  final ThemeData? highContrastDarkTheme;
  final Map<Type, Action<Intent>>? actions;
  final Function(Routing?)? routingCallback;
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
  final CupertinoThemeData? theme;
  final bool useInheritedMediaQuery;
  final List<Bind> binds;
  final ScrollBehavior? scrollBehavior;

  /// Creates an app using SDK Cupertino types.
  ///
  /// **Migration notice:** this integration remains supported; see
  /// [SintCupertinoApp] for the planned deprecation and migration guide.
  const SintCupertinoApp({
    super.key,
    this.theme,
    this.navigatorKey,
    this.home,
    Map<String, Widget Function(BuildContext)> this.routes =
        const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    List<NavigatorObserver> this.navigatorObservers =
        const <NavigatorObserver>[],
    this.builder,
    this.translationsKeys,
    this.translations,
    this.textDirection,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.customTransition,
    this.onInit,
    this.onDispose,
    this.locale,
    this.binds = const [],
    this.scrollBehavior,
    this.fallbackLocale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.checkerboardRasterCacheImages = false,
    this.checkerboardOffscreenLayers = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.smartManagement = SmartManagement.full,
    this.initialBinding,
    this.useInheritedMediaQuery = false,
    this.unknownRoute,
    this.routingCallback,
    this.defaultTransition,
    this.onReady,
    this.sintPages,
    this.globalMiddlewares = const [],
    this.opaqueRoute,
    this.enableLog = kDebugMode,
    this.logWriterCallback,
    this.popGesture,
    this.limitedSwipe,
    this.transitionDuration,
    this.defaultGlobalState,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.actions,
  }) : routeInformationProvider = null,
       backButtonDispatcher = null,
       routeInformationParser = null,
       routerDelegate = null,
       routerConfig = null;

  /// Creates a router app using SDK Cupertino types.
  ///
  /// **Migration notice:** this integration remains supported; see
  /// [SintCupertinoApp] for the planned deprecation and migration guide.
  const SintCupertinoApp.router({
    super.key,
    this.theme,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.routerConfig,
    this.backButtonDispatcher,
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.useInheritedMediaQuery = false,
    this.color,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.showPerformanceOverlay = false,
    this.checkerboardRasterCacheImages = false,
    this.checkerboardOffscreenLayers = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.binds = const [],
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
    this.transitionDuration,
    this.defaultGlobalState,
    this.sintPages,
    this.globalMiddlewares = const [],
    this.navigatorObservers,
    this.unknownRoute,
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
        scaffoldMessengerKey: null,
        smartManagement: smartManagement,
        initialBinding: initialBinding,
        transitionDuration: transitionDuration,
        translations: translations,
        translationsKeys: translationsKeys,
        unknownRoute: unknownRoute,
        defaultPopGesture: popGesture,
        defaultLimitedSwipe: limitedSwipe ?? true,
        defaultOpaqueRoute: opaqueRoute ?? true,
      ),
      child: Builder(
        builder: (context) {
          final controller = SintRoot.of(context);
          return CupertinoApp.router(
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
            theme: theme,
            locale: Sint.locale ?? locale,
            localizationsDelegates: localizationsDelegates,
            localeListResolutionCallback: localeListResolutionCallback,
            localeResolutionCallback: localeResolutionCallback,
            supportedLocales: supportedLocales,
            showPerformanceOverlay: showPerformanceOverlay,
            checkerboardRasterCacheImages: checkerboardRasterCacheImages,
            checkerboardOffscreenLayers: checkerboardOffscreenLayers,
            showSemanticsDebugger: showSemanticsDebugger,
            debugShowCheckedModeBanner: debugShowCheckedModeBanner,
            shortcuts: shortcuts,
            actions: actions,
            scrollBehavior:
                scrollBehavior ??
                (kIsWeb
                    ? const CupertinoScrollBehavior().copyWith(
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
