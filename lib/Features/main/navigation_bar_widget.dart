import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:luxury_golf_app/Features/Notifications/Controllers/notification_controller.dart';
import 'package:luxury_golf_app/Features/main/home_controller.dart';
import 'package:luxury_golf_app/Features/main/home_screen.dart';
import 'package:luxury_golf_app/Features/main/inbox_screen.dart';
import 'package:luxury_golf_app/Features/main/profile_screen.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:provider/provider.dart';

class MainScreens extends StatefulWidget {
  const MainScreens({super.key});

  @override
  State<MainScreens> createState() => _MainScreensState();
}

class _MainScreensState extends State<MainScreens> {
  int _currentIndex = 0;
  final List<Widget> _screens = const [
    HomeScreen(),
    InboxScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<NotificationController>().unreadUserCount;

    return ChangeNotifierProvider(
      create: (BuildContext context) => HomeController(),
      child: Scaffold(
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          items: [
            BottomNavigationBarItem(
              icon: SvgPicture.asset('assets/icons/home_icon.svg'),
              activeIcon: SvgPicture.asset('assets/icons/home_icon_colored.svg'),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: _InboxBadgeIcon(
                assetPath: 'assets/icons/inbox_icon_dis.svg',
                count: unreadCount,
              ),
              activeIcon: _InboxBadgeIcon(
                assetPath: 'assets/icons/inbox_icon_ina.svg',
                count: unreadCount,
              ),
              label: 'Inbox',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset('assets/icons/profile_icon.svg'),
              activeIcon: SvgPicture.asset(
                'assets/icons/profile_icon_colored.svg',
              ),
              label: 'Profile',
            ),
          ],
          onTap: (int index) {
            setState(() {
              _currentIndex = index;
            });
          },
        ),
        body: SafeArea(child: _screens[_currentIndex]),
      ),
    );
  }
}

class _InboxBadgeIcon extends StatelessWidget {
  final String assetPath;
  final int count;

  const _InboxBadgeIcon({required this.assetPath, required this.count});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SvgPicture.asset(assetPath),
        if (count > 0)
          Positioned(
            right: -6,
            top: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: const BoxDecoration(
                color: AppColors.redE70,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                count > 9 ? '9+' : '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
