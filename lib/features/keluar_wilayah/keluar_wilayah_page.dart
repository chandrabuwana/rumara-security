import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'keluar_wilayah_controller.dart';

const _navy = Color(0xFF0B3D91);
const _ink = Color(0xFF0E1B33);
const _muted = Color(0xFF56627A);
const _red = Color(0xFFB4232A);
const _redSoft = Color(0xFFFFE9EA);
const _orangeSoft = Color(0xFFFFF1E2);
const _orangeText = Color(0xFF9A4A06);

String _hhmm(DateTime? value) {
  if (value == null) return '-';
  final local = value.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}.${local.minute.toString().padLeft(2, '0')}';
}

String _duration(int minutes) {
  if (minutes < 1) return '< 1 menit';
  if (minutes < 60) return '$minutes menit';
  return '${minutes ~/ 60} jam ${minutes % 60} menit';
}

class KeluarWilayahPage extends StatelessWidget {
  const KeluarWilayahPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const KeluarWilayahPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<KeluarWilayahStatus>(
      valueListenable: KeluarWilayahController.instance.status,
      builder: (context, status, _) {
        final event = status.kejadian;
        if (!status.diLuar || event == null) {
          return _BackInside(status: status);
        }
        return Scaffold(
          backgroundColor: const Color(0xFFF4F6FA),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(
                          event: event,
                          wilayah: status.namaWilayah ?? event.namaWilayah),
                      Transform.translate(
                        offset: Offset(0, -48.h),
                        child: _DetailCard(status: status, event: event),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 54.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _navy,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r)),
                            textStyle: TextStyle(
                                fontSize: 16.sp, fontWeight: FontWeight.w800),
                          ),
                          onPressed: status.pilihanAlasan.isEmpty
                              ? null
                              : () => showReasonSheet(
                                  context, event, status.pilihanAlasan),
                          child: Text(event.hasReason
                              ? 'Ubah alasan'
                              : 'Kirim alasan ke admin'),
                        ),
                      ),
                      6.verticalSpace,
                      TextButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(
                          'Tutup',
                          style: TextStyle(
                              color: _muted,
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.event, required this.wilayah});

  final KeluarWilayahEvent event;
  final String wilayah;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7A1218), _red, Color(0xFFE5484D)],
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          22.w, MediaQuery.of(context).padding.top + 18.h, 22.w, 70.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 9.w,
                height: 9.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC83D),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFFFFC83D).withValues(alpha: 0.35),
                        spreadRadius: 4)
                  ],
                ),
              ),
              10.horizontalSpace,
              Text(
                'PERINGATAN WILAYAH · ${_hhmm(event.keluarAt)}',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6),
              ),
            ],
          ),
          10.verticalSpace,
          Text(
            'Anda di luar wilayah tugas',
            style: TextStyle(
                color: Colors.white,
                fontSize: 26.sp,
                fontWeight: FontWeight.w800,
                height: 1.2),
          ),
          8.verticalSpace,
          Text.rich(
            TextSpan(
              text: 'Wilayah shift Anda: ',
              children: [
                TextSpan(
                    text: wilayah,
                    style: const TextStyle(fontWeight: FontWeight.w800))
              ],
            ),
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92), fontSize: 15.sp),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.status, required this.event});

  final KeluarWilayahStatus status;
  final KeluarWilayahEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF072A63).withValues(alpha: 0.14),
              blurRadius: 30,
              offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                  child: _Stat(
                      label: 'Jarak dari batas',
                      value: '± ${event.jarakMeter.round()} m',
                      bg: _redSoft,
                      fg: _red)),
              10.horizontalSpace,
              Expanded(
                  child: _Stat(
                      label: 'Di luar sejak',
                      value: _duration(event.durasiMenit),
                      bg: _orangeSoft,
                      fg: _orangeText)),
            ],
          ),
          14.verticalSpace,
          if (status.koordinat.length >= 3)
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Container(
                height: 190.h,
                color: const Color(0xFFEEF3EA),
                child: CustomPaint(
                  painter: _AreaPainter(
                    ring: status.koordinat,
                    point: [event.latitude, event.longitude],
                    label: status.namaWilayah ?? event.namaWilayah,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          if (status.koordinat.length >= 3) 14.verticalSpace,
          if (event.hasReason)
            Container(
              padding: EdgeInsets.all(12.w),
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                  color: const Color(0xFFE2F6EF),
                  borderRadius: BorderRadius.circular(14.r)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_outline,
                      color: const Color(0xFF11795A), size: 20.sp),
                  10.horizontalSpace,
                  Expanded(
                    child: Text(
                      'Alasan terkirim: ${event.alasan}${(event.alasanCatatan ?? '').isNotEmpty ? ' – ${event.alasanCatatan}' : ''}',
                      style: TextStyle(
                          color: const Color(0xFF11795A),
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: _muted, size: 18.sp),
              10.horizontalSpace,
              Expanded(
                child: Text(
                  'Admin cluster dan admin residence sudah diberi tahu. Peringatan hilang otomatis saat Anda kembali ke wilayah.',
                  style: TextStyle(color: _muted, fontSize: 13.5.sp),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.label,
      required this.value,
      required this.bg,
      required this.fg});

  final String label;
  final String value;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: fg, fontSize: 12.sp, fontWeight: FontWeight.w700)),
          2.verticalSpace,
          Text(value,
              style: TextStyle(
                  color: fg, fontSize: 20.sp, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _AreaPainter extends CustomPainter {
  _AreaPainter({required this.ring, required this.point, required this.label});

  final List<List<double>> ring;
  final List<double> point;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final all = [...ring, point];
    final minLat = all.map((p) => p[0]).reduce(math.min);
    final maxLat = all.map((p) => p[0]).reduce(math.max);
    final minLng = all.map((p) => p[1]).reduce(math.min);
    final maxLng = all.map((p) => p[1]).reduce(math.max);
    final kx = math.cos(((minLat + maxLat) / 2) * math.pi / 180);
    final spanX = math.max((maxLng - minLng) * kx, 1e-6);
    final spanY = math.max(maxLat - minLat, 1e-6);
    const pad = 28.0;
    final scale = math.min(
        (size.width - pad * 2) / spanX, (size.height - pad * 2) / spanY);
    final offX = (size.width - spanX * scale) / 2;
    final offY = (size.height - spanY * scale) / 2;
    Offset project(List<double> p) => Offset(
          offX + (p[1] - minLng) * kx * scale,
          offY + (maxLat - p[0]) * scale,
        );

    final path = Path()..addPolygon(ring.map(project).toList(), true);
    canvas.drawPath(
        path, Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.22));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    final me = project(point);
    var nearest = project(ring.first);
    for (final p in ring) {
      final o = project(p);
      if ((o - me).distance < (nearest - me).distance) nearest = o;
    }
    final dash = Paint()
      ..color = _red
      ..strokeWidth = 2;
    final total = (nearest - me).distance;
    if (total > 0) {
      final dir = (nearest - me) / total;
      for (double d = 0; d < total; d += 9) {
        canvas.drawLine(me + dir * d, me + dir * math.min(d + 5, total), dash);
      }
    }
    canvas.drawCircle(me, 14,
        Paint()..color = const Color(0xFFE5484D).withValues(alpha: 0.22));
    canvas.drawCircle(me, 9, Paint()..color = Colors.white);
    canvas.drawCircle(me, 6.5, Paint()..color = const Color(0xFFE5484D));

    final center =
        ring.map(project).fold<Offset>(Offset.zero, (a, b) => a + b) /
            ring.length.toDouble();
    final tp = TextPainter(
      text: TextSpan(
          text: label,
          style: const TextStyle(
              color: Color(0xFF7C4A03),
              fontSize: 12,
              fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: size.width * 0.6);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));

    final meLabel = TextPainter(
      text: const TextSpan(
          text: 'Anda',
          style: TextStyle(
              color: _red, fontSize: 12, fontWeight: FontWeight.w800)),
      textDirection: TextDirection.ltr,
    )..layout();
    final labelX = (me.dx + 14 + meLabel.width > size.width)
        ? me.dx - 14 - meLabel.width
        : me.dx + 14;
    meLabel.paint(canvas, Offset(labelX, me.dy - 18));
  }

  @override
  bool shouldRepaint(covariant _AreaPainter old) =>
      old.ring != ring || old.point != point || old.label != label;
}

class _BackInside extends StatelessWidget {
  const _BackInside({required this.status});

  final KeluarWilayahStatus status;

  @override
  Widget build(BuildContext context) {
    final back = status.baruKembali;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: _ink,
          elevation: 0,
          title: const Text('Wilayah tugas')),
      body: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: const BoxDecoration(
                  color: Color(0xFFE2F6EF), shape: BoxShape.circle),
              child: Icon(Icons.check_rounded,
                  color: const Color(0xFF11795A), size: 40.sp),
            ),
            16.verticalSpace,
            Text(
              'Anda berada di wilayah tugas',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: _ink, fontSize: 20.sp, fontWeight: FontWeight.w800),
            ),
            8.verticalSpace,
            Text(
              back == null
                  ? 'Tidak ada peringatan keluar wilayah saat ini.'
                  : 'Kembali ke ${back.namaWilayah} pukul ${_hhmm(back.kembaliAt)} setelah ${_duration(back.durasiMenit)} di luar wilayah.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 14.sp),
            ),
            24.verticalSpace,
            OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Kembali ke beranda'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showReasonSheet(BuildContext context, KeluarWilayahEvent event,
    List<KeluarWilayahReason> reasons) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
    builder: (_) => _ReasonSheet(event: event, reasons: reasons),
  );
}

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet({required this.event, required this.reasons});

  final KeluarWilayahEvent event;
  final List<KeluarWilayahReason> reasons;

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  late String? _selected = widget.reasons
      .where((r) => r.nama == widget.event.alasan)
      .map((r) => r.kode)
      .firstOrNull;
  late final TextEditingController _note =
      TextEditingController(text: widget.event.alasanCatatan ?? '');
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final selected = _selected;
    if (selected == null) {
      setState(() => _error = 'Pilih alasan terlebih dahulu.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    final error = await KeluarWilayahController.instance
        .sendReason(widget.event.id, selected, _note.text.trim());
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _sending = false;
        _error = error;
      });
      return;
    }
    navigator.pop();
    messenger?.showSnackBar(
      const SnackBar(content: Text('Alasan terkirim ke admin.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                      color: const Color(0xFFE1E6EF),
                      borderRadius: BorderRadius.circular(4.r)),
                ),
              ),
              14.verticalSpace,
              Text('Kirim alasan ke admin',
                  style: TextStyle(
                      color: _ink,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800)),
              4.verticalSpace,
              Text(
                'Pilih alasan Anda berada di luar ${widget.event.namaWilayah}.',
                style: TextStyle(color: _muted, fontSize: 13.5.sp),
              ),
              12.verticalSpace,
              ...widget.reasons.map(
                (r) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14.r),
                    onTap: _sending
                        ? null
                        : () => setState(() => _selected = r.kode),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: _selected == r.kode
                            ? const Color(0xFFF5F9FF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: _selected == r.kode
                              ? _navy
                              : const Color(0xFFE1E6EF),
                          width: _selected == r.kode ? 2 : 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _selected == r.kode
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: _selected == r.kode ? _navy : _muted,
                            size: 22.sp,
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: Text(r.nama,
                                style: TextStyle(
                                    color: _ink,
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              6.verticalSpace,
              TextField(
                controller: _note,
                maxLength: 300,
                maxLines: 2,
                enabled: !_sending,
                decoration: InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r)),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Text(_error!,
                      style: TextStyle(
                          color: _red,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700)),
                ),
              SizedBox(
                height: 52.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r)),
                    textStyle: TextStyle(
                        fontSize: 15.5.sp, fontWeight: FontWeight.w800),
                  ),
                  onPressed: _sending ? null : _submit,
                  child: _sending
                      ? SizedBox(
                          width: 22.w,
                          height: 22.w,
                          child: const CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.white))
                      : const Text('Kirim'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
