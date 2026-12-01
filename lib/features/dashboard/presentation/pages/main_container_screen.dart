import 'package:flutter/material.dart';

import '../../../event/domain/entities/cultural_event.dart';
import '../../../event/presentation/pages/event_screen.dart';
import '../../../home/presentation/pages/article_screen.dart';
import '../../../home/presentation/pages/explore_screen.dart';
import '../../../home/presentation/pages/home_screen.dart';
import '../../../package/presentation/pages/paket_kunjungan_screen.dart';
import '../../../profile/presentation/pages/profile_screen.dart';
import '../../../tour_guide/presentation/widgets/tour_guide_launcher.dart';
import '../../../umkm/presentation/pages/umkm_screen.dart';
import '../controller/main_container_controller.dart';

class MainContainerScreen extends StatefulWidget {
  const MainContainerScreen({
    this.initialIndex = 0,
    this.userName,
    super.key,
  }) : assert(initialIndex >= 0 && initialIndex < 5);

  final int initialIndex;
  final String? userName;

  @override
  State<MainContainerScreen> createState() => _MainContainerScreenState();
}

class _MainContainerScreenState extends State<MainContainerScreen> {
  late final MainContainerController _controller;

  static const _destinations = [
    _TabDestination(
        label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home),
    _TabDestination(
        label: 'UMKM',
        icon: Icons.shopping_cart_outlined,
        selectedIcon: Icons.shopping_cart),
    _TabDestination(
        label: 'Paket',
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups),
    _TabDestination(
        label: 'Event', icon: Icons.event_outlined, selectedIcon: Icons.event),
    _TabDestination(
        label: 'Profil',
        icon: Icons.person_outline,
        selectedIcon: Icons.person),
  ];

  @override
  void initState() {
    super.initState();
    _controller = MainContainerController(
      initialIndex: widget.initialIndex,
      initialUserName: widget.userName,
    );
    _controller.loadUserNameIfNeeded();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _buildScaffold(),
    );
  }

  Widget _buildScaffold() {
    final screens = [
      HomeScreen(
        userName: _controller.userName,
        onNavigateToTab: _controller.goToTab,
        onOpenArticle: _controller.openArticle,
        onOpenExplore: _controller.openExplore,
        onOpenEvent: () => _controller.openEvent(CulturalEvent.tariTopengName),
      ),
      const UmkmScreen(),
      const PaketKunjunganScreen(),
      EventScreen(
        onOpenProfile: _controller.openProfile,
        openEventName: _controller.openEventName,
      ),
      ProfileScreen(
        userName: _controller.userName,
        onUserNameChanged: _controller.updateUserName,
      ),
    ];

    return Scaffold(
      body: _controller.showArticle
          ? ArticleScreen(onBack: _controller.closeArticle)
          : _controller.showExplore
              ? ExploreScreen(
                  onBack: _controller.closeExplore,
                  onOpenEvent: _controller.openEvent,
                )
              : IndexedStack(
                  index: _controller.selectedIndex,
                  children: screens,
                ),
      floatingActionButton: const TourGuideLauncher(
        heroTag: 'dashboard-tour-guide',
      ),
      bottomNavigationBar: NavigationBar(
        height: 64,
        backgroundColor: const Color(0xFFA44132),
        indicatorColor: const Color(0xFFFFF7EA),
        indicatorShape: const CircleBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        selectedIndex: _controller.selectedIndex,
        onDestinationSelected: _controller.selectTab,
        destinations: [
          for (final destination in _destinations)
            NavigationDestination(
              icon: Icon(destination.icon, color: Colors.white),
              selectedIcon: Icon(
                destination.selectedIcon,
                color: const Color(0xFF4B291F),
              ),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}

class _TabDestination {
  const _TabDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}