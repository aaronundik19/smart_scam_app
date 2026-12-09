import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/share_receiver.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'learn/learn_screen.dart';
import 'profile/profile_screen.dart';
import 'scan/detection_mode_screen.dart';
import 'scan/message_detector_screen.dart';

enum AppTab { home, learn, scan, profile }

/// Bottom navigation (Home, Learn, Scan, Profile) with a separate screen
/// stack per tab, so the bar stays visible on every screen as in the
/// prototype.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  AppTab _tab = AppTab.home;
  final _navigatorKeys = {
    for (final tab in AppTab.values) tab: GlobalKey<NavigatorState>(),
  };

  @override
  void initState() {
    super.initState();
    // Wait for the tab navigators, then scan any shared text.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ShareReceiver.instance.listen(_scanSharedText);
    });
  }

  @override
  void dispose() {
    ShareReceiver.instance.cancel(_scanSharedText);
    super.dispose();
  }

  /// Opens text shared with "Share > SmartScam" in the message detector.
  void _scanSharedText(String text) => goTo(
        AppTab.scan,
        resetTarget: true,
        push: MessageDetectorScreen(initialMessage: text, autoScan: true),
      );

  NavigatorState? _navigator(AppTab tab) => _navigatorKeys[tab]!.currentState;

  /// Switches to [tab], optionally clearing stacks and opening [push] there.
  void goTo(
    AppTab tab, {
    Widget? push,
    bool resetCurrent = false,
    bool resetTarget = false,
  }) {
    if (resetCurrent) _navigator(_tab)?.popUntil((r) => r.isFirst);
    if (resetTarget) _navigator(tab)?.popUntil((r) => r.isFirst);
    setState(() => _tab = tab);
    if (push != null) {
      _navigator(tab)?.push(MaterialPageRoute<void>(builder: (_) => push));
    }
  }

  void backToHome() => goTo(AppTab.home, resetCurrent: true, resetTarget: true);

  void _onTabTapped(int index) {
    final tab = AppTab.values[index];
    if (tab == _tab) {
      _navigator(tab)?.popUntil((r) => r.isFirst);
    } else {
      setState(() => _tab = tab);
    }
  }

  void _handleBack() {
    final navigator = _navigator(_tab);
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    } else if (_tab != AppTab.home) {
      setState(() => _tab = AppTab.home);
    } else {
      SystemNavigator.pop();
    }
  }

  Widget _rootScreen(AppTab tab) => switch (tab) {
        AppTab.home => const HomeScreen(),
        AppTab.learn => const LearnScreen(),
        AppTab.scan => const DetectionModeScreen(),
        AppTab.profile => const ProfileScreen(),
      };

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      state: this,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack();
        },
        child: Scaffold(
          body: IndexedStack(
            index: _tab.index,
            children: [
              for (final tab in AppTab.values)
                HeroControllerScope.none(
                  child: Navigator(
                    key: _navigatorKeys[tab],
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => _rootScreen(tab),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _tab.index,
            onTap: _onTabTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.navBar,
            selectedItemColor: AppColors.accent,
            unselectedItemColor: AppColors.textSecondary,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.menu_book_rounded), label: 'Learn'),
              BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Scan'),
              BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lets screens inside the tabs switch tabs, e.g. "Return to Dashboard".
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.state, required super.child});

  final MainShellState state;

  static MainShellState of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>()!.state;

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}
