import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:sint/core/sint_core.dart';
import 'package:sint/injection/sint_injection.dart';
import 'package:sint/translation/sint_translation.dart';
import 'package:sint/navigation/src/router/sint_delegate.dart';
import 'package:sint/navigation/src/ui/sint_root.dart';
import 'package:sint/navigation/src/domain/models/routing.dart';
import 'package:sint/navigation/src/ui/snackbar/snackbar_controller.dart';
import 'package:sint/navigation/src/router/sint_test_mode.dart';
import 'package:sint/navigation/src/domain/enums/transition.dart';
import 'package:sint/navigation/src/domain/enums/prevent_duplicate_handling_mode.dart';
import 'package:sint/navigation/src/domain/models/config_data.dart';
import 'package:sint/navigation/src/router/sint_page.dart';
import 'package:sint/navigation/src/router/page_settings.dart';

/// It replaces the Flutter Navigator, but needs no context.
/// You can to use navigator.push(YourRoute()) rather
/// Navigator.push(context, YourRoute());
NavigatorState? get navigator => NavigationExtension(Sint).resolveNavigator();

NavigatorState? _findMountedNavigator({bool rootNavigator = false}) {
  Element? root;
  try {
    var initialized = true;
    assert(() {
      if (BindingBase.debugBindingType() == null) {
        initialized = false;
      }
      return true;
    }());
    if (!initialized) return null;
    root = WidgetsBinding.instance.rootElement;
  } on Object {
    return null;
  }
  if (root == null) return null;
  NavigatorState? match;
  void visit(Element element) {
    if (match != null && rootNavigator) return;
    if (element is StatefulElement && element.state is NavigatorState) {
      final state = element.state as NavigatorState;
      if (state.mounted) {
        match = state;
        if (rootNavigator) return;
      }
    }
    element.visitChildren(visit);
  }

  visit(root);
  return match;
}

extension NavigationExtension on SintInterface {
  /// Resolves the active [NavigatorState] from SINT (`SintMaterialApp`) in
  /// `O(1)`, or falls back to a mounted host [NavigatorState] when widgets run
  /// inside a standalone `MaterialApp` / `CupertinoApp` (e.g. widget tests).
  NavigatorState? resolveNavigator({String? id, bool rootNavigator = false}) {
    if (SintRoot.treeInitialized) {
      final direct = searchDelegate(id).navigatorKey.currentState;
      if (direct != null) return direct;
    }
    return _findMountedNavigator(rootNavigator: rootNavigator);
  }

  bool _hasMountedSintNavigator([String? id]) =>
      SintRoot.treeInitialized &&
      searchDelegate(id).navigatorKey.currentState != null;

  bool _useFallbackNavigator([String? id]) =>
      !_hasMountedSintNavigator(id) &&
      !SintTestMode.active &&
      _findMountedNavigator() != null;

