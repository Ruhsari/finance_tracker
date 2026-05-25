import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../states/local_sum_provider.dart';
import '../ui/filters_page.dart';
import '../ui/history_page.dart';
import '../ui/home_screen.dart';
import '../ui/statistic_page.dart';

class MainNavigationContainer extends StatefulWidget {
  const MainNavigationContainer({super.key});
  @override
  State<MainNavigationContainer> createState() => _MainNavigationContainerState();
}

class _MainNavigationContainerState extends State<MainNavigationContainer>
    with WidgetsBindingObserver {

  int _selectedIndex = 0;
  late List<Widget> _visualPages;

  // ─── Цветовая палитра ────────────────────────────────────────────────────
  static const Color _purple2     = Color(0xFF7C4DCC);
  static const Color _purpleLight = Color(0xFFF3EEFF);
  static const Color _textGrey    = Color(0xFF9E9AA7);
  static const Color _textDark    = Color(0xFF1A1040);

  @override
  void initState() {
    _visualPages = [HomeScreen(), FiltersPage(), StatisticPage(), HistoryPage()];
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      print("App Resumed - Refreshing Data");
      Provider.of<LocalSumProvider>(context, listen: false).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _visualPages),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    final items = [
      _NavItem(icon: Icons.home_rounded,        label: 'Home'),
      _NavItem(icon: Icons.list_alt_rounded,    label: 'Filters'),
      _NavItem(icon: Icons.pie_chart_rounded,   label: 'Stats'),
      _NavItem(icon: Icons.history_rounded,     label: 'History'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DCC).withOpacity(0.10),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final isSelected = _selectedIndex == index;
              return GestureDetector(
                onTap: () => _onItemTapped(index),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? _purpleLight : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[index].icon,
                        size: isSelected ? 22 : 22,
                        color: isSelected ? _purple2 : _textGrey,
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: isSelected
                            ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            items[index].label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _purple2,
                            ),
                          ),
                        )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}