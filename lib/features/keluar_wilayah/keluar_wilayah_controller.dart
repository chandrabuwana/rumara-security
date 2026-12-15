import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/security/security_manager.dart';

dynamic _pick(Map map, String key) {
  if (map.containsKey(key)) return map[key];
  final pascal = key[0].toUpperCase() + key.substring(1);
  return map[pascal];
}

String? _str(Map map, String key) {
  final value = _pick(map, key);
  return value?.toString();
}

double _num(Map map, String key) {
  final value = _pick(map, key);
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

DateTime? _date(Map map, String key) {
  final value = _pick(map, key);
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

class KeluarWilayahEvent {
  const KeluarWilayahEvent({
    required this.id,
    required this.namaWilayah,
    required this.keluarAt,
    required this.kembaliAt,
    required this.durasiMenit,
    required this.jarakMeter,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.alasan,
    required this.alasanCatatan,
  });

  final String id;
  final String namaWilayah;
  final DateTime? keluarAt;
  final DateTime? kembaliAt;
  final int durasiMenit;
  final double jarakMeter;
  final double latitude;
  final double longitude;
  final String status;
  final String? alasan;
  final String? alasanCatatan;

  bool get hasReason => alasan != null && alasan!.trim().isNotEmpty;

  factory KeluarWilayahEvent.fromJson(Map map) => KeluarWilayahEvent(
        id: _str(map, 'id') ?? '',
        namaWilayah: _str(map, 'namaWilayah') ?? 'wilayah tugas',
        keluarAt: _date(map, 'keluarAt'),
        kembaliAt: _date(map, 'kembaliAt'),
        durasiMenit: _num(map, 'durasiMenit').round(),
        jarakMeter: _num(map, 'jarakMeter'),
        latitude: _num(map, 'latitude'),
        longitude: _num(map, 'longitude'),
        status: _str(map, 'status') ?? '',
        alasan: _str(map, 'alasan'),
        alasanCatatan: _str(map, 'alasanCatatan'),
      );
}

class KeluarWilayahReason {
  const KeluarWilayahReason({required this.kode, required this.nama});

  final String kode;
  final String nama;

  factory KeluarWilayahReason.fromJson(Map map) => KeluarWilayahReason(
        kode: _str(map, 'kode') ?? _str(map, 'nama') ?? '',
        nama: _str(map, 'nama') ?? '',
      );
}

class KeluarWilayahStatus {
  const KeluarWilayahStatus({
    this.diLuar = false,
    this.kejadian,
    this.baruKembali,
    this.namaWilayah,
    this.koordinat = const [],
    this.pilihanAlasan = const [],
  });

  final bool diLuar;
  final KeluarWilayahEvent? kejadian;
  final KeluarWilayahEvent? baruKembali;
  final String? namaWilayah;
  final List<List<double>> koordinat;
  final List<KeluarWilayahReason> pilihanAlasan;

  factory KeluarWilayahStatus.fromJson(Map map) {
    final kejadian = _pick(map, 'kejadian');
    final kembali = _pick(map, 'baruKembali');
    final coords = _pick(map, 'koordinat');
    final reasons = _pick(map, 'pilihanAlasan');
    return KeluarWilayahStatus(
      diLuar: _pick(map, 'diLuar') == true,
      kejadian: kejadian is Map ? KeluarWilayahEvent.fromJson(kejadian) : null,
      baruKembali: kembali is Map ? KeluarWilayahEvent.fromJson(kembali) : null,
      namaWilayah: _str(map, 'namaWilayah'),
      koordinat: coords is List
          ? coords
              .whereType<List>()
              .where((p) => p.length >= 2)
              .map((p) => [
                    (p[0] as num).toDouble(),
                    (p[1] as num).toDouble(),
                  ])
              .toList()
          : const [],
      pilihanAlasan: reasons is List
          ? reasons
              .whereType<Map>()
              .map(KeluarWilayahReason.fromJson)
              .where((r) => r.nama.isNotEmpty)
              .toList()
          : const [],
    );
  }
}

class KeluarWilayahController {
  KeluarWilayahController._();

  static final KeluarWilayahController instance = KeluarWilayahController._();

  final ValueNotifier<KeluarWilayahStatus> status =
      ValueNotifier(const KeluarWilayahStatus());
  final Set<String> _shownAlerts = {};
  final Set<String> _dismissedReturns = {};
  Timer? _timer;
  bool _loading = false;

  bool shouldAutoOpen(String id) => id.isNotEmpty && _shownAlerts.add(id);

  bool isReturnDismissed(String id) => _dismissedReturns.contains(id);

  void dismissReturn(String id) {
    _dismissedReturns.add(id);
    status.value = KeluarWilayahStatus(
      diLuar: status.value.diLuar,
      kejadian: status.value.kejadian,
      namaWilayah: status.value.namaWilayah,
      koordinat: status.value.koordinat,
      pilihanAlasan: status.value.pilihanAlasan,
    );
  }

  void start() {
    _timer ??= Timer.periodic(const Duration(seconds: 30), (_) => refresh());
    refresh();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<Options?> _options() async {
    final token = await SecurityManager.readSecurely(AppConstants.tokenKey);
    if (token == null || token.isEmpty) return null;
    return Options(headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    });
  }

  Map? _data(dynamic body) {
    if (body is! Map) return null;
    final data = body['Data'] ?? body['data'];
    return data is Map ? data : null;
  }

  String? _message(dynamic body) {
    if (body is! Map) return null;
    final message = body['Message'] ?? body['message'];
    return message?.toString();
  }

  bool _succeeded(dynamic body) {
    if (body is! Map) return false;
    final value = body['Succeeded'] ?? body['succeeded'];
    return value == true;
  }

  Future<void> refresh() async {
    if (_loading) return;
    _loading = true;
    try {
      final options = await _options();
      if (options == null) return;
      final response =
          await getIt<Dio>().get('/Wilayah/keluar-area/saya', options: options);
      final data = _data(response.data);
      if (_succeeded(response.data) && data != null) {
        status.value = KeluarWilayahStatus.fromJson(data);
      }
    } catch (e) {
      debugPrint('[KeluarWilayah] gagal memuat status: $e');
    } finally {
      _loading = false;
    }
  }

  Future<String?> sendReason(
      String eventId, String alasan, String? catatan) async {
    try {
      final options = await _options();
      if (options == null) return 'Silakan masuk ulang.';
      final response = await getIt<Dio>().post(
        '/Wilayah/keluar-area/$eventId/alasan',
        data: {'Alasan': alasan, 'Catatan': catatan},
        options: options,
      );
      if (!_succeeded(response.data)) {
        return _message(response.data) ?? 'Alasan gagal dikirim.';
      }
      await refresh();
      return null;
    } on DioException catch (e) {
      return _message(e.response?.data) ??
          'Alasan gagal dikirim. Periksa koneksi Anda.';
    } catch (_) {
      return 'Alasan gagal dikirim.';
    }
  }
}
