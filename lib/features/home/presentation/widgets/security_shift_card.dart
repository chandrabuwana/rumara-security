import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../bloc/home_state.dart';

enum ShiftCardStatus { belumAbsen, bertugas, selesai, cuti, tidakAdaShift }

class SecurityShiftCard extends StatelessWidget {
  const SecurityShiftCard({
    super.key,
    required this.attendanceInfo,
    required this.isPengawas,
    required this.teamNames,
    this.shiftName,
    this.shiftDate,
    this.startTime,
    this.endTime,
    this.checkinTime,
    this.presentCount,
    this.totalCount,
    required this.onStartWork,
    required this.onFinish,
    this.onTeamTap,
    this.onTrackLocation,
  });

  final AttendanceInfo attendanceInfo;
  final bool isPengawas;
  final List<String> teamNames;
  final String? shiftName;
  final String? shiftDate;
  final String? startTime;
  final String? endTime;
  final String? checkinTime;
  final int? presentCount;
  final int? totalCount;
  final VoidCallback onStartWork;
  final VoidCallback onFinish;
  final VoidCallback? onTeamTap;
  final VoidCallback? onTrackLocation;

  static const _navy = Color(0xFF0B3D91);
  static const _ink = Color(0xFF0E1B33);
  static const _muted = Color(0xFF56627A);
  static const _avatarColors = [
    Color(0xFF0A7CFF),
    Color(0xFF12A579),
    Color(0xFFFF8A3D),
    Color(0xFF7A45DA),
  ];
  static const _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu'
  ];
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  ShiftCardStatus get status {
    if (attendanceInfo.isCheckedOut) return ShiftCardStatus.selesai;
    if (attendanceInfo.isCheckedIn) return ShiftCardStatus.bertugas;
    if (!isPengawas && attendanceInfo.isOnLeave) return ShiftCardStatus.cuti;
    if (!attendanceInfo.hasShift) return ShiftCardStatus.tidakAdaShift;
    return ShiftCardStatus.belumAbsen;
  }

  bool get _canStart {
    if (isPengawas) {
      return !attendanceInfo.isCheckedOut && !attendanceInfo.isCheckedIn;
    }
    return status == ShiftCardStatus.belumAbsen;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final window = _shiftWindow();
    final s = status;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F0A2A66), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(
              color: Color(0x140A2A66), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _formatLongDate(now),
                        maxLines: 1,
                        style: TextStyle(
                            fontSize: 16.5.sp,
                            fontWeight: FontWeight.w800,
                            color: _ink),
                      ),
                    ),
                    2.verticalSpace,
                    Text(
                      _subtitle(s, window, now),
                      style: TextStyle(fontSize: 13.sp, color: _muted),
                    ),
                  ],
                ),
              ),
              8.horizontalSpace,
              _statusChip(s),
            ],
          ),
          if (s == ShiftCardStatus.bertugas && window != null) ...[
            14.verticalSpace,
            _progress(window, now),
          ],
          if (teamNames.isNotEmpty ||
              (isPengawas && (totalCount ?? 0) > 0)) ...[
            14.verticalSpace,
            _teamRow(s),
          ] else if (s == ShiftCardStatus.bertugas) ...[
            8.verticalSpace,
            Align(alignment: Alignment.centerRight, child: _finishLink()),
          ],
          if (_canStart) ...[
            14.verticalSpace,
            _startButton(),
            8.verticalSpace,
            Text(
              'Absen dengan foto wajah dan lokasi pos.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: _muted),
            ),
          ],
        ],
      ),
    );
  }

  String _subtitle(
      ShiftCardStatus s, (DateTime, DateTime)? window, DateTime now) {
    switch (s) {
      case ShiftCardStatus.tidakAdaShift:
        return 'Tidak ada shift hari ini';
      case ShiftCardStatus.cuti:
        return 'Anda sedang cuti hari ini';
      case ShiftCardStatus.bertugas:
        final masuk = _parseDateTime(checkinTime);
        final parts = <String>[];
        if (masuk != null) parts.add('Masuk ${_hm(masuk, ':')}');
        if (window != null) {
          final left = window.$2.difference(now);
          parts.add(left.isNegative
              ? 'waktu shift habis'
              : 'sisa ${_duration(left)}');
        }
        return parts.isEmpty
            ? (shiftName ?? 'Sedang bertugas')
            : parts.join(' · ');
      case ShiftCardStatus.selesai:
      case ShiftCardStatus.belumAbsen:
        final name = (shiftName ?? '').trim();
        final range = window == null
            ? ''
            : '${_hm(window.$1, '.')} – ${_hm(window.$2, '.')}';
        return [if (name.isNotEmpty) name, if (range.isNotEmpty) range]
            .join(' · ');
    }
  }

  Widget _statusChip(ShiftCardStatus s) {
    late Color bg;
    late Color fg;
    late String label;
    switch (s) {
      case ShiftCardStatus.belumAbsen:
        bg = const Color(0xFFFFF1E2);
        fg = const Color(0xFF9A4A06);
        label = 'Belum absen';
      case ShiftCardStatus.bertugas:
        bg = const Color(0xFFE2F6EF);
        fg = const Color(0xFF11795A);
        label = 'Bertugas';
      case ShiftCardStatus.selesai:
        bg = const Color(0xFFEEF1F6);
        fg = _muted;
        label = 'Selesai';
      case ShiftCardStatus.cuti:
        bg = const Color(0xFFEEF1F6);
        fg = _muted;
        label = 'Cuti';
      case ShiftCardStatus.tidakAdaShift:
        bg = const Color(0xFFEEF1F6);
        fg = _muted;
        label = 'Libur';
    }
    return Container(
      height: 28.h,
      padding: EdgeInsets.symmetric(horizontal: 11.w),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.r,
            height: 7.r,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          6.horizontalSpace,
          Text(
            label,
            style: TextStyle(
                fontSize: 12.5.sp, fontWeight: FontWeight.w800, color: fg),
          ),
        ],
      ),
    );
  }

  Widget _progress((DateTime, DateTime) window, DateTime now) {
    final total = window.$2.difference(window.$1).inSeconds;
    final done = now.difference(window.$1).inSeconds;
    final value = total <= 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final crossDay = window.$2.day != window.$1.day;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 8.h,
            child: Stack(
              children: [
                Container(color: const Color(0xFFEEF1F6)),
                FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF12A579), Color(0xFF4CC38A)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        4.verticalSpace,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_hm(window.$1, '.'),
                style: TextStyle(fontSize: 11.5.sp, color: _muted)),
            Text(
              '${_hm(window.$2, '.')}${crossDay ? ' besok' : ''}',
              style: TextStyle(fontSize: 11.5.sp, color: _muted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _teamRow(ShiftCardStatus s) {
    final shown = teamNames.take(3).toList();
    final extra = teamNames.length - shown.length;
    final firstNames = teamNames.map(_firstName).toList();
    final String detail;
    if (isPengawas && totalCount != null) {
      detail = '${presentCount ?? 0} dari $totalCount hadir';
    } else if (firstNames.length > 3) {
      detail =
          '${firstNames.take(3).join(', ')}, ${firstNames.length - 3} lainnya';
    } else {
      detail = firstNames.join(', ');
    }
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTeamTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                children: [
                  if (shown.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(right: 10.w),
                      child: SizedBox(
                        height: 34.r,
                        width: 34.r +
                            26.r * (shown.length - 1 + (extra > 0 ? 1 : 0)),
                        child: Stack(
                          children: [
                            for (var i = 0; i < shown.length; i++)
                              Positioned(
                                left: 26.r * i,
                                child: _avatar(
                                    _initials(shown[i]),
                                    _avatarColors[i % _avatarColors.length],
                                    Colors.white),
                              ),
                            if (extra > 0)
                              Positioned(
                                left: 26.r * shown.length,
                                child: _avatar(
                                    '+$extra', const Color(0xFFE1E6EF), _muted),
                              ),
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tim jaga',
                          style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w700,
                              color: _ink),
                        ),
                        Text(
                          detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12.5.sp, color: _muted, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (s == ShiftCardStatus.bertugas) _finishLink(),
        if (s != ShiftCardStatus.bertugas && onTrackLocation != null)
          _link('Lacak lokasi', onTrackLocation!),
      ],
    );
  }

  Widget _finishLink() => _link('Selesai', onFinish);

  Widget _link(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        constraints: BoxConstraints(minHeight: 44.h),
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
              fontSize: 13.sp, fontWeight: FontWeight.w800, color: _navy),
        ),
      ),
    );
  }

  Widget _avatar(String text, Color bg, Color fg) {
    return Container(
      width: 34.r,
      height: 34.r,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
            fontSize: 11.5.sp, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }

  Widget _startButton() {
    return SizedBox(
      height: 54.h,
      child: ElevatedButton.icon(
        onPressed: onStartWork,
        style: ElevatedButton.styleFrom(
          backgroundColor: _navy,
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        ),
        icon: Icon(Icons.photo_camera_outlined, size: 20.sp),
        label: Text(
          'Mulai Bekerja',
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  (DateTime, DateTime)? _shiftWindow() {
    final start = _parseTime(startTime);
    final end = _parseTime(endTime);
    if (start == null || end == null) return null;
    final base = _parseDateTime(shiftDate) ?? DateTime.now();
    final day = DateTime(base.year, base.month, base.day);
    final s = day.add(start);
    var e = day.add(end);
    if (!e.isAfter(s)) e = e.add(const Duration(days: 1));
    return (s, e);
  }

  static Duration? _parseTime(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parts = value.trim().split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return Duration(hours: h, minutes: m);
  }

  static DateTime? _parseDateTime(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(value.trim());
    return parsed?.isUtc == true ? parsed!.toLocal() : parsed;
  }

  static String _hm(DateTime d, String sep) =>
      '${d.hour.toString().padLeft(2, '0')}$sep${d.minute.toString().padLeft(2, '0')}';

  static String _duration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h == 0) return '$m m';
    return '$h j $m m';
  }

  static String _formatLongDate(DateTime d) =>
      '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

  static String _firstName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? name : parts.first;
  }

  static String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
