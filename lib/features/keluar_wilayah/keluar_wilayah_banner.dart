import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'keluar_wilayah_controller.dart';
import 'keluar_wilayah_page.dart';

class KeluarWilayahBanner extends StatefulWidget {
  const KeluarWilayahBanner({super.key});

  @override
  State<KeluarWilayahBanner> createState() => _KeluarWilayahBannerState();
}

class _KeluarWilayahBannerState extends State<KeluarWilayahBanner> {
  final _controller = KeluarWilayahController.instance;

  @override
  void initState() {
    super.initState();
    _controller.status.addListener(_onStatus);
    _controller.start();
  }

  @override
  void dispose() {
    _controller.status.removeListener(_onStatus);
    _controller.stop();
    super.dispose();
  }

  void _onStatus() {
    final status = _controller.status.value;
    final event = status.kejadian;
    if (!status.diLuar || event == null) return;
    if (!_controller.shouldAutoOpen(event.id)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      KeluarWilayahPage.open(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<KeluarWilayahStatus>(
      valueListenable: _controller.status,
      builder: (context, status, _) {
        final event = status.kejadian;
        if (status.diLuar && event != null) {
          return _OutsideStrip(
              event: event, onTap: () => KeluarWilayahPage.open(context));
        }
        final back = status.baruKembali;
        if (back != null && !_controller.isReturnDismissed(back.id)) {
          return _ReturnBanner(
              event: back, onClose: () => _controller.dismissReturn(back.id));
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _OutsideStrip extends StatelessWidget {
  const _OutsideStrip({required this.event, required this.onTap});

  final KeluarWilayahEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final minutes =
        event.durasiMenit < 1 ? '< 1 menit' : '${event.durasiMenit} menit';
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
      child: Material(
        color: const Color(0xFFB4232A),
        borderRadius: BorderRadius.circular(18.r),
        elevation: 6,
        shadowColor: const Color(0xFFB4232A).withValues(alpha: 0.4),
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(Icons.wrong_location_outlined,
                      color: Colors.white, size: 21.sp),
                ),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Di luar wilayah · $minutes',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w800),
                      ),
                      2.verticalSpace,
                      Text(
                        event.hasReason
                            ? 'Alasan terkirim: ${event.alasan}'
                            : '± ${event.jarakMeter.round()} m dari batas ${event.namaWilayah}. Ketuk untuk detail.',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12.5.sp),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: Colors.white, size: 22.sp),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReturnBanner extends StatelessWidget {
  const _ReturnBanner({required this.event, required this.onClose});

  final KeluarWilayahEvent event;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final minutes =
        event.durasiMenit < 1 ? '< 1 menit' : '${event.durasiMenit} menit';
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: const Color(0xFF9FE0C7), width: 1.5),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF11795A).withValues(alpha: 0.16),
                blurRadius: 20,
                offset: const Offset(0, 8))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                  color: const Color(0xFFE2F6EF),
                  borderRadius: BorderRadius.circular(12.r)),
              child: Icon(Icons.check_rounded,
                  color: const Color(0xFF11795A), size: 22.sp),
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Anda kembali di wilayah tugas',
                    style: TextStyle(
                        color: const Color(0xFF11795A),
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w800),
                  ),
                  2.verticalSpace,
                  Text(
                    '${event.namaWilayah} · $minutes di luar wilayah. Admin sudah diberi tahu.',
                    style: TextStyle(
                        color: const Color(0xFF56627A), fontSize: 12.5.sp),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Tutup',
              onPressed: onClose,
              icon: Icon(Icons.close_rounded,
                  color: const Color(0xFF56627A), size: 18.sp),
            ),
          ],
        ),
      ),
    );
  }
}