  /// **Navigation.push()** shortcut.<br><br>
  ///
  /// Pushes a new `page` to the stack
  ///
  /// It has the advantage of not needing context,
  /// so you can call from your business logic
  ///
  /// You can set a custom [transition], and a transition [duration].
  ///
  /// You can send any type of value to the other route in the [arguments].
  ///
  /// Just like native routing in Flutter, you can push a route
  /// as a [fullscreenDialog],
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// If you want the same behavior of ios that pops a route when the user drag,
  /// you can set [popGesture] to true
  ///
  /// If you're using the [BindingsInterface] api, you must define it here
  ///
  /// By default, SINT will prevent you from push a route that you already in,
  /// if you want to push anyway, set [preventDuplicates] to false
  Future<T?>? to<T extends Object?>(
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
  }) {
    if (_useFallbackNavigator(id)) {
      final nav = _findMountedNavigator()!;
      return nav.push<T>(
        MaterialPageRoute<T>(
          builder: (_) => page(),
          settings: RouteSettings(name: routeName, arguments: arguments),
          fullscreenDialog: fullscreenDialog,
        ),
      );
    }
    return searchDelegate(id).to(
      page,
      opaque: opaque,
      transition: transition,
      curve: curve,
      duration: duration,
      id: id,
      routeName: routeName,
      fullscreenDialog: fullscreenDialog,
      arguments: arguments,
      bindings: bindings,
      preventDuplicates: preventDuplicates,
      popGesture: popGesture,
      limitedSwipe: limitedSwipe,
      showCupertinoParallax: showCupertinoParallax,
      gestureWidth: gestureWidth,
      rebuildStack: rebuildStack,
      preventDuplicateHandlingMode: preventDuplicateHandlingMode,
    );
  }

  /// **Navigation.pushNamed()** shortcut.<br><br>
  ///
  /// Pushes a new named `page` to the stack.
  ///
  /// It has the advantage of not needing context, so you can call
  /// from your business logic.
  ///
  /// You can send any type of value to the other route in the [arguments].
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// By default, SINT will prevent you from push a route that you already in,
  /// if you want to push anyway, set [preventDuplicates] to false
  ///
  /// Note: Always put a slash on the route ('/page1'), to avoid unexpected errors
  Future<T?>? toNamed<T>(
    String page, {
    dynamic arguments,
    dynamic id,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
  }) {
    if (pathParams != null || queryParams != null || parameters != null) {
      // Route-template URL building (1.5.0): substitute `:param` segments
      // and append the query string with correct per-segment encoding.
      page = resolveRoutePath(
        page,
        pathParams: pathParams,
        queryParams: {...?parameters, ...?queryParams},
      );
    }

    if (_useFallbackNavigator(id is String ? id : null)) {
      return _findMountedNavigator()!.pushNamed<T>(page, arguments: arguments);
    }

    return searchDelegate(id).toNamed(
      page,
      arguments: arguments,
      id: id,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
    );
  }

  /// **Navigation.pushReplacementNamed()** shortcut.<br><br>
  ///
  /// Pop the current named `page` in the stack and push a new one in its place
  ///
  /// It has the advantage of not needing context, so you can call
  /// from your business logic.
  ///
  /// You can send any type of value to the other route in the [arguments].
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// Note: Always put a slash on the route ('/page1'), to avoid unexpected errors
  Future<T?>? offNamed<T>(
    String page, {
    dynamic arguments,
    String? id,
    Map<String, String>? parameters,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
  }) {
    if (pathParams != null || queryParams != null || parameters != null) {
      page = resolveRoutePath(
        page,
        pathParams: pathParams,
        queryParams: {...?parameters, ...?queryParams},
      );
    }
    if (_useFallbackNavigator(id)) {
      return _findMountedNavigator()!.pushReplacementNamed<T, Object?>(
        page,
        arguments: arguments,
      );
    }
    return searchDelegate(id)
        .offNamed(page, arguments: arguments, id: id, parameters: parameters);
  }

  /// **Navigation.popUntil()** shortcut.<br><br>
  ///
  /// Calls pop several times in the stack until [predicate] returns true
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// [predicate] can be used like this:
  /// `Sint.until((route) => Sint.currentRoute == '/home')`so when you get to home page,
  ///
  /// or also like this:
  /// `Sint.until((route) => !Sint.isDialogOpen())`, to make sure the
  /// dialog is closed
  void until(bool Function(SintPage<dynamic>) predicate, {String? id}) {
    if (_useFallbackNavigator(id)) {
      _findMountedNavigator()!.popUntil((route) {
        final name = route.settings.name ?? '';
        return predicate(
          SintPage(name: name, page: () => const SizedBox.shrink()),
        );
      });
      return;
    }
    return searchDelegate(id).backUntil(predicate);
  }

  /// **Navigation.pushNamedAndRemoveUntil()** shortcut.<br><br>
  ///
  /// Push the given named `page`, and then pop several pages in the stack
  /// until [predicate] returns true
  ///
  /// You can send any type of value to the other route in the [arguments].
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// [predicate] can be used like this:
  /// `Sint.offNamedUntil(page, ModalRoute.withName('/home'))`
  /// to pop router in stack until home,
  /// or like this:
  /// `Sint.offNamedUntil((route) => !Sint.isDialogOpen())`,
  /// to make sure the dialog is closed
  ///
  /// Note: Always put a slash on the route name ('/page1'), to avoid unexpected errors
  Future<T?>? offNamedUntil<T>(
    String page,
    bool Function(SintPage<dynamic>)? predicate, {
    String? id,
    dynamic arguments,
    Map<String, String>? parameters,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
  }) {
    if (pathParams != null || queryParams != null || parameters != null) {
      page = resolveRoutePath(
        page,
        pathParams: pathParams,
        queryParams: {...?parameters, ...?queryParams},
      );
    }

    return searchDelegate(id).offNamedUntil<T>(
      page,
      predicate: predicate,
      id: id,
      arguments: arguments,
      parameters: parameters,
    );
  }

  /// **Navigation.popAndPushNamed()** shortcut.<br><br>
  ///
  /// Pop the current named page and pushes a new `page` to the stack
  /// in its place
  ///
  /// You can send any type of value to the other route in the [arguments].
  /// It is very similar to `offNamed()` but use a different approach
  ///
  /// The `offNamed()` pop a page, and goes to the next. The
  /// `offAndToNamed()` goes to the next page, and removes the previous one.
  /// The route transition animation is different.
  Future<T?>? offAndToNamed<T>(
    String page, {
    dynamic arguments,
    String? id,
    dynamic result,
    Map<String, String>? parameters,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
  }) {
    if (pathParams != null || queryParams != null || parameters != null) {
      page = resolveRoutePath(
        page,
        pathParams: pathParams,
        queryParams: {...?parameters, ...?queryParams},
      );
    }
    if (_useFallbackNavigator(id)) {
      return _findMountedNavigator()!.popAndPushNamed<T, dynamic>(
        page,
        result: result,
        arguments: arguments,
      );
    }
    return searchDelegate(id)
        .backAndtoNamed(page, arguments: arguments, result: result);
  }

  /// **Navigation.removeRoute()** shortcut.<br><br>
  ///
  /// Remove a specific [name] route from the stack
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  void removeRoute(String name, {String? id}) {
    return searchDelegate(id).removeRoute(name);
  }

  /// **Navigation.pushNamedAndRemoveUntil()** shortcut.<br><br>
  ///
  /// Push a named `page` and pop several pages in the stack
  ///
  /// It has the advantage of not needing context, so you can
  /// call from your business logic.
  ///
  /// You can send any type of value to the other route in the [arguments].
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// Note: Always put a slash on the route ('/page1'), to avoid unexpected errors
  Future<T?>? offAllNamed<T>(
    String newRouteName, {
    dynamic arguments,
    String? id,
    Map<String, String>? parameters,
    Map<String, String>? pathParams,
    Map<String, String>? queryParams,
  }) {
    if (pathParams != null || queryParams != null || parameters != null) {
      newRouteName = resolveRoutePath(
        newRouteName,
        pathParams: pathParams,
        queryParams: {...?parameters, ...?queryParams},
      );
    }

    if (_useFallbackNavigator(id)) {
      return _findMountedNavigator()!.pushNamedAndRemoveUntil<T>(
        newRouteName,
        (_) => false,
        arguments: arguments,
      );
    }

    return searchDelegate(id).offAllNamed<T>(
      newRouteName,
      arguments: arguments,
      id: id,
      parameters: parameters,
    );
  }

  /// Returns true if a Snackbar, Dialog or BottomSheet is currently OPEN
  bool get isOverlaysOpen =>
      isSnackbarOpen || (isDialogOpen ?? false) || (isBottomSheetOpen ?? false);

  /// Returns true if there is no Snackbar, Dialog or BottomSheet open
  bool get isOverlaysClosed => !isOverlaysOpen;

  /// **Navigation.popUntil()** shortcut.<br><br>
  ///
  /// Pop the current page in the stack.
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// It has the advantage of not needing context, so you can call
  /// from your business logic.
  void back<T>({T? result, bool canPop = true, int times = 1, String? id}) {
    if (times < 1) {
      times = 1;
    }

    if (_useFallbackNavigator(id)) {
      final nav = _findMountedNavigator()!;
      if (times > 1) {
        var count = 0;
        nav.popUntil((_) => count++ == times);
      } else if (!canPop || nav.canPop()) {
        nav.pop<T>(result);
      }
      return;
    }

    if (times > 1) {
      var count = 0;
      return searchDelegate(id).backUntil((route) => count++ == times);
    } else {
      if (canPop) {
        if (searchDelegate(id).canBack == true) {
          return searchDelegate(id).back<T>(result);
        }
        final nav = searchDelegate(id).navigatorKey.currentState;
        if (nav != null && nav.canPop()) {
          return nav.pop<T>(result);
        }
        if (kIsWeb) {
          // Web without internal history: do nothing, browser handles it
          return;
        } else {
          // Mobile: no route to pop — navigate back to the initial route.
          searchDelegate(id).offNamed(searchDelegate(id).initialRoute);
        }
      } else {
        return searchDelegate(id).back<T>(result);
      }
    }
  }

  /// Pop the current page, snackbar, dialog or bottomsheet in the stack
  ///
  /// if your set [closeOverlays] to true, Sint.back() will close the
  /// currently open snackbar/dialog/bottomsheet AND the current page
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// It has the advantage of not needing context, so you can call
  /// from your business logic.
  void backLegacy<T>({
    T? result,
    bool closeOverlays = false,
    bool canPop = true,
    int times = 1,
    String? id,
  }) {
    if (closeOverlays) {
      closeAllOverlays();
    }

    if (times < 1) {
      times = 1;
    }

    if (times > 1) {
      var count = 0;
      return searchDelegate(id).navigatorKey.currentState?.popUntil((route) {
        return count++ == times;
      });
    } else {
      if (canPop) {
        if (searchDelegate(id).navigatorKey.currentState?.canPop() == true) {
          return searchDelegate(id).navigatorKey.currentState?.pop<T>(result);
        }
      } else {
        return searchDelegate(id).navigatorKey.currentState?.pop<T>(result);
      }
    }
  }

  void closeAllDialogsAndBottomSheets(String? id) {
    // Dialogs and bottomsheets may be interleaved on the navigator stack.
    while (((isDialogOpen ?? false) || (isBottomSheetOpen ?? false)) &&
        searchDelegate(id).navigatorKey.currentState?.canPop() == true) {
      closeOverlay(id: id);
    }
  }

  void closeAllDialogs({String? id}) {
    while ((isDialogOpen ?? false) &&
        searchDelegate(id).navigatorKey.currentState?.canPop() == true) {
      closeOverlay(id: id);
    }
  }

  /// Close the currently open dialog, returning a [result], if provided
  void closeDialog<T>({String? id, T? result}) {
    // Stop if there is no dialog open
    if (isDialogOpen == null || !isDialogOpen!) return;

    closeOverlay(id: id, result: result);
  }

  void closeBottomSheet<T>({String? id, T? result}) {
    // Stop if there is no bottomsheet open
    if (isBottomSheetOpen == null || !isBottomSheetOpen!) return;

    closeOverlay(id: id, result: result);
  }

  /// Close the current overlay returning the [result], if provided
  void closeOverlay<T>({String? id, T? result}) {
    final nav = resolveNavigator(id: id);
    if (nav != null && nav.canPop()) {
      nav.pop<T>(result);
    }
  }

  /// Pop the topmost overlay (dialog, bottomsheet, modal) without
  /// navigating back in the route stack.
  ///
  /// This is the safe alternative to [back] when you only want to
  /// dismiss a dialog or bottomsheet — [back] pops the route stack
  /// which can be too aggressive for modals.
  ///
  /// Usage: `Sint.pop()` or `Sint.pop(result)`
  void pop<T>([T? result, String? id]) {
    if (isDialogOpen ?? false) {
      closeDialog<T>(id: id, result: result);
    } else if (isBottomSheetOpen ?? false) {
      closeBottomSheet<T>(id: id, result: result);
    } else {
      // Fallback: pop via Navigator when possible (covers modals, popups, and
      // standalone MaterialApp widget tests without throwing on empty stack).
      final nav = resolveNavigator(id: id);
      if (nav != null && nav.canPop()) {
        nav.pop<T>(result);
      } else if (SintRoot.treeInitialized && searchDelegate(id).canBack) {
        searchDelegate(id).back<T>(result);
      }
    }
  }

  /// Safely attempts to pop the topmost overlay, imperative route, or SINT
  /// page, honoring [PopScope] dispositions and returning `false` when at the
  /// root route instead of throwing or leaving a blank screen.
  ///
  /// Replaces `Navigator.maybePop(context, result)` and
  /// `Navigator.of(context).maybePop(result)` without requiring [BuildContext].
  Future<bool> maybePop<T>([T? result, String? id]) async {
    if (_hasMountedSintNavigator(id)) {
      return searchDelegate(id).popRoute(result: result);
    }
    final nav = resolveNavigator(id: id);
    if (nav != null) {
      return nav.maybePop<T>(result);
    }
    if (SintRoot.treeInitialized && searchDelegate(id).canBack) {
      searchDelegate(id).back<T>(result);
      return true;
    }
    return false;
  }

  /// Returns `true` if SINT's route stack, an active overlay, or the
  /// underlying navigator has an entry that can be popped.
  ///
  /// Replaces `Navigator.canPop(context)` and `Navigator.of(context).canPop()`
  /// without requiring [BuildContext].
  bool get canPop {
    if (SintRoot.treeInitialized && (canBack || isOverlaid)) {
      return true;
    }
    return resolveNavigator()?.canPop() ?? false;
  }

  void closeAllBottomSheets({String? id}) {
    while ((isBottomSheetOpen ?? false) &&
        searchDelegate(id).navigatorKey.currentState?.canPop() == true) {
      searchDelegate(id).navigatorKey.currentState?.pop();
    }
  }

  void closeAllOverlays() {
    closeAllDialogsAndBottomSheets(null);
    closeAllSnackbars();
  }

  /// Closes open snackbars, dialogs, and/or bottomsheets.
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  void close<T extends Object>({
    bool closeAll = true,
    bool closeSnackbar = true,
    bool closeDialog = true,
    bool closeBottomSheet = true,
    String? id,
    T? result,
  }) {
    void handleClose(
      bool closeCondition,
      Function closeAllFunction,
      Function closeSingleFunction, [
      bool? isOpenCondition,
    ]) {
      if (closeCondition) {
        if (closeAll) {
          closeAllFunction();
        } else if (isOpenCondition == true) {
          closeSingleFunction();
        }
      }
    }

    handleClose(closeSnackbar, closeAllSnackbars, closeCurrentSnackbar);
    handleClose(closeDialog, closeAllDialogs, closeOverlay, isDialogOpen);
    handleClose(
      closeBottomSheet,
      closeAllBottomSheets,
      closeOverlay,
      isBottomSheetOpen,
    );
  }

  /// **Navigation.pushReplacement()** shortcut .<br><br>
  ///
  /// Pop the current page and pushes a new `page` to the stack
  ///
  /// It has the advantage of not needing context,
  /// so you can call from your business logic
  ///
  /// You can set a custom [transition], define a Tween [curve],
  /// and a transition [duration].
  ///
  /// You can send any type of value to the other route in the [arguments].
  ///
  /// Just like native routing in Flutter, you can push a route
  /// as a [fullscreenDialog],
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// If you want the same behavior of ios that pops a route when the user drag,
  /// you can set [popGesture] to true
  ///
  /// If you're using the [BindingsInterface] api, you must define it here
  ///
  /// By default, SINT will prevent you from push a route that you already in,
  /// if you want to push anyway, set [preventDuplicates] to false
  Future<T?>? off<T>(
    Widget Function() page, {
    bool? opaque,
    Transition? transition,
    Curve? curve,
    bool? popGesture,
    bool? limitedSwipe,
    String? id,
    String? routeName,
    dynamic arguments,
    List<BindingsInterface> bindings = const [],
    bool fullscreenDialog = false,
    bool preventDuplicates = true,
    Duration? duration,
    double Function(BuildContext context)? gestureWidth,
  }) {
    routeName ??= "/${page.runtimeType.toString()}";
    routeName = _cleanRouteName(routeName);
    if (_useFallbackNavigator(id)) {
      return _findMountedNavigator()!.pushReplacement<T, Object?>(
        MaterialPageRoute<T>(
          builder: (_) => page(),
          settings: RouteSettings(name: routeName, arguments: arguments),
          fullscreenDialog: fullscreenDialog,
        ),
      );
    }
    if (preventDuplicates && routeName == currentRoute) {
      return null;
    }
    return searchDelegate(id).off(
      page,
      opaque: opaque ?? defaultOpaqueRoute,
      transition: transition,
      curve: curve,
      popGesture: popGesture,
      limitedSwipe: limitedSwipe,
      id: id,
      routeName: routeName,
      arguments: arguments,
      bindings: bindings,
      fullscreenDialog: fullscreenDialog,
      preventDuplicates: preventDuplicates,
      duration: duration,
      gestureWidth: gestureWidth,
    );
  }

  Future<T?> offUntil<T>(
    Widget Function() page,
    bool Function(SintPage) predicate, [
    Object? arguments,
    String? id,
  ]) {
    return searchDelegate(id).offUntil(page, predicate, arguments);
  }

  ///
  /// Push a `page` and pop several pages in the stack
  /// until [predicate] returns true. [predicate] is optional
  ///
  /// It has the advantage of not needing context,
  /// so you can call from your business logic
  ///
  /// You can set a custom [transition], a [curve] and a transition [duration].
  ///
  /// You can send any type of value to the other route in the [arguments].
  ///
  /// Just like native routing in Flutter, you can push a route
  /// as a [fullscreenDialog],
  ///
  /// [predicate] can be used like this:
  /// `Sint.until((route) => Sint.currentRoute == '/home')`so when you get to home page,
  /// or also like
  /// `Sint.until((route) => !Sint.isDialogOpen())`, to make sure the dialog
  /// is closed
  ///
  /// [id] is for when you are using nested navigation,
  /// as explained in documentation
  ///
  /// If you want the same behavior of ios that pops a route when the user drag,
  /// you can set [popGesture] to true
  ///
  /// If you're using the [BindingsInterface] api, you must define it here
  Future<T?>? offAll<T>(
    Widget Function() page, {
    bool Function(SintPage<dynamic>)? predicate,
    bool? opaque,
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
    double Function(BuildContext context)? gestureWidth,
  }) {
    routeName ??= "/${page.runtimeType.toString()}";
    routeName = _cleanRouteName(routeName);
    if (_useFallbackNavigator(id)) {
      return _findMountedNavigator()!.pushAndRemoveUntil<T>(
        MaterialPageRoute<T>(
          builder: (_) => page(),
          settings: RouteSettings(name: routeName, arguments: arguments),
          fullscreenDialog: fullscreenDialog,
        ),
        (route) {
          if (predicate == null) return false;
          final name = route.settings.name ?? '';
          return predicate(
            SintPage(name: name, page: () => const SizedBox.shrink()),
          );
        },
      );
    }
    return searchDelegate(id).offAll<T>(
      page,
      predicate: predicate,
      opaque: opaque ?? defaultOpaqueRoute,
      popGesture: popGesture,
      limitedSwipe: limitedSwipe,
      id: id,
      routeName: routeName,
      arguments: arguments,
      bindings: bindings,
      fullscreenDialog: fullscreenDialog,
      transition: transition,
      curve: curve,
      duration: duration,
      gestureWidth: gestureWidth,
    );
  }

  /// Takes a route [name] String generated by [to], [off], [offAll]
  /// (and similar context navigation methods), cleans the extra chars and
  /// accommodates the format.
  /// TODO: check for a more "appealing" URL naming convention.
  /// `() => MyHomeScreenView` becomes `/my-home-screen-view`.
  String _cleanRouteName(String name) {
    name = name.replaceAll('() => ', '');

    if (!name.startsWith('/')) {
      name = '/$name';
    }
    return Uri.tryParse(name)?.toString() ?? name;
  }

  // ─── Web-Aware Navigation ──────────────────────────────────

  /// Returns `true` when running on Flutter web (browser environment).
  /// Use this to conditionally hide back buttons, adjust layouts, or
  /// switch navigation strategies between web and mobile.
  bool get isWeb => kIsWeb;

  /// Returns `false` on web (browser back/forward arrows handle navigation)
  /// and `true` on mobile (where an in-app back button is needed).
  ///
  /// Usage in AppBars:
  /// ```dart
  /// AppBar(
  ///   automaticallyImplyLeading: Sint.showBackButton,
  /// )
  /// ```
  bool get showBackButton => !kIsWeb;

  /// Hard-reset the app to its initial route, clearing **everything**.
  ///
  /// Discards the entire navigation stack, disposes all non-permanent
  /// controllers, and reloads `initialRoute` from scratch — as if the
  /// app was just opened.
  ///
  /// [keep] — Optional set of types to preserve during the reset.
  /// Controllers in this set won't be deleted, useful for auth services
  /// or global state that must survive the reset.
  ///
  /// ```dart
  /// // Full hard reset (default):
  /// Sint.toInitial();
  ///
  /// // Keep AuthController alive during reset:
  /// Sint.toInitial(keep: {AuthController});
  /// ```
  Future<void> toInitial({Set<Type>? keep, String? id}) async {
    final delegate = searchDelegate(id);
    final initialRoute =
        rootController.config.initialRoute ??
        delegate.registeredRoutes.firstOrNull?.name ??
        '/';

    // Hard reset: delete all non-permanent dependencies except [keep]
    if (keep != null && keep.isNotEmpty) {
      final keys = InjectionExtension.registeredKeys.toList();
      for (final key in keys) {
        final shouldKeep = keep.contains(
          InjectionExtension.registeredTypeForKey(key),
        );
        if (!shouldKeep) {
          delete(key: key, force: false);
        } else {
          InjectionExtension.detachInstanceFromOwners(key);
        }
      }
    } else {
      deleteAll(force: false);
    }

    // Navigate to initial route, forcing a full reload
    offAllNamed(initialRoute, id: id);
  }

  // ─── End Web-Aware Navigation ────────────────────────────

  /// Switches the active `Sint.locale` (loading any deferred lazy translation
  /// bundles first), notifies reactive `.tr` / `Sint.locale` observers in `O(1)`
  /// (`Obx` and `Computed`), and updates the root app/router without triggering
  /// a full debug tree reassemble (`performReassemble`).
  Future<void> updateLocale(Locale l) async {
    await Sint.ensureLocaleLoaded(l);
    Sint.locale = l;
    if (SintRoot.treeInitialized) {
      final root = rootController;
      root.update();
      final delegate = root.config.routerDelegate;
      if (delegate is SintDelegate) {
        delegate.notifyLocaleChanged();
      }
    }
  }

  /// As a rule, Flutter knows which widget to update,
  /// so this command is rarely needed. We can mention situations
  /// where you use const so that ui are not updated with setState,
  /// but you want it to be forcefully updated when an event like
  /// language change happens. using context to make the widget dirty
  /// for performRebuild() is a viable solution.
  /// However, in situations where this is not possible, or at least,
  /// is not desired by the developer, the only solution for updating
  /// ui that Flutter does not want to update is to use reassemble
  /// to forcibly rebuild all ui. Attention: calling this function will
  /// reconstruct the application from the sketch, use this with caution.
  /// Your entire application will be rebuilt, and touch events will not
  /// work until the end of rendering.
  Future<void> forceAppUpdate() async {
    await engine.performReassemble();
  }

  void appUpdate() => rootController.update();

  /// Updates the theme using `ThemeData` from `package:flutter/material.dart`.
  ///
  /// **Migration notice:** this supported SDK Material API is planned for
  /// deprecation once a stable standalone SINT replacement is available.
  /// A `material_ui.ThemeData` cannot be passed here; see the
  /// [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
  void changeTheme(ThemeData theme) {
    rootController.setTheme(theme);
  }

  /// Updates the theme mode using `package:flutter/material.dart` types.
  ///
  /// **Migration notice:** this supported SDK Material API is planned for
  /// deprecation once a stable standalone SINT replacement is available.
  /// A `material_ui.ThemeMode` cannot be passed here; see the
  /// [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
  void changeThemeMode(ThemeMode themeMode) {
    rootController.setThemeMode(themeMode);
  }

  /// Updates the standalone Material theme in [SintApp].
  void changeMaterialTheme(material.ThemeData value) =>
      rootController.setMaterialTheme(value);

  /// Selects light, dark or system mode for standalone Material.
  void changeMaterialThemeMode(material.ThemeMode value) =>
      rootController.setMaterialThemeMode(value);

  /// Updates the standalone Cupertino theme in [SintApp].
  void changeCupertinoTheme(cupertino.CupertinoThemeData value) =>
      rootController.setCupertinoTheme(value);

  GlobalKey<NavigatorState>? addKey(GlobalKey<NavigatorState> newKey) {
    return rootController.addKey(newKey);
  }

  SintDelegate? nestedKey(String? key) {
    return rootController.nestedKey(key);
  }

  SintDelegate searchDelegate(String? k) {
    SintDelegate key;
    if (k == null) {
      key = Sint.rootController.rootDelegate;
    } else {
      if (!keys.containsKey(k)) {
        throw ArgumentError.value(k, 'k', 'Route id ($k) not found');
      }
      key = keys[k]!;
    }

    // if (_key.listenersLength == 0 && !testMode) {
    //   throw """You are trying to use contextless navigation without
    //   a GetMaterialApp or Sint.key.
    //   If you are testing your app, you can use:
    //   [Sint.testMode = true], or if you are running your app on
    //   a physical device or emulator, you must exchange your [MaterialApp]
    //   for a [GetMaterialApp].
    //   """;
    // }

    return key;
  }

  /// give name from current route
  String get currentRoute => SintRoot.treeInitialized ? routing.current : '';

  /// give name from previous route
  String get previousRoute => SintRoot.treeInitialized ? routing.previous : '';

  /// check if snackbar is open
  bool get isSnackbarOpen =>
      SnackbarController.isSnackbarBeingShown; //routing.isSnackbar;

  void closeAllSnackbars() {
    SnackbarController.cancelAllSnackbars();
  }

  Future<void> closeCurrentSnackbar() async {
    await SnackbarController.closeCurrentSnackbar();
  }

  /// check if dialog is open
  bool? get isDialogOpen => SintRoot.treeInitialized ? routing.isDialog : false;

  /// check if bottomsheet is open
  bool? get isBottomSheetOpen =>
      SintRoot.treeInitialized ? routing.isBottomSheet : false;

  /// check if any overlay (dialog, bottomsheet, or popup route) is open
  bool get isOverlaid =>
      (isDialogOpen ?? false) ||
      (isBottomSheetOpen ?? false) ||
      (rawRoute is PopupRoute);

  /// check if navigator can go back
  bool get canBack => SintRoot.treeInitialized && searchDelegate(null).canBack;

  /// check a raw current route
  Route<dynamic>? get rawRoute =>
      SintRoot.treeInitialized ? routing.route : null;

  /// check if default opaque route is enable
  bool get isOpaqueRouteDefault => defaultOpaqueRoute;

  /// give access to currentContext
  BuildContext? get context => SintRoot.treeInitialized
      ? key.currentContext
      : _findMountedNavigator()?.context;

  /// give access to current Overlay Context
  BuildContext? get overlayContext {
    final overlayState = SintRoot.treeInitialized
        ? key.currentState?.overlay
        : _findMountedNavigator(rootNavigator: true)?.overlay;
    if (overlayState == null || !overlayState.mounted) return null;
    BuildContext? overlay;
    overlayState.context.visitChildElements((element) {
      overlay = element;
    });
    return overlay;
  }

  /// Returns the SDK Material theme, or its fallback without a current context.
  ///
  /// **Migration notice:** this supported getter reads `Theme` from
  /// `package:flutter/material.dart`, not the standalone Material theme.
  /// Deprecation is planned after a stable standalone SINT replacement; see the
  /// [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
  ThemeData get theme {
    var theme = ThemeData.fallback();
    if (context != null) {
      theme = Theme.of(context!);
    }
    return theme;
  }

  /// The standalone Material theme inherited by the current navigator.
  material.ThemeData get materialTheme => context == null
      ? material.ThemeData.fallback()
      : material.Theme.of(context!);

  /// The standalone Cupertino theme inherited by the current navigator.
  cupertino.CupertinoThemeData get cupertinoTheme => context == null
      ? const cupertino.CupertinoThemeData()
      : cupertino.CupertinoTheme.of(context!);

  /// The current null safe [WidgetsBinding]
  WidgetsBinding get engine {
    return WidgetsFlutterBinding.ensureInitialized();
  }

  /// The window to which this binding is bound.
  ui.PlatformDispatcher get window => engine.platformDispatcher;

  Locale? get deviceLocale => window.locale;

  ///The number of device pixels for each logical pixel.
  double get pixelRatio => window.implicitView!.devicePixelRatio;

  Size get size => window.implicitView!.physicalSize / pixelRatio;

  ///The horizontal extent of this size.
  double get width => size.width;

  ///The vertical extent of this size
  double get height => size.height;

  ///The distance from the top edge to the first unpadded pixel,
  ///in physical pixels.
  double get statusBarHeight => window.implicitView!.padding.top;

  ///The distance from the bottom edge to the first unpadded pixel,
  ///in physical pixels.
  double get bottomBarHeight => window.implicitView!.padding.bottom;

  ///The system-reported text scale.
  double get textScaleFactor => window.textScaleFactor;

  /// Returns the SDK Material [theme]'s text theme.
  ///
  /// Reads the legacy theme; see [theme] for the planned migration notice.
  TextTheme get textTheme => theme.textTheme;

  /// give access to Mediaquery.of(context)
  MediaQueryData get mediaQuery => MediaQuery.of(context!);

  /// Whether the SDK Material [theme] is dark.
  ///
  /// Reads the legacy theme; see [theme] for the planned migration notice.
  bool get isDarkMode => (theme.brightness == Brightness.dark);

  /// Check if dark mode theme is enable on platform on android Q+
  bool get isPlatformDarkMode =>
      (ui.PlatformDispatcher.instance.platformBrightness == Brightness.dark);

  /// Returns the SDK Material [theme]'s icon color.
  ///
  /// Reads the legacy theme; see [theme] for the planned migration notice.
  Color? get iconColor => theme.iconTheme.color;

  /// give access to FocusScope.of(context)
  FocusNode? get focusScope => FocusManager.instance.primaryFocus;

  // /// give access to Immutable MediaQuery.of(context).size.height
  // double get height => MediaQuery.of(context).size.height;

  // /// give access to Immutable MediaQuery.of(context).size.width
  // double get width => MediaQuery.of(context).size.width;

  GlobalKey<NavigatorState> get key => rootController.key;

  Map<String, SintDelegate> get keys => rootController.keys;

  /// Returns the current SDK design-system host.
  ///
  /// Its configuration and theme setters expose legacy Material types.
  /// Standalone support will require an explicit host migration; this getter
  /// does not select a host based on device, platform or build mode. See the
  /// [migration guide](https://github.com/Open-Neom/sint/blob/main/MIGRATION_DESIGN_SYSTEMS.md).
  SintRootState get rootController => SintRootState.controller;

  ConfigData get _getxController => SintRootState.controller.config;

  bool? get defaultPopGesture => _getxController.defaultPopGesture;
  bool get defaultLimitedSwipe => _getxController.defaultLimitedSwipe;
  bool get defaultOpaqueRoute => _getxController.defaultOpaqueRoute;

  Transition? get defaultTransition => _getxController.defaultTransition;

  Duration get defaultTransitionDuration {
    return _getxController.transitionDuration ??
        _getxController.defaultTransitionDuration;
  }

  Curve get defaultTransitionCurve => _getxController.defaultTransitionCurve;

  Curve get defaultDialogTransitionCurve {
    return SintRoot.treeInitialized
        ? _getxController.defaultDialogTransitionCurve
        : Curves.easeOutQuad;
  }

  Duration get defaultDialogTransitionDuration {
    return SintRoot.treeInitialized
        ? _getxController.defaultDialogTransitionDuration
        : const Duration(milliseconds: 200);
  }

  Routing get routing => _getxController.routing;

  bool get _shouldUseMock => SintTestMode.active && !SintRoot.treeInitialized;

  /// give current arguments (returns `null` safely when `SintRoot` is not mounted)
  dynamic get arguments {
    if (_shouldUseMock) return SintTestMode.arguments;
    if (!SintRoot.treeInitialized) return null;
    return rootController.rootDelegate.arguments();
  }

  /// Safely reads the current route arguments cast to [T], returning `null`
  /// if no `SintRoot` is mounted, arguments are absent, or the runtime type
  /// does not match [T].
  T? argumentsAs<T>() {
    final raw = arguments;
    return raw is T ? raw : null;
  }

  T args<T>() {
    if (_shouldUseMock) {
      return SintTestMode.arguments as T;
    }
    if (!SintRoot.treeInitialized) {
      return null as T;
    }
    return rootController.rootDelegate.arguments<T>();
  }

  // set parameters(Map<String, String?> newParameters) {
  //   rootController.parameters = newParameters;
  // }

  // @Deprecated('Use GetTestMode.active=true instead')
  set testMode(bool isTest) => SintTestMode.active = isTest;

  // @Deprecated('Use GetTestMode.active instead')
  bool get testMode => SintTestMode.active;

  Map<String, String?> get parameters {
    if (_shouldUseMock) {
      return SintTestMode.parameters;
    }
    if (!SintRoot.treeInitialized) {
      return const <String, String?>{};
    }
    return rootController.rootDelegate.parameters;
  }

  /// Path (segment) parameters of the current route only, e.g. `:id` in
  /// `/user/:id` (1.5.0). Query parameters are NOT included.
  /// Usage: `String? id = Sint.pathParams['id'];`
  Map<String, String> get pathParams {
    if (_shouldUseMock) {
      return {
        for (final e in SintTestMode.parameters.entries)
          if (e.value != null) e.key: e.value!,
      };
    }
    if (!SintRoot.treeInitialized) {
      return const <String, String>{};
    }
    return rootController.rootDelegate.pathParams;
  }

  /// Query parameters of the current route only (1.5.0).
  /// Path parameters are NOT included.
  /// Usage: `String? tab = Sint.queryParams['tab'];`
  Map<String, String> get queryParams {
    if (_shouldUseMock) return SintTestMode.queryParameters;
    if (!SintRoot.treeInitialized) return const <String, String>{};
    return rootController.rootDelegate.queryParams;
  }

  /// Primary route parameter from URL path. Returns null if none.
  /// For route '/book/:bookId' navigated as '/book/abc123', returns 'abc123'.
  /// Usage: `String? id = Sint.routeParam;`
  String? get routeParam {
    if (_shouldUseMock) return SintTestMode.routeParam;
    if (!SintRoot.treeInitialized) return null;
    return rootController.rootDelegate.routeParam;
  }

  /// Named path parameter (like Spring Boot @PathVariable).
  /// Usage: `String? id = Sint.pathParam('bookId');`
  String? pathParam(String name) {
    if (_shouldUseMock) return SintTestMode.pathParam(name);
    if (!SintRoot.treeInitialized) return null;
    return rootController.rootDelegate.pathParam(name);
  }

  /// Query parameter from URL (like Spring Boot @RequestParam).
  /// Usage: `String? page = Sint.queryParam('page');`
  String? queryParam(String name) {
    if (_shouldUseMock) return SintTestMode.queryParam(name);
    if (!SintRoot.treeInitialized) return null;
    return rootController.rootDelegate.queryParam(name);
  }

  /// Query parameter with default value.
  /// Usage: `String sort = Sint.queryParamOrDefault('sort', 'recent');`
  String queryParamOrDefault(String name, String defaultValue) {
    if (_shouldUseMock) {
      return SintTestMode.queryParamOrDefault(name, defaultValue);
    }
    if (!SintRoot.treeInitialized) return defaultValue;
    return rootController.rootDelegate.queryParamOrDefault(name, defaultValue);
  }

  /// Casts the stored router delegate to a desired type
  TDelegate? delegate<TDelegate extends RouterDelegate<TPage>, TPage>() =>
      _getxController.routerDelegate as TDelegate?;
}
