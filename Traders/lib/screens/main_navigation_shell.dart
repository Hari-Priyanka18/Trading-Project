import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../widgets/app_header_bar.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'home_dashboard_screen.dart';
import 'market_screen.dart';
import 'trade_screen.dart';
import 'portfolio_screen.dart';
import 'more_screen.dart';
import 'profile_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;

  const MainNavigationShell({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _currentIndex;
  late List<int> _tabHistory;
  DateTime? _lastBackPressAt;
  late final List<ScrollController> _tabScrollControllers;
  late final List<ValueNotifier<int>> _tabChartResetNotifiers;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _tabHistory = _currentIndex == 0 ? [0] : [0, _currentIndex];
    _tabScrollControllers = List.generate(6, (_) => ScrollController());
    _tabChartResetNotifiers = List.generate(6, (_) => ValueNotifier<int>(0));
  }

  @override
  void dispose() {
    for (final controller in _tabScrollControllers) {
      controller.dispose();
    }
    for (final notifier in _tabChartResetNotifiers) {
      notifier.dispose();
    }
    super.dispose();
  }

  void _resetTabScroll(int index) {
    if (index < 0 || index >= _tabScrollControllers.length) return;
    final controller = _tabScrollControllers[index];
    if (controller.hasClients) {
      for (final position in controller.positions) {
        if (position.pixels != 0.0) {
          position.jumpTo(0.0);
        }
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !controller.hasClients) return;
      for (final position in controller.positions) {
        if (position.pixels != 0.0) {
          position.jumpTo(0.0);
        }
      }
    });
  }

  void _resetTabChart(int index) {
    if (index < 0 || index >= _tabChartResetNotifiers.length) return;
    _tabChartResetNotifiers[index].value++;
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) {
      _resetTabScroll(index);
      return;
    }
    setState(() {
      _currentIndex = index;
      if (index == 0) {
        _tabHistory = [0];
      } else {
        _tabHistory.remove(index);
        _tabHistory.add(index);
      }
    });
    _resetTabScroll(index);
    _resetTabChart(index);
  }

  void _handleBackPress() {
    if (_tabHistory.length > 1) {
      setState(() {
        _tabHistory.removeLast();
        _currentIndex = _tabHistory.last;
      });
      _resetTabScroll(_currentIndex);
      _resetTabChart(_currentIndex);
      return;
    }
    if (_currentIndex != 0) {
      setState(() {
        _currentIndex = 0;
        _tabHistory = [0];
      });
      _resetTabScroll(0);
      _resetTabChart(0);
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    final now = DateTime.now();
    if (_lastBackPressAt != null &&
        now.difference(_lastBackPressAt!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPressAt = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeDashboardScreen(
        onSwitchTab: _onTabTapped,
        scrollController: _tabScrollControllers[0],
      ),
      MarketScreen(
        onSwitchTab: _onTabTapped,
        scrollController: _tabScrollControllers[1],
        chartResetListenable: _tabChartResetNotifiers[1],
      ),
      TradeScreen(
        onSwitchTab: _onTabTapped,
        scrollController: _tabScrollControllers[2],
        chartResetListenable: _tabChartResetNotifiers[2],
      ),
      PortfolioScreen(
        onSwitchTab: _onTabTapped,
        scrollController: _tabScrollControllers[3],
        chartResetListenable: _tabChartResetNotifiers[3],
      ),
      MoreScreen(
        onSwitchTab: _onTabTapped,
        scrollController: _tabScrollControllers[4],
      ),
      ProfileScreen(
        onSwitchTab: _onTabTapped,
        scrollController: _tabScrollControllers[5],
      ),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackPress();
      },
      child: Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Permanent Fixed Header across Home, Markets, Trade, Portfolio, More
            Container(
              color: AppColors.scaffoldBg,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final screenWidth = MediaQuery.of(context).size.width;
                      final double horizontalPadding = screenWidth < 360
                          ? 12.0
                          : (screenWidth < 400 ? 16.0 : 20.0);
                      return Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          10.0,
                          horizontalPadding,
                          6.0,
                        ),
                        child: AppHeaderBar(
                          onSwitchTab: _onTabTapped,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Active Tab Page Screen
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: screens,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTabTapped: _onTabTapped,
      ),
      ),
    );
  }
}
