import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'common.dart';
import 'route_screens.dart';
import 'community.dart';
import 'tabs.dart';

/// Holds the pink bottom navigation bar. Each tab has its own Navigator so the
/// bar stays visible on Search Results, Route Details, Step-by-step, Live Map
/// and Comments pages (as in the slides).
class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;
  final _keys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  Widget _tab(int i, Widget root) => Navigator(
        key: _keys[i],
        onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => root),
      );

  late final List<Widget> _pages = [
    _tab(0, const HomeScreen()),
    _tab(1, const CommunityScreen()),
    _tab(2, const ShareTabScreen()),
    _tab(3, const SavedScreen()),
    _tab(4, const AccountScreen()),
  ];

  void _select(int i) {
    if (i == _index) {
      _keys[i].currentState?.popUntil((r) => r.isFirst);
    } else {
      setState(() => _index = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final nav = _keys[_index].currentState;
        if (nav != null && nav.canPop()) {
          nav.pop();
        } else if (_index != 0) {
          setState(() => _index = 0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: C.pink,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _item(0, Icons.home_rounded),
                  _item(1, Icons.people_alt_rounded),
                  _item(2, Icons.add_circle_rounded),
                  _item(3, Icons.bookmark_rounded),
                  _item(4, Icons.account_circle_rounded),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int i, IconData icon) {
    final sel = i == _index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _select(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: sel ? 22 : 12, vertical: 9),
        decoration: BoxDecoration(
          color: sel ? C.field : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(icon, color: sel ? Colors.black : Colors.white),
      ),
    );
  }
}
