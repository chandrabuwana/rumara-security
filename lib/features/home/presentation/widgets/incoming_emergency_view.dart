import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../cctv_monitoring/data/cctv_monitoring_models.dart';
import 'home_sections.dart';

class IncomingEmergencyView extends StatelessWidget {
  const IncomingEmergencyView({
    super.key,
    required this.item,
    required this.busy,
    required this.onAccept,
    required this.onResolve,
    this.onCall,
    this.onOpenLive,
    this.cameraPreview,
  });

  final CctvEmergencyItem item;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onResolve;
  final VoidCallback? onCall;
  final VoidCallback? onOpenLive;
  final Widget? cameraPreview;

  static String agoText(DateTime? at, DateTime now) {
    if (at == null) return 'BARU SAJA';
    final diff = now.difference(at.toLocal());
    if (diff.inMinutes < 1) return 'BARU SAJA';
    if (diff.inMinutes < 60) return '${diff.inMinutes} MENIT LALU';
    return '${diff.inHours} JAM LALU';
  }

  static String clock(DateTime? at) {
    if (at == null) return '-';
    final d = at.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
  }

  String get _place {
    final unit = (item.unitNumber ?? '').trim();
    if (unit.isNotEmpty) return 'Unit $unit';
    final loc = (item.location ?? '').trim();
    return loc.isNotEmpty ? loc : 'Lokasi belum diketahui';
  }

  String get _responder {
    final officer = (item.officerName ?? '').trim();
    if (!item.isAccepted) return 'Belum ada petugas yang merespons';
    if (officer.isEmpty) return 'Petugas menuju lokasi';
    return '$officer menuju lokasi';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final now = DateTime.now();
    final reporter = (item.reporterName ?? '').trim();
    final sub = [
      if (reporter.isNotEmpty) reporter,
      if ((item.location ?? '').trim().isNotEmpty && (item.unitNumber ?? '').trim().isNotEmpty)
        item.location!.trim(),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Container(
            padding: EdgeInsets.fromLTRB(16.w, top + 16.h, 16.w, 18.h),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.35, -1),
                end: Alignment(0.35, 1),
                colors: [Color(0xFF7A1218), Color(0xFFB4232A), Color(0xFFE5484D)],
                stops: [0, 0.6, 1],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _PulseDot(),
                    8.horizontalSpace,
                    Expanded(
                      child: Text(
                        'PANGGILAN DARURAT · ${agoText(item.dispatchedAt, now)}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                12.verticalSpace,
                Row(
                  children: [
                    Container(
                      width: 56.r,
                      height: 56.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.warning_amber_rounded, color: Colors.white, size: 30.sp),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _place,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          if (sub.isNotEmpty)
                            Text(
                              sub,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13.5.sp,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                14.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      flex: 14,
                      child: SizedBox(
                        height: 52.h,
                        child: ElevatedButton.icon(
                          onPressed: busy || item.isAccepted ? null : onAccept,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: HomePalette.red,
                            disabledBackgroundColor: Colors.white.withValues(alpha: 0.85),
                            disabledForegroundColor: HomePalette.red,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                          ),
                          icon: Icon(
                            item.isAccepted ? Icons.check_rounded : Icons.near_me_outlined,
                            size: 19.sp,
                          ),
                          label: Text(
                            item.isAccepted ? 'Sudah direspons' : 'Saya menuju lokasi',
                            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                    10.horizontalSpace,
                    Expanded(
                      flex: 6,
                      child: SizedBox(
                        height: 52.h,
                        child: OutlinedButton.icon(
                          onPressed: onCall,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha: 0.16),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: Colors.white.withValues(alpha: 0.5),
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                          ),
                          icon: Icon(Icons.call_outlined, size: 18.sp),
                          label: Text(
                            'Telepon',
                            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                10.verticalSpace,
                Row(
                  children: [
                    Icon(Icons.groups_outlined, size: 15.sp, color: Colors.white.withValues(alpha: 0.92)),
                    8.horizontalSpace,
                    Expanded(
                      child: Text(
                        _responder,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12.5.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (cameraPreview != null) ...[
                _cameraCard(),
                14.verticalSpace,
              ],
              _detailCard(),
              14.verticalSpace,
              SizedBox(
                height: 50.h,
                child: OutlinedButton(
                  onPressed: busy ? null : onResolve,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: HomePalette.ink,
                    side: const BorderSide(color: HomePalette.line, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                  ),
                  child: busy
                      ? SizedBox(
                          width: 20.r,
                          height: 20.r,
                          child: const CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : Text(
                          'Tandai selesai ditangani',
                          style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.w800),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cameraCard() {
    final name = (item.cameraName ?? '').trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 150.h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF3B4A5E), Color(0xFF111827)],
                      ),
                    ),
                  ),
                  cameraPreview!,
                  Positioned(
                    left: 12.w,
                    top: 12.h,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5383B),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '● LIVE',
                        style: TextStyle(color: Colors.white, fontSize: 11.5.sp, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  if (name.isNotEmpty)
                    Positioned(
                      left: 12.w,
                      right: 12.w,
                      bottom: 10.h,
                      child: Text(
                        'Kamera terdekat · $name',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          shadows: const [Shadow(color: Colors.black54, blurRadius: 6)],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            InkWell(
              onTap: onOpenLive,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Buka tayangan penuh',
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: HomePalette.navy),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: HomePalette.navy, size: 22.sp),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailCard() {
    final rows = <(String, String)>[
      if ((item.reporterName ?? '').trim().isNotEmpty) ('Penghuni', item.reporterName!.trim()),
      ('Waktu', clock(item.dispatchedAt)),
      if ((item.category ?? '').trim().isNotEmpty) ('Kategori', item.category!.trim()),
      ('Petugas', item.isAccepted ? ((item.officerName ?? '').trim().isEmpty ? 'Sudah direspons' : item.officerName!.trim()) : 'Belum ada'),
      ('Kode', item.code),
    ];
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Detail', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, color: HomePalette.ink)),
          6.verticalSpace,
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              decoration: BoxDecoration(
                border: i == 0 ? null : const Border(top: BorderSide(color: HomePalette.soft)),
              ),
              child: Row(
                children: [
                  Text(rows[i].$1, style: TextStyle(fontSize: 14.sp, color: HomePalette.muted)),
                  12.horizontalSpace,
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: HomePalette.ink),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: 10.r,
        height: 10.r,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.8 * (1 - _c.value)),
              spreadRadius: 10 * _c.value,
            ),
          ],
        ),
      ),
    );
  }
}
