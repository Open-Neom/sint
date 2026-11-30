import 'package:flutter/widgets.dart';
import 'package:sint/injection/src/bind.dart';
import 'package:sint/injection/src/domain/interfaces/bindings_interface.dart';
import 'package:sint/injection/src/domain/models/binds.dart';
import 'package:sint/navigation/src/domain/interfaces/sint_middleware.dart';
import 'package:sint/navigation/src/domain/typedefs/navigation_typedefs.dart';
import 'package:sint/navigation/src/router/index.dart';
import 'package:sint/navigation/src/router/middleware_runner.dart';

import 'router_report_manager.dart';

class SintPageRoute<T> extends PageRoute<T>
    with SintPageRouteTransitionMixin<T>, PageRouteReportMixin {
  /// Creates a page route for use in an iOS designed app.
  ///
  /// The [page], [maintainState], and [fullscreenDialog] arguments must not
  /// be null.
  SintPageRoute({
    super.settings,
    this.transitionDuration = const Duration(milliseconds: 300),
    this.reverseTransitionDuration = const Duration(milliseconds: 300),
    this.opaque = true,
    this.parameter,
    this.gestureWidth,
    this.curve,
    this.alignment,
    this.transition,
    this.popGesture,
    this.limitedSwipe,
    this.customTransition,
    this.barrierDismissible = false,
    this.barrierColor,
    BindingsInterface? binding,
    List<BindingsInterface> bindings = const [],
    this.binds,
    this.routeName,
    this.page,
    this.title,
    this.showCupertinoParallax = true,
    this.barrierLabel,
    this.maintainState = true,
    super.fullscreenDialog,
    this.middlewares,
  }) : bindings = (binding == null) ? bindings : [...bindings, binding],
       _middlewareRunner = MiddlewareRunner(middlewares);

  @override
  final Duration transitionDuration;
  @override
  final Duration reverseTransitionDuration;

  final SintPageBuilder? page;
  final String? routeName;
  final CustomTransition? customTransition;
  final List<BindingsInterface> bindings;
  final Map<String, String>? parameter;
  final List<Bind>? binds;

  @override
  final bool showCupertinoParallax;

  @override
  final bool opaque;
  final bool? popGesture;
  final bool? limitedSwipe;

  @override
  final bool barrierDismissible;
  final Transition? transition;
  final Curve? curve;
  final Alignment? alignment;
  final List<SintMiddleware>? middlewares;

  @override
  final Color? barrierColor;

  @override
  final String? barrierLabel;

  @override
  final bool maintainState;

  final MiddlewareRunner _middlewareRunner;

  @override
  void dispose() {
    super.dispose();
    _middlewareRunner.runOnPageDispose();
    _child = null;
  }

  Widget? _child;

  Widget _getChild() {
    if (_child != null) return _child!;

    final localBinds = <Bind>[...?binds];
    final collectedBinds = <Bind>[];

    if (bindings.isNotEmpty || localBinds.isEmpty) {
      final bindingsToBind = _middlewareRunner.runOnBindingsStart(
        <BindingsInterface>[...bindings],
      );
      if (bindingsToBind != null) {
        for (final item in bindingsToBind) {
          final dep = item.dependencies();
          if (dep is List<Bind>) {
            collectedBinds.addAll(dep);
          }
        }
      }
    }

    if (localBinds.isNotEmpty) {
      final resolvedLocal = _middlewareRunner.runOnBindingsStart(localBinds);
      if (resolvedLocal != null) {
        collectedBinds.addAll(resolvedLocal);
      }
    }

    final pageToBuild = _middlewareRunner.runOnPageBuildStart(page)!;
    final builtPage = _middlewareRunner.runOnPageBuilt(pageToBuild());

    if (collectedBinds.isNotEmpty) {
      _child = Binds(binds: collectedBinds, child: builtPage);
    } else {
      _child = builtPage;
    }

    return _child!;
  }

  @override
  Widget buildContent(BuildContext context) {
    return _getChild();
  }

  @override
  final String? title;

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';

  @override
  final double Function(BuildContext context)? gestureWidth;
}

mixin PageRouteReportMixin<T> on Route<T> {
  @override
  void install() {
    super.install();
    RouterReportManager.instance.reportCurrentRoute(this);
  }

  @override
  void dispose() {
    super.dispose();
    RouterReportManager.instance.reportRouteDispose(this);
  }
}
