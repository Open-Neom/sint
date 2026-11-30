import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sint/sint.dart';

class _RecordingCustomTransition extends CustomTransition {
  int buildCount = 0;

  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    buildCount++;
    return FadeTransition(opacity: animation, child: child);
  }
}

void main() {
  setUp(Sint.reset);
  tearDown(Sint.reset);

  group('Issue #20 — iOS edge-only back gesture & PageView coexistence', () {
    testWidgets(
      'default iOS route limits back swipe to leading edge so horizontal PageView drags scroll instead of popping',
      (tester) async {
        final pageController = PageController(initialPage: 1);
        addTearDown(pageController.dispose);

        await tester.pumpWidget(
          SintApp(
            design: SintDesign.material,
            enableLegacyCompatibility: true,
            initialRoute: '/',
            sintPages: [
              SintPage(
                name: '/',
                page: () => const Scaffold(body: Center(child: Text('Home'))),
              ),
              SintPage(
                name: '/pages',
                page: () => Scaffold(
                  appBar: AppBar(title: const Text('Pager')),
                  body: PageView(
                    controller: pageController,
                    children: const [
                      Center(child: Text('Page 1')),
                      Center(child: Text('Page 2')),
                      Center(child: Text('Page 3')),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        Sint.toNamed('/pages');
        await tester.pumpAndSettle();

        expect(find.text('Page 2'), findsOneWidget);
        expect(Sint.currentRoute, '/pages');

        // Drag right starting from the middle of the screen (x = 300, well away
        // from the 20px leading edge). Must scroll PageView to Page 1 (>50% of 800px), NOT pop.
        await tester.dragFrom(const Offset(300, 300), const Offset(450, 0));
        await tester.pumpAndSettle();

        expect(Sint.currentRoute, '/pages');
        expect(find.text('Page 1'), findsOneWidget);

        // Now drag right starting at the leading edge (x = 8 < 20). Must pop!
        await tester.dragFrom(const Offset(8, 300), const Offset(500, 0));
        await tester.pumpAndSettle();

        expect(Sint.currentRoute, '/');
        expect(find.text('Home'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      'custom gestureWidth constrains leading edge region under default limitedSwipe',
      (tester) async {
        await tester.pumpWidget(
          SintApp(
            design: SintDesign.material,
            initialRoute: '/',
            sintPages: [
              SintPage(
                name: '/',
                page: () => const Scaffold(body: Center(child: Text('Home'))),
              ),
              SintPage(
                name: '/wide-edge',
                gestureWidth: (_) => 120.0,
                page: () =>
                    const Scaffold(body: Center(child: Text('WideEdge'))),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        Sint.toNamed('/wide-edge');
        await tester.pumpAndSettle();
        expect(Sint.currentRoute, '/wide-edge');

        // Drag starting at x = 250 (> 120) must NOT pop.
        await tester.dragFrom(const Offset(250, 300), const Offset(500, 0));
        await tester.pumpAndSettle();
        expect(Sint.currentRoute, '/wide-edge');

        // Drag starting at x = 80 (< 120) MUST pop.
        await tester.dragFrom(const Offset(80, 300), const Offset(500, 0));
        await tester.pumpAndSettle();
        expect(Sint.currentRoute, '/');
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      'explicit limitedSwipe: false on SintPage opts into full-screen back swipe',
      (tester) async {
        await tester.pumpWidget(
          SintApp(
            design: SintDesign.material,
            initialRoute: '/',
            sintPages: [
              SintPage(
                name: '/',
                page: () => const Scaffold(body: Center(child: Text('Home'))),
              ),
              SintPage(
                name: '/full-swipe',
                limitedSwipe: false,
                page: () =>
                    const Scaffold(body: Center(child: Text('FullSwipe'))),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        Sint.toNamed('/full-swipe');
        await tester.pumpAndSettle();
        expect(Sint.currentRoute, '/full-swipe');

        // Drag from center (x = 300) pops when full-screen opt-in is enabled.
        await tester.dragFrom(const Offset(300, 300), const Offset(500, 0));
        await tester.pumpAndSettle();
        expect(Sint.currentRoute, '/');
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      'SintApp(limitedSwipe: false) enables full-screen back swipe globally and per-page limitedSwipe: true overrides it',
      (tester) async {
        await tester.pumpWidget(
          SintApp(
            design: SintDesign.material,
            limitedSwipe: false,
            initialRoute: '/',
            sintPages: [
              SintPage(
                name: '/',
                page: () => const Scaffold(body: Center(child: Text('Home'))),
              ),
              SintPage(
                name: '/edge-only',
                limitedSwipe: true,
                page: () =>
                    const Scaffold(body: Center(child: Text('EdgeOnly'))),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        Sint.toNamed('/edge-only');
        await tester.pumpAndSettle();

        // Per-page limitedSwipe: true overrides app-level limitedSwipe: false.
        await tester.dragFrom(const Offset(300, 300), const Offset(500, 0));
        await tester.pumpAndSettle();
        expect(Sint.currentRoute, '/edge-only');
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      'SintApp(customTransition: ...) takes effect even when defaultTransition is omitted',
      (tester) async {
        final custom = _RecordingCustomTransition();

        await tester.pumpWidget(
          SintApp(
            design: SintDesign.material,
            customTransition: custom,
            initialRoute: '/',
            sintPages: [
              SintPage(
                name: '/',
                page: () => const Scaffold(body: Center(child: Text('Home'))),
              ),
              SintPage(
                name: '/second',
                page: () => const Scaffold(body: Center(child: Text('Second'))),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        Sint.toNamed('/second');
        await tester.pumpAndSettle();

        expect(find.text('Second'), findsOneWidget);
        expect(custom.buildCount, greaterThan(0));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  });
}
