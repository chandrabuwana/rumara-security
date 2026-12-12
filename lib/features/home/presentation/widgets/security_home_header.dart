import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/branding/residence_brand_widgets.dart';
import '../../../../core/branding/residence_branding.dart';

class SecurityHomeHeader extends StatelessWidget {
  const SecurityHomeHeader({
    super.key,
    required this.name,
    this.photoUrl,
    this.placeText,
    this.unreadCount = 0,
    required this.onAvatarTap,
    required this.onBellTap,
    this.branding = ResidenceBranding.none,
  });

  final ResidenceBranding branding;

  final String name;
  final String? photoUrl;
  final String? placeText;
  final int unreadCount;
  final VoidCallback onAvatarTap;
  final VoidCallback onBellTap;

  static String greeting(DateTime now) {
    final h = now.hour;
    if (h < 11) return 'Selamat pagi,';
    if (h < 15) return 'Selamat siang,';
    if (h < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, top + 16.h, 16.w, 86.h),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-0.35, -1),
            end: Alignment(0.35, 1),
            colors: [Color(0xFF072A63), Color(0xFF0B3D91), Color(0xFF0A7CFF)],
            stops: [0, 0.6, 1],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -top - 16.h,
              right: -16.w,
              child: IgnorePointer(
                child: Container(
                  width: 300.w,
                  height: 220.h,
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.topRight,
                      radius: 1,
                      colors: [Color(0xFF4DA8FF), Color(0x004DA8FF)],
                      stops: [0, 0.6],
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                GestureDetector(onTap: onAvatarTap, child: _avatar()),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting(DateTime.now()),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13.sp,
                        ),
                      ),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      _place(),
                    ],
                  ),
                ),
                12.horizontalSpace,
                _bell(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _place() {
    final place = placeText?.trim() ?? '';
    final branded = branding.isActive;
    final text = place.isNotEmpty ? place : (branded ? branding.title : '');
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: branded ? 6.h : 2.h),
      child: Row(
        children: [
          if (branded)
            Container(
              width: 24.r,
              height: 24.r,
              padding: EdgeInsets.all(2.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: ResidenceLogo(
                branding: branding,
                size: 20.r,
                radius: 5.r,
              ),
            )
          else
            Icon(
              Icons.location_on_outlined,
              size: 13.sp,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          (branded ? 8 : 4).horizontalSpace,
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 12.5.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final url = photoUrl?.trim() ?? '';
    return Container(
      width: 46.r,
      height: 46.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFC83D),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.6), width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: url.startsWith('http')
          ? Image.network(
              url,
              width: 46.r,
              height: 46.r,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _initial(initial),
            )
          : _initial(initial),
    );
  }

  Widget _initial(String initial) {
    return Text(
      initial,
      style: TextStyle(
        color: const Color(0xFF3A2A00),
        fontSize: 18.sp,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _bell() {
    return Semantics(
      button: true,
      label: unreadCount > 0 ? 'Notifikasi, $unreadCount baru' : 'Notifikasi',
      child: GestureDetector(
        onTap: onBellTap,
        child: SizedBox(
          width: 44.r,
          height: 44.r,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 22.sp,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  top: 2.r,
                  right: 1.r,
                  child: Container(
                    constraints: BoxConstraints(minWidth: 18.r),
                    height: 18.r,
                    padding: EdgeInsets.symmetric(horizontal: 4.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5484D),
                      borderRadius: BorderRadius.circular(99),
                      border:
                          Border.all(color: const Color(0xFF0B3D91), width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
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
      ),
    );
  }
}
