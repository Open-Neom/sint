import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:sint/core/sint_core.dart';
import 'package:sint/injection/sint_injection.dart';
import 'package:sint/navigation/src/domain/interfaces/sint_middleware.dart';
import 'package:sint/navigation/src/router/page_settings.dart';
import 'package:sint/navigation/src/router/middleware_runner.dart';
import 'package:sint/navigation/src/router/route_parser.dart';
import 'package:sint/navigation/src/router/url_strategy/url_strategy.dart';
import 'package:sint/navigation/src/domain/extensions/navigation_extensions.dart';
import 'package:sint/navigation/src/domain/extensions/first_where_extension.dart';
import 'package:sint/navigation/src/router/route_decoder.dart';
import 'package:sint/navigation/src/router/sint_page.dart';
import 'package:sint/navigation/src/domain/enums/pop_mode.dart';
import 'package:sint/navigation/src/domain/enums/transition.dart';
import 'package:sint/navigation/src/domain/enums/prevent_duplicate_handling_mode.dart';
import 'package:sint/navigation/src/router/sint_navigator.dart';
import 'package:sint/navigation/src/domain/mixins/sint_navigation_mixin.dart';

class SintDelegate extends RouterDelegate<RouteDecoder>
    with
        ChangeNotifier,
        SintNavigationMixin,
        PopNavigatorRouterDelegateMixin<RouteDecoder> {
  factory SintDelegate.createDelegate({
    SintPage<dynamic>? notFoundRoute,
    List<SintPage> pages = const [],
    List<SintMiddleware> globalMiddlewares = const [],
    List<NavigatorObserver>? navigatorObservers,
    TransitionDelegate<dynamic>? transitionDelegate,
    PopMode backButtonPopMode = PopMode.history,
    PreventDuplicateHandlingMode preventDuplicateHandlingMode =
        PreventDuplicateHandlingMode.reorderRoutes,
    GlobalKey<NavigatorState>? navigatorKey,
    String? initialRoute,
  }) {
    return SintDelegate(
      notFoundRoute: notFoundRoute,
      globalMiddlewares: globalMiddlewares,
      navigatorObservers: navigatorObservers,
      transitionDelegate: transitionDelegate,
      backButtonPopMode: backButtonPopMode,
      preventDuplicateHandlingMode: preventDuplicateHandlingMode,
      pages: pages,
      navigatorKey: navigatorKey,
      initialRoute: initialRoute,
    );
  }

  final List<RouteDecoder> _activePages = <RouteDecoder>[];
  final List<SintMiddleware> globalMiddlewares;
  late final _routeObserver = _SintStackObserver(this);
  final PopMode backButtonPopMode;
  final PreventDuplicateHandlingMode preventDuplicateHandlingMode;

  final SintPage notFoundRoute;

  /// The initial route of the app, used as fallback when Sint.back() has
  /// no route to pop (e.g. after Sint.offNamed replaced the whole stack).
  final String initialRoute;

  final List<NavigatorObserver>? navigatorObservers;
  final TransitionDelegate<dynamic>? transitionDelegate;

  final Iterable<SintPage> Function(RouteDecoder currentNavStack)?
  pickPagesForRootNavigator;

  List<RouteDecoder> get activePages => _activePages;

  final _routeTree = RouteParser(routes: []);
  int? _hotReloadRevisionSlot;

  List<SintPage> get registeredRoutes => _routeTree.routes;

  /// Notifies the router delegate that active locale/theme metadata changed
  /// without forcing a debug tree reassemble (`performReassemble`).
  void notifyLocaleChanged() {
    notifyListeners();
  }

  /// Fast `O(1)` check for whether a literal `'/'` route is registered.
  bool get hasRegisteredRootRoute => _routeTree.matchRoute('/').route != null;

  void addPages(List<SintPage> getPages) {
    _routeTree.addRoutes(getPages);
  }

  void clearRouteTree() {
    _routeTree.routes.clear();
  }

  /// Refreshes registered routes after a Dart VM Hot Reload and rebinds
  /// pushed active pages so deferred library closures stay synchronized.
  void refreshRoutes(List<SintPage> pages) {
    clearRouteTree();
    addPages(pages);
    addPage(notFoundRoute);

    final rev = (_hotReloadRevisionSlot ?? 0) + 1;
    _hotReloadRevisionSlot = rev;
    var updatedActive = false;
    for (var i = 0; i < _activePages.length; i++) {
      final entry = _activePages[i];
      final existingRoute = entry.route;
      final settings = entry.pageSettings;
      if (existingRoute == null || settings == null) continue;
      final matched = _routeTree.matchRoute(
        settings.uri.toString(),
        arguments: settings,
      );
      final freshTemplate = matched.route;
      if (freshTemplate != null) {
        entry.route = freshTemplate.copyWith(
          key: i == 0
              ? existingRoute.key
              : ValueKey('${existingRoute.name}#hr$rev'),
          name: existingRoute.name,
          completer: existingRoute.completer,
          arguments: existingRoute.arguments,
          parameters: existingRoute.parameters,
          transitionDuration: i == 0 ? null : Duration.zero,
        );
        updatedActive = true;
      }
    }
    if (updatedActive) {
      notifyListeners();
    }
  }

  void addPage(SintPage getPage) {
    _routeTree.addRoute(getPage);
  }

  void removePage(SintPage getPage) {
    _routeTree.removeRoute(getPage);
  }

  RouteDecoder matchRoute(String name, {PageSettings? arguments}) {
    return _routeTree.matchRoute(name, arguments: arguments);
  }

  @override
  GlobalKey<NavigatorState> navigatorKey;

  final String? restorationScopeId;

  SintDelegate({
    SintPage? notFoundRoute,
    this.globalMiddlewares = const [],
    this.navigatorObservers,
    this.transitionDelegate,
    this.backButtonPopMode = PopMode.history,
    this.preventDuplicateHandlingMode =
        PreventDuplicateHandlingMode.reorderRoutes,
    this.pickPagesForRootNavigator,
    this.restorationScopeId,
    bool showHashOnUrl = false,
    GlobalKey<NavigatorState>? navigatorKey,
    String? initialRoute,
    required List<SintPage> pages,
  }) : navigatorKey = navigatorKey ?? GlobalKey<NavigatorState>(),
       initialRoute =
           initialRoute ?? (pages.isNotEmpty ? pages.first.name : '/'),
       notFoundRoute = notFoundRoute ??= SintPage(
         name: '/404',
         page: () => const ColoredBox(
           color: Color(0xFFFFFFFF),
           child: Center(child: Text('Route not found')),
         ),
       ) {
    if (!showHashOnUrl && kIsWeb && !SintUrlStrategy.isSet) {
      try {
        setUrlStrategy();
        SintUrlStrategy.markConfigured();
      } catch (_) {
        // URL strategy already set or engine already initialized — safe to ignore.
      }
    }
    addPages(pages);
    addPage(notFoundRoute);
    Sint.log('SintDelegate is created !');
  }

  /// Clears cached observer/route state without disposing ChangeNotifier
  /// listeners while descendant widgets are still unmounting.
  void clearActiveState() {
    _routeObserver.clear();
    _activePages.clear();
    _routeTree.routes.clear();
  }

  @override
  void dispose() {
    _routeObserver.clear();
    super.dispose();
  }

  Future<RouteDecoder?> runMiddleware(RouteDecoder config) {
    return _runMiddleware(config, 0);
  }

  Future<RouteDecoder?> _runMiddleware(RouteDecoder config, int depth) async {
    // Redirect-cycle guard (1.5.0): chained redirects beyond this depth
    // indicate a middleware loop — fail loudly instead of overflowing
    // the stack.
    if (depth > 5) {
      throw StateError(
        'Redirect loop detected: "${config.pageSettings?.name}" '
        'exceeded the maximum middleware redirect depth (5). '
        'Check your middlewares for cyclic redirects.',
      );
    }
    // Both middleware pipelines honor `priority` with a stable sort (1.5.0),
    // merging app-level globalMiddlewares with route-local middlewares without
    // cloning SintPage entries at startup (2.1.0).
    final routeMiddlewares = config.currentTreeBranch.isNotEmpty
        ? config.currentTreeBranch.last.middlewares
        : const <SintMiddleware>[];
    final combined = MiddlewareRunner.combine(
      globalMiddlewares,
      routeMiddlewares,
    );
    if (combined.isEmpty) {
      return config;
    }
    final middlewares = MiddlewareRunner.sortByPriority(combined);
    var iterator = config;
    for (final item in middlewares) {
      var redirectRes = await item.redirectDelegate(iterator);

      if (redirectRes == null) {
        config.route?.completer?.complete();
        return null;
      }
      if (config != redirectRes) {
        config.route?.completer?.complete();
        Sint.log('Redirect to ${redirectRes.pageSettings?.name}');
      }

      iterator = redirectRes;
      // Stop the iteration over the middleware if we changed page
      // and that redirectRes is not the same as the current config.
      if (config != redirectRes) {
        break;
      }
    }
    // If the target is not the same as the source, we need
    // to run the middlewares for the new route.
    if (iterator != config) {
      if (iterator.route == null) {
        final targetUrl = iterator.pageSettings?.name ?? notFoundRoute.name;
        final ps = iterator.pageSettings ?? _buildPageSettings(targetUrl);
        final fallback = RouteDecoder([
          notFoundRoute.copyWith(
            name: targetUrl,
            key: ValueKey(targetUrl),
            completer: _activePages.isEmpty ? null : Completer(),
            arguments: ps,
            parameters: ps.params,
          ),
        ], ps);
        return await _runMiddleware(fallback, depth + 1);
      }
      return await _runMiddleware(iterator, depth + 1);
    }
    return iterator;
  }

  Future<void> _unsafeHistoryAdd(RouteDecoder config) async {
    final res = await runMiddleware(config);
    if (res == null) return;
    _activePages.add(res);
  }

  Future<T?> _unsafeHistoryRemoveAt<T>(int index, T result) async {
    if (index == _activePages.length - 1 && _activePages.length > 1) {
      //removing WILL update the current route
      final toCheck = _activePages[_activePages.length - 2];
      final resMiddleware = await runMiddleware(toCheck);
      if (resMiddleware == null) return null;
      _activePages[_activePages.length - 2] = resMiddleware;
    }

    final completer = _activePages.removeAt(index).route?.completer;
    if (completer?.isCompleted == false) completer!.complete(result);

    return completer?.future as T?;
  }

  T arguments<T>() {
    return currentConfiguration?.pageSettings?.arguments as T;
  }

  Map<String, String> get parameters {
    return currentConfiguration?.pageSettings?.params ?? {};
  }

  /// Path (segment) parameters of the current route only (1.5.0).
  Map<String, String> get pathParams {
    return currentConfiguration?.pageSettings?.pathParams ?? {};
  }

  /// Query parameters of the current route only (1.5.0).
  Map<String, String> get queryParams {
    return currentConfiguration?.pageSettings?.query ?? {};
  }

  PageSettings? get pageSettings {
    return currentConfiguration?.pageSettings;
  }

  /// Primary route path parameter value (first path param).
  /// For route '/book/:bookId' navigated as '/book/abc123', returns 'abc123'.
  /// Returns null if no path parameter exists.
  /// Inspired by Spring Boot's @PathVariable annotation.
  String? get routeParam {
    final ps = currentConfiguration?.pageSettings;
    if (ps == null || ps.pathParams.isEmpty) return null;
    return ps.pathParams.values.first;
  }

  /// Named path parameter (like Spring Boot @PathVariable("bookId")).
  String? pathParam(String name) {
    return currentConfiguration?.pageSettings?.pathParams[name];
  }

  /// Query parameter only (like Spring Boot @RequestParam).
  String? queryParam(String name) {
    return currentConfiguration?.pageSettings?.query[name];
  }

  /// Query parameter with default (like @RequestParam(defaultValue = "10")).
  String queryParamOrDefault(String name, String defaultValue) {
    return currentConfiguration?.pageSettings?.query[name] ?? defaultValue;
  }

  Future<void> _pushHistory(RouteDecoder config) async {
    if (config.route!.preventDuplicates) {
      final originalEntryIndex = _activePages.indexWhere(
        (element) => element.pageSettings?.name == config.pageSettings?.name,
      );
      if (originalEntryIndex >= 0) {
        switch (preventDuplicateHandlingMode) {
          case PreventDuplicateHandlingMode.popUntilOriginalRoute:
            popModeUntil(config.pageSettings!.name, popMode: PopMode.page);
            break;
          case PreventDuplicateHandlingMode.reorderRoutes:
            await _unsafeHistoryRemoveAt(originalEntryIndex, null);
            await _unsafeHistoryAdd(config);
            break;
          case PreventDuplicateHandlingMode.doNothing:
          default:
            break;
        }
        return;
      }
    }
    await _unsafeHistoryAdd(config);
  }

  Future<T?> _popHistory<T>(T result) async {
    if (!_canPopHistory()) return null;
    return await _doPopHistory(result);
  }

  Future<T?> _doPopHistory<T>(T result) async {
    return _unsafeHistoryRemoveAt<T>(_activePages.length - 1, result);
  }

  Future<T?> _popPage<T>(T result) async {
    if (!_canPopPage()) return null;
    return await _doPopPage(result);
  }

  // returns the popped page
  Future<T?> _doPopPage<T>(T result) async {
    final currentBranch = currentConfiguration?.currentTreeBranch;
    if (currentBranch != null && currentBranch.length > 1) {
      //remove last part only
      final remaining = currentBranch.take(currentBranch.length - 1);
      final prevHistoryEntry = _activePages.length > 1
          ? _activePages[_activePages.length - 2]
          : null;

      //check if current route is the same as the previous route
      if (prevHistoryEntry != null) {
        //if so, pop the entire _activePages entry
        final newLocation = remaining.last.name;
        final prevLocation = prevHistoryEntry.pageSettings?.name;
        if (newLocation == prevLocation) {
          //pop the entire _activePages entry
          return await _popHistory(result);
        }
      }

      //create a new route with the remaining tree branch
      final res = await _popHistory<T>(result);
      await _pushHistory(RouteDecoder(remaining.toList(), null));
      return res;
    } else {
      //remove entire entry
      return await _popHistory(result);
    }
  }

  Future<T?> _pop<T>(PopMode mode, T result) async {
    switch (mode) {
      case PopMode.history:
        return await _popHistory<T>(result);
      case PopMode.page:
        return await _popPage<T>(result);
    }
  }

  Future<T?> popHistory<T>(T result) async {
    return await _popHistory<T>(result);
  }

  bool _canPopHistory() {
    return _activePages.length > 1;
  }

  Future<bool> canPopHistory() {
    return SynchronousFuture(_canPopHistory());
  }

  bool _canPopPage() {
    final currentTreeBranch = currentConfiguration?.currentTreeBranch;
    if (currentTreeBranch == null) return false;
    return currentTreeBranch.length > 1 ? true : _canPopHistory();
  }

  Future<bool> canPopPage() {
    return SynchronousFuture(_canPopPage());
  }

  bool _canPop(PopMode mode) {
    switch (mode) {
      case PopMode.history:
        return _canPopHistory();
      case PopMode.page:
        return _canPopPage();
    }
  }

  /// gets the visual pages from the current _activePages entry
  ///
  /// visual pages must have [SintPage.participatesInRootNavigator] set to true
  Iterable<SintPage> getVisualPages(RouteDecoder? currentHistory) {
    final res = currentHistory!.currentTreeBranch.where(
      (r) => r.participatesInRootNavigator != null,
    );
    if (res.isEmpty) {
      //default behavior, all router participate in root navigator
      return _activePages.map((e) => e.route!);
    } else {
      //user specified at least one participatesInRootNavigator
      return res.where(
        (element) => element.participatesInRootNavigator == true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = _currentVisualPages();
    if (pages.isEmpty) {
      return const SizedBox.shrink();
    }
    return SintNavigator(
      key: navigatorKey,
      onDidRemovePage: _onDidRemovePage,
      pages: pages,
      observers: [_routeObserver, ...?navigatorObservers],
      restorationScopeId: restorationScopeId,
      transitionDelegate:
          transitionDelegate ?? const DefaultTransitionDelegate<dynamic>(),
    );
  }

  List<SintPage> _currentVisualPages() {
    final currentHistory = currentConfiguration;
    return currentHistory == null
        ? <SintPage>[]
        : pickPagesForRootNavigator?.call(currentHistory).toList() ??
              getVisualPages(currentHistory).toList();
  }

  @override
  Future<void> goToUnknownPage([bool clearPages = false]) async {
    if (clearPages) _activePages.clear();

    final pageSettings = _buildPageSettings(notFoundRoute.name);
    final routeDecoder = _getRouteDecoder(pageSettings);

    _push(routeDecoder!);
  }

  @protected
  void _popWithResult<T>([T? result]) {
    final completer = _activePages.removeLast().route?.completer;
    if (completer?.isCompleted == false) completer!.complete(result);
  }

  @override
  Future<T?> toNamed<T>(
    String page, {
    dynamic arguments,
    dynamic id,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
  }) async {
    if ((pathParams != null && pathParams.isNotEmpty) ||
        (queryParams != null && queryParams.isNotEmpty)) {
      page = resolveRoutePath(
        page,
        pathParams: pathParams,
        queryParams: queryParams,
      );
    }
    final args = _buildPageSettings(page, arguments);
    final route = _getRouteDecoder<T>(args);
    if (route != null) {
      if (!preventDuplicates) {
        route.route = route.route?.copyWith(preventDuplicates: false);
      }
      return _push<T>(route);
    } else {
      // Programmatic navigation must preserve the rejected URL just like the
      // Router API path does in setNewRoutePath(). Slug/404 resolvers depend
      // on Sint.currentRoute to inspect what the caller actually requested.
      _pushNotFoundWithOriginalUrl(page);
    }
    return null;
  }

  @override
  Future<T?> to<T>(
    Widget Function() page, {
    bool? opaque,
    Transition? transition,
    Curve? curve,
    Duration? duration,
    String? id,
    String? routeName,
    bool fullscreenDialog = false,
    dynamic arguments,
    List<BindingsInterface> bindings = const [],
    bool preventDuplicates = true,
    bool? popGesture,
    bool? limitedSwipe,
    bool showCupertinoParallax = true,
    double Function(BuildContext context)? gestureWidth,
    bool rebuildStack = true,
    PreventDuplicateHandlingMode preventDuplicateHandlingMode =
        PreventDuplicateHandlingMode.reorderRoutes,
  }) async {
    routeName ??= _cleanRouteName("/${page.runtimeType}");

    final getPage = SintPage<T>(
      name: routeName,
      opaque: opaque ?? Sint.defaultOpaqueRoute,
      page: page,
      gestureWidth: gestureWidth,
      showCupertinoParallax: showCupertinoParallax,
      popGesture: popGesture ?? Sint.defaultPopGesture,
      limitedSwipe: limitedSwipe,
      transition: transition ?? Sint.defaultTransition,
      curve: curve ?? Sint.defaultTransitionCurve,
      fullscreenDialog: fullscreenDialog,
      bindings: bindings,
      transitionDuration: duration ?? Sint.defaultTransitionDuration,
      preventDuplicates: preventDuplicates,
      preventDuplicateHandlingMode: preventDuplicateHandlingMode,
    );

    _routeTree.addRoute(getPage);
    final args = _buildPageSettings(routeName, arguments);
    final route = _getRouteDecoder<T>(args);
    final result = await _push<T>(route!, rebuildStack: rebuildStack);
    _routeTree.removeRoute(getPage);
    return result;
  }

  @override
  Future<T?> off<T>(
    Widget Function() page, {
    bool? opaque,
    Transition? transition,
    Curve? curve,
    Duration? duration,
    String? id,
    String? routeName,
    bool fullscreenDialog = false,
    dynamic arguments,
    List<BindingsInterface> bindings = const [],
    bool preventDuplicates = true,
    bool? popGesture,
    bool? limitedSwipe,
    bool showCupertinoParallax = true,
    double Function(BuildContext context)? gestureWidth,
  }) async {
    routeName ??= _cleanRouteName("/${page.runtimeType}");
    final route = SintPage<T>(
      name: routeName,
      opaque: opaque ?? Sint.defaultOpaqueRoute,
      page: page,
      gestureWidth: gestureWidth,
      showCupertinoParallax: showCupertinoParallax,
      popGesture: popGesture ?? Sint.defaultPopGesture,
      limitedSwipe: limitedSwipe,
      transition: transition ?? Sint.defaultTransition,
      curve: curve ?? Sint.defaultTransitionCurve,
      fullscreenDialog: fullscreenDialog,
      bindings: bindings,
      transitionDuration: duration ?? Sint.defaultTransitionDuration,
    );

    final args = _buildPageSettings(routeName, arguments);
    return _replace(args, route);
  }

  @override
  Future<T?>? offAll<T>(
    Widget Function() page, {
    bool Function(SintPage route)? predicate,
    bool opaque = true,
    bool? popGesture,
    bool? limitedSwipe,
    String? id,
    String? routeName,
    dynamic arguments,
    List<BindingsInterface> bindings = const [],
    bool fullscreenDialog = false,
    Transition? transition,
    Curve? curve,
    Duration? duration,
    bool showCupertinoParallax = true,
    double Function(BuildContext context)? gestureWidth,
  }) async {
    routeName ??= _cleanRouteName("/${page.runtimeType}");
    final route = SintPage<T>(
      name: routeName,
      opaque: opaque,
      page: page,
      gestureWidth: gestureWidth,
      showCupertinoParallax: showCupertinoParallax,
      popGesture: popGesture ?? Sint.defaultPopGesture,
      limitedSwipe: limitedSwipe,
      transition: transition ?? Sint.defaultTransition,
      curve: curve ?? Sint.defaultTransitionCurve,
      fullscreenDialog: fullscreenDialog,
      bindings: bindings,
      transitionDuration: duration ?? Sint.defaultTransitionDuration,
    );

    final args = _buildPageSettings(routeName, arguments);
    _routeTree.addRoute(route);
    final decoder = _getRouteDecoder<T>(args);
    if (decoder == null) {
      _routeTree.removeRoute(route);
      return null;
    }
    final resolved = await runMiddleware(decoder);
    if (resolved == null) {
      _routeTree.removeRoute(route);
      return null;
    }

    final newPredicate = predicate ?? (route) => false;

    while (_activePages.length > 1 && !newPredicate(_activePages.last.route!)) {
      _popWithResult();
    }

    final index = _activePages.length > 1 ? _activePages.length - 1 : 0;
    if (_activePages.isEmpty) {
      _activePages.add(resolved);
    } else {
      _activePages[index] = resolved;
    }
    notifyListeners();
    final result = await resolved.route?.completer?.future as Future<T?>?;
    _routeTree.removeRoute(route);
    return result;
  }

  @override
  Future<T?>? offAllNamed<T>(
    String newRouteName, {
    dynamic arguments,
    String? id,
    Map<String, String>? parameters,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
  }) async {
    if ((pathParams != null && pathParams.isNotEmpty) ||
        (queryParams != null && queryParams.isNotEmpty)) {
      newRouteName = resolveRoutePath(
        newRouteName,
        pathParams: pathParams,
        queryParams: queryParams,
      );
    }
    final args = _buildPageSettings(newRouteName, arguments);
    final route = _getRouteDecoder<T>(args);
    if (route == null) return null;

    final resolved = await runMiddleware(route);
    if (resolved == null) return null;

    while (_activePages.length > 1) {
      _popWithResult();
    }

    final index = _activePages.length > 1 ? _activePages.length - 1 : 0;
    if (_activePages.isEmpty) {
      _activePages.add(resolved);
    } else {
      _activePages[index] = resolved;
    }
    notifyListeners();
    final result = await resolved.route?.completer?.future as Future<T?>?;
    return result;
  }

  @override
  Future<T?>? offNamedUntil<T>(
    String page, {
    bool Function(SintPage route)? predicate,
    dynamic arguments,
    String? id,
    Map<String, String>? parameters,
  }) async {
    final args = _buildPageSettings(page, arguments);
    final route = _getRouteDecoder<T>(args);
    if (route == null) return null;
    final resolved = await runMiddleware(route);
    if (resolved == null) return null;

    final newPredicate = predicate ?? (route) => false;

    while (_activePages.length > 1 && !newPredicate(_activePages.last.route!)) {
      _popWithResult();
    }

    return _push<T>(resolved, skipMiddleware: true);
  }

  @override
  Future<T?> offNamed<T>(
    String page, {
    dynamic arguments,
    String? id,
    Map<String, String>? parameters,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
  }) async {
    if ((pathParams != null && pathParams.isNotEmpty) ||
        (queryParams != null && queryParams.isNotEmpty)) {
      page = resolveRoutePath(
        page,
        pathParams: pathParams,
        queryParams: queryParams,
      );
    }
    final args = _buildPageSettings(page, arguments);
    final route = _getRouteDecoder<T>(args);
    if (route == null) return null;
    final resolved = await runMiddleware(route);
    if (resolved == null) return null;
    if (_activePages.isNotEmpty) {
      _popWithResult();
    }
    return _push<T>(resolved, skipMiddleware: true);
  }

  @override
  Future<T?> toNamedAndOffUntil<T>(
    String page,
    bool Function(SintPage) predicate, [
    Object? data,
  ]) async {
    final arguments = _buildPageSettings(page, data);

    final route = _getRouteDecoder<T>(arguments);

    if (route == null) return null;
    final resolved = await runMiddleware(route);
    if (resolved == null) return null;

    while (_activePages.isNotEmpty && !predicate(_activePages.last.route!)) {
      _popWithResult();
    }

    return _push<T>(resolved, skipMiddleware: true);
  }

  @override
  Future<T?> offUntil<T>(
    Widget Function() page,
    bool Function(SintPage) predicate, [
    Object? arguments,
  ]) async {
    final routeName = _cleanRouteName("/${page.runtimeType}");
    final getPage = SintPage<T>(
      name: routeName,
      opaque: Sint.defaultOpaqueRoute,
      page: page,
      popGesture: Sint.defaultPopGesture,
      transition: Sint.defaultTransition,
      curve: Sint.defaultTransitionCurve,
      transitionDuration: Sint.defaultTransitionDuration,
    );
    _routeTree.addRoute(getPage);
    final args = _buildPageSettings(routeName, arguments);
    final route = _getRouteDecoder<T>(args);
    if (route == null) {
      _routeTree.removeRoute(getPage);
      return null;
    }
    final resolved = await runMiddleware(route);
    if (resolved == null) {
      _routeTree.removeRoute(getPage);
      return null;
    }

    while (_activePages.isNotEmpty && !predicate(_activePages.last.route!)) {
      _popWithResult();
    }

    final result = await _push<T>(resolved, skipMiddleware: true);
    _routeTree.removeRoute(getPage);
    return result;
  }

  @override
  void removeRoute<T>(String name) {
    _activePages.remove(RouteDecoder.fromRoute(name));
  }

  bool get canBack {
    return _activePages.length > 1;
  }

  void _checkIfCanBack() {
    assert(() {
      if (!canBack) {
        final last = _activePages.last;
        final name = last.route?.name;
        throw StateError('The page $name cannot be popped');
      }
      return true;
    }());
  }

  @override
  Future<R?> backAndtoNamed<T, R>(
    String page, {
    T? result,
    Object? arguments,
  }) async {
    final args = _buildPageSettings(page, arguments);
    final route = _getRouteDecoder<R>(args);
    if (route == null) return null;
    final resolved = await runMiddleware(route);
    if (resolved == null) return null;
    if (_activePages.isNotEmpty) {
      _popWithResult<T>(result);
    }
    return _push<R>(resolved, skipMiddleware: true);
  }

  /// Removes router according to [PopMode]
  /// until it reaches the specific [fullRoute],
  /// DOES NOT remove the [fullRoute]
  @override
  Future<void> popModeUntil(
    String fullRoute, {
    PopMode popMode = PopMode.history,
  }) async {
    // remove history or page entries until you meet route
    var iterator = currentConfiguration;
    while (_canPop(popMode) && iterator != null) {
      if (iterator.pageSettings?.name == fullRoute) {
        break;
      }
      await _pop(popMode, null);
      // replace iterator
      iterator = currentConfiguration;
    }
    notifyListeners();
  }

  @override
  void backUntil(bool Function(SintPage) predicate) {
    while (_activePages.length > 1 && !predicate(_activePages.last.route!)) {
      _popWithResult();
    }

    notifyListeners();
  }

  Future<T?> _replace<T>(PageSettings arguments, SintPage<T> page) async {
    final index = _activePages.length > 1 ? _activePages.length - 1 : 0;
    _routeTree.addRoute(page);

    final activePage = _getRouteDecoder<T>(arguments);
    if (activePage == null) {
      _routeTree.removeRoute(page);
      return null;
    }
    final resolved = await runMiddleware(activePage);
    if (resolved == null) {
      _routeTree.removeRoute(page);
      return null;
    }

    if (_activePages.isEmpty) {
      _activePages.add(resolved);
    } else {
      _activePages[index] = resolved;
    }

    notifyListeners();
    final result = await resolved.route?.completer?.future as Future<T?>?;
    _routeTree.removeRoute(page);

    return result;
  }

  /// Takes a route [name] String generated by [to], [off], [offAll]
  /// (and similar context navigation methods), cleans the extra chars and
  /// accommodates the format.
  /// TODO: check for a more "appealing" URL naming convention.
  /// `() => MyHomeScreenView` becomes `/my-home-screen-view`.
  String _cleanRouteName(String name) {
    name = name.replaceAll('() => ', '');

    /// uncomment for URL styling.
    if (!name.startsWith('/')) {
      name = '/$name';
    }
    return Uri.tryParse(name)?.toString() ?? name;
  }

  PageSettings _buildPageSettings(String page, [Object? data]) {
    var uri = Uri.parse(page);
    return PageSettings(uri, data);
  }

  @protected
  RouteDecoder? _getRouteDecoder<T>(PageSettings arguments) {
    var page = arguments.uri.toString();
    final parameters = arguments.params;
    if (parameters.isNotEmpty) {
      final uri = arguments.uri.replace(
        queryParameters: {...arguments.uri.queryParameters, ...parameters},
      );
      page = uri.toString();
    }

    final decoder = _routeTree.matchRoute(page, arguments: arguments);
    final route = decoder.route;
    if (route == null) return null;

    return _configureRouterDecoder<T>(decoder, arguments);
  }

  @protected
  RouteDecoder _configureRouterDecoder<T>(
    RouteDecoder decoder,
    PageSettings arguments,
  ) {
    final parameters = <String, String>{
      ...arguments.query,
      ...arguments.params,
      ...arguments.pathParams,
    };
    arguments.params
      ..clear()
      ..addAll(parameters);
    if (decoder.parameters.isEmpty && parameters.isNotEmpty) {
      decoder.parameters.addAll(parameters);
    }

    decoder.route = decoder.route?.copyWith(
      completer: _activePages.isEmpty ? null : Completer<T?>(),
      arguments: arguments,
      parameters: parameters,
      key: ValueKey(arguments.name),
    );

    return decoder;
  }

  Future<T?> _push<T>(
    RouteDecoder decoder, {
    bool rebuildStack = true,
    bool skipMiddleware = false,
  }) async {
    var res = skipMiddleware ? decoder : await runMiddleware(decoder);
    if (res == null) return null;

    final shouldPreventDuplicates = res.route?.preventDuplicates ?? true;
    final preventDuplicateHandlingMode =
        res.route?.preventDuplicateHandlingMode ??
        PreventDuplicateHandlingMode.reorderRoutes;

    final onStackPage = shouldPreventDuplicates
        ? _activePages.firstWhereOrNull(
            (element) => element.route?.key == res.route?.key,
          )
        : null;

    /// There are no duplicate router in the stack
    if (onStackPage == null) {
      if (!shouldPreventDuplicates &&
          _activePages.any((element) => element.route?.key == res.route?.key)) {
        res.route = res.route?.copyWith(key: UniqueKey());
      }
      _activePages.add(res);
    } else {
      /// There are duplicate router, reorder
      switch (preventDuplicateHandlingMode) {
        case PreventDuplicateHandlingMode.doNothing:
          break;
        case PreventDuplicateHandlingMode.reorderRoutes:
          _activePages.remove(onStackPage);
          _activePages.add(res);
          break;
        case PreventDuplicateHandlingMode.popUntilOriginalRoute:
          while (_activePages.last != onStackPage) {
            _popWithResult();
          }
          break;
        case PreventDuplicateHandlingMode.recreate:
          _activePages.remove(onStackPage);
          _activePages.add(res);
      }
    }
    if (rebuildStack) {
      notifyListeners();
    }

    return (res.route?.completer ?? decoder.route?.completer)?.future
        as Future<T?>?;
  }

  @override
  Future<void> setNewRoutePath(RouteDecoder configuration) async {
    final page = configuration.route;
    if (page == null) {
      // Route not found — push the notFoundRoute but preserve the
      // original requested URL so the browser URL bar keeps the vanity
      // slug (e.g. /serzenmontoya) and Sint.currentRoute returns it.
      final requestedUrl =
          configuration.pageSettings?.name ?? notFoundRoute.name;
      _pushNotFoundWithOriginalUrl(requestedUrl);
      return;
    }

    // Browser back/forward sync (1.5.0): if the requested URL already
    // exists in the stack, pop the entries above it — completing their
    // completers through the normal pop path — instead of pushing a
    // duplicate that desyncs the browser history from the internal stack.
    final targetName = configuration.pageSettings?.name;
    if (targetName != null) {
      final existingIndex = _activePages.indexWhere(
        (element) => element.pageSettings?.name == targetName,
      );
      if (existingIndex >= 0) {
        if (existingIndex == _activePages.length - 1) {
          // Already at the requested route — nothing to do.
          return;
        }
        while (_activePages.length - 1 > existingIndex) {
          _popWithResult();
        }
        notifyListeners();
        return;
      }
    }

    _push(configuration);
  }

  /// Push the [notFoundRoute] page while keeping [requestedUrl] as the
  /// visible route name.  This allows SlugResolverPage to read the
  /// vanity slug via `Sint.currentRoute`.
  void _pushNotFoundWithOriginalUrl(String requestedUrl) {
    final pageSettings = _buildPageSettings(requestedUrl);
    final decoder = RouteDecoder([
      notFoundRoute.copyWith(
        name: requestedUrl,
        key: ValueKey(requestedUrl),
        completer: _activePages.isEmpty ? null : Completer(),
        arguments: pageSettings,
        parameters: pageSettings.params,
      ),
    ], pageSettings);
    _push(decoder);
  }

  @override
  RouteDecoder? get currentConfiguration {
    if (_activePages.isEmpty) return null;
    final route = _activePages.last;
    return route;
  }

  Future<bool> handlePopupRoutes({Object? result}) async {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return false;
    Route? currentRoute;
    navigator.popUntil((route) {
      currentRoute = route;
      return true;
    });
    if (currentRoute is PopupRoute) {
      return await navigator.maybePop(result);
    }
    return false;
  }

  @override
  Future<bool> popRoute({Object? result, PopMode? popMode}) async {
    //Returning false will cause the entire app to be popped.
    final wasPopup = await handlePopupRoutes(result: result);
    if (wasPopup) return true;

    final navigator = navigatorKey.currentState;
    final current = _routeObserver.topRoute;
    if (navigator == null || current == null) return false;

    // Flutter routes pushed above a SINT page must be handled first. Let
    // maybePop deliver PopScope callbacks. A first visual SINT page may still
    // have logical history when the root navigator's pages are filtered.
    if (current.popDisposition == RoutePopDisposition.doNotPop ||
        current.settings is! Page) {
      return navigator.maybePop(result);
    }

    if (_canPop(popMode ?? backButtonPopMode)) {
      await _pop(popMode ?? backButtonPopMode, result);
      notifyListeners();
      return true;
    }

    return super.popRoute();
  }

  @override
  void back<T>([T? result]) {
    _checkIfCanBack();
    _popWithResult<T>(result);
    notifyListeners();
  }

  void _onDidRemovePage(Page<Object?> page) {
    _removePageFromHistory(page, _routeObserver.routeFor(page));
  }

  void _onRouteRemoved(Route<dynamic> route) {
    final settings = route.settings;
    if (settings is Page<Object?>) {
      _removePageFromHistory(settings, route);
    }
  }

  void _removePageFromHistory(Page<Object?> page, Route<dynamic>? route) {
    final index = _activePages.indexWhere(
      (entry) => _samePage(entry.route, page),
    );
    // Preserve the root. Declarative back already removed its history entry,
    // so Navigator's later removal callbacks must be idempotent.
    if (index <= 0) return;
    // Filtering a page out of the root navigator is not a logical pop. Such a
    // page remains in history and must be available when navigating back.
    if (!_currentVisualPages().any((candidate) => _samePage(candidate, page))) {
      return;
    }
    final removed = _activePages.removeAt(index);
    final completer = removed.route?.completer;
    if (completer != null && !completer.isCompleted) {
      if (route == null) {
        completer.complete();
      } else {
        unawaited(
          route.popped.then((value) {
            if (!completer.isCompleted) completer.complete(value);
          }),
        );
      }
    }
    notifyListeners();
  }

  bool _samePage(SintPage? candidate, Page<Object?> page) {
    if (identical(candidate, page)) return true;
    // Copies retain their key and result completer. Do not remove a newer
    // replacement that happens to use the same key as the departing page.
    return candidate != null &&
        candidate.key == page.key &&
        page is SintPage &&
        identical(candidate.completer, page.completer);
  }
}

/// Tracks imperative routes as well as pages. Some Flutter versions do not
/// report every removeRoute/pushAndRemoveUntil removal via onDidRemovePage.
class _SintStackObserver extends NavigatorObserver {
  _SintStackObserver(this.owner);

  final SintDelegate owner;
  final _routes = <Route<dynamic>>{};
  Route<dynamic>? topRoute;

  void clear() {
    _routes.clear();
    topRoute = null;
  }

  Route<dynamic>? routeFor(Page<Object?> page) {
    for (final route in _routes) {
      if (identical(route.settings, page)) return route;
    }
    return null;
  }

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    this.topRoute = topRoute;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    owner._onRouteRemoved(route);
    _routes.remove(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    owner._onRouteRemoved(route);
    _routes.remove(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) {
      owner._onRouteRemoved(oldRoute);
      _routes.remove(oldRoute);
    }
    if (newRoute != null) _routes.add(newRoute);
  }
}
