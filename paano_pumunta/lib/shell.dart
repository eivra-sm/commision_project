// import 'package:flutter/material.dart';

// import 'common.dart';
// import 'community.dart';
// import 'route_screens.dart';
// import 'share_route.dart';
// import 'tabs.dart';

// class MainShell extends StatefulWidget {
//   final int initialIndex;
//   const MainShell({super.key, this.initialIndex = 0});

//   @override
//   State<MainShell> createState() => _MainShellState();
// }

// class _MainShellState extends State<MainShell> {
//   late int _index = widget.initialIndex;
//   final List<bool> _visited = [true, false, false, false, false];
//   final _keys = List.generate(5, (_) => GlobalKey<NavigatorState>());

//   @override
//   void initState() {
//     super.initState();
//     _visited[widget.initialIndex] = true;
//   }

//   Widget _buildTab(int idx) {
//     if (!_visited[idx]) return const SizedBox.shrink();
//     final pages = [
//       const HomeScreen(),
//       const CommunityScreen(),
//       const ShareTabScreen(),
//       const SavedScreen(),
//       const AccountScreen(),
//     ];
//     return Navigator(
//       key: _keys[idx],
//       onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => pages[idx]),
//     );
//   }

//   void _onTap(int i) {
//     if (i == 2) {
//       Navigator.of(
//         context,
//         rootNavigator: true,
//       ).push(MaterialPageRoute(builder: (_) => const ShareRouteScreen()));
//       return;
//     }
//     if (i == _index) {
//       _keys[i].currentState?.popUntil((r) => r.isFirst);
//     } else {
//       setState(() {
//         _visited[i] = true;
//         _index = i;
//       });
//     }
//   }

//   Widget _navItem(int i, IconData icon) {
//     final active = _index == i;
//     return GestureDetector(
//       onTap: () => _onTap(i),
//       behavior: HitTestBehavior.opaque,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 160),
//         padding: EdgeInsets.symmetric(
//           horizontal: active ? 22 : 12,
//           vertical: 7,
//         ),
//         decoration: BoxDecoration(
//           color: active ? Colors.white : Colors.transparent,
//           borderRadius: BorderRadius.circular(22),
//         ),
//         child: Icon(
//           icon,
//           color: active ? Colors.black : Colors.white,
//           size: 22,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, _) {
//         if (!didPop) _keys[_index].currentState?.maybePop();
//       },
//       child: Scaffold(
//         body: IndexedStack(
//           index: _index,
//           children: List.generate(5, _buildTab),
//         ),
//         bottomNavigationBar: Container(
//           color: C.pink,
//           padding: EdgeInsets.fromLTRB(
//             12,
//             8,
//             12,
//             8 + MediaQuery.of(context).padding.bottom,
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _navItem(0, Icons.home_rounded),
//               _navItem(1, Icons.groups),
//               _navItem(2, Icons.add_circle),
//               _navItem(3, Icons.bookmark),
//               _navItem(4, Icons.account_circle),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

import 'common.dart';
import 'community.dart';
import 'route_screens.dart';
import 'share_route.dart';
import 'tabs.dart';

class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;
  final _keys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  final _pages = const [
    HomeScreen(),
    CommunityScreen(),
    ShareTabScreen(),
    SavedScreen(),
    AccountScreen(),
  ];

  void _onTap(int i) {
    if (i == 2) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).push(MaterialPageRoute(builder: (_) => const ShareRouteScreen()));
      return;
    }
    if (i == _index) {
      _keys[i].currentState?.popUntil((r) => r.isFirst);
    } else {
      setState(() => _index = i);
    }
  }

  Widget _navItem(int i, IconData icon) {
    final active = _index == i;
    return GestureDetector(
      onTap: () => _onTap(i),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: active ? 22 : 12,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Icon(
          icon,
          color: active ? Colors.black : Colors.white,
          size: 22,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _keys[_index].currentState?.maybePop();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: List.generate(
            5,
            (i) => Navigator(
              key: _keys[i],
              onGenerateRoute: (_) =>
                  MaterialPageRoute(builder: (_) => _pages[i]),
            ),
          ),
        ),
        bottomNavigationBar: Container(
          color: C.pink,
          padding: EdgeInsets.fromLTRB(
            12,
            8,
            12,
            8 + MediaQuery.of(context).padding.bottom,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded),
              _navItem(1, Icons.groups),
              _navItem(2, Icons.add_circle),
              _navItem(3, Icons.bookmark),
              _navItem(4, Icons.account_circle),
            ],
          ),
        ),
      ),
    );
  }
}
