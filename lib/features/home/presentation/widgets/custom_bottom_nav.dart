import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'emergency_hold_button.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final VoidCallback? onEmergencyPressed;
  final int notificationCount;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onEmergencyPressed,
    this.notificationCount = 0,
  });

  static const _active = Color(0xFF0B3D91);
  static const _inactive = Color(0xFF56627A);
  static const _danger = Color(0xFFB4232A);

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final lift = 30.h;
    final barHeight = 84.h + bottomPadding;

    return SizedBox(
      height: lift + barHeight,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: barHeight,
            child: Container(
              padding: EdgeInsets.fromLTRB(6.w, 10.h, 6.w, bottomPadding),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE1E6EF))),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1F0A2A66),
                    blurRadius: 24,
                    offset: Offset(0, -8),
                    spreadRadius: -16,
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Beranda',
                    index: 0,
                  ),
                  _buildNavItem(
                    icon: Icons.calendar_today_outlined,
                    activeIcon: Icons.calendar_today,
                    label: 'Kalender',
                    index: 1,
                  ),
                  const Expanded(child: SizedBox.shrink()),
                  _buildNavItem(
                    icon: Icons.chat_bubble_outline,
                    activeIcon: Icons.chat_bubble,
                    label: 'Pesan',
                    index: 2,
                  ),
                  _buildNavItem(
                    icon: Icons.notifications_none_rounded,
                    activeIcon: Icons.notifications_rounded,
                    label: 'Notifikasi',
                    index: 3,
                    badge: notificationCount,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EmergencyHoldButton(onTriggered: onEmergencyPressed),
                  4.verticalSpace,
                  Text(
                    'Darurat',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w800,
                      color: _danger,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    int badge = 0,
  }) {
    final isActive = currentIndex == index;
    final color = isActive ? _active : _inactive;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 26.r,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(isActive ? activeIcon : icon, color: color, size: 24.r),
                  if (badge > 0)
                    Positioned(
                      top: -6.r,
                      left: 14.r,
                      child: Container(
                        constraints: BoxConstraints(minWidth: 18.r),
                        height: 18.r,
                        padding: EdgeInsets.symmetric(horizontal: 4.r),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5484D),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          badge > 99 ? '99+' : '$badge',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            4.verticalSpace,
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
