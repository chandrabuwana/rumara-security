import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../di/injection.dart';
import '../security/security_manager.dart';
import 'residence_branding.dart';

class ResidenceBrandingController {
  ResidenceBrandingController._();

  static final ResidenceBrandingController instance =
      ResidenceBrandingController._();

  static const String _prefKey = 'residence_branding';

  final ValueNotifier<ResidenceBranding> branding =
      ValueNotifier<ResidenceBranding>(ResidenceBranding.none);

  bool _refreshing = false;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefKey);
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw);
      if (map is! Map) return;
      var cached = ResidenceBranding.fromMap(map);
      final path = cached.logoColorPath;
      if (path != null && !File(path).existsSync()) {
        cached = cached.withLogoPath(null);
      }
      branding.value = cached;
    } catch (_) {
      branding.value = ResidenceBranding.none;
    }
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final token = await SecurityManager.readSecurely(AppConstants.tokenKey);
      if (token == null || token.trim().isEmpty) return;
      final dio = getIt<Dio>();
      final url = Uri.parse(dio.options.baseUrl)
          .replace(path: '/mobile/branding', query: null)
          .toString();
      final response = await dio.get(url);
      if (response.statusCode != 200) return;
      final body = response.data;
      if (body is! Map) return;
      final ok = body['Succeeded'] ?? body['succeeded'];
      if (ok != true) return;
      final data = body['Data'] ?? body['data'];
      final next = data is Map
          ? ResidenceBranding.fromMap(data)
          : ResidenceBranding.none;
      if (!next.enabled) {
        await clear();
        return;
      }
      final current = branding.value;
      final same = current.updatedAt == next.updatedAt &&
          current.residenceId == next.residenceId &&
          (current.logoColorPath?.isNotEmpty ?? false);
      if (same) return;
      final path = await _download(next);
      await _store(next.withLogoPath(path ?? _sameLogo(current, next)));
    } catch (_) {
      return;
    } finally {
      _refreshing = false;
    }
  }

  String? _sameLogo(ResidenceBranding current, ResidenceBranding next) =>
      current.logoColorUrl == next.logoColorUrl ? current.logoColorPath : null;

  Future<String?> _download(ResidenceBranding next) async {
    final url = next.logoColorUrl;
    if (url == null || !url.startsWith('http')) return null;
    try {
      final response = await Dio().get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (response.statusCode != 200 || bytes == null || bytes.isEmpty) {
        return null;
      }
      final dir = await _dir();
      final ext = next.logoIsSvg ? 'svg' : 'png';
      final file = File(
        '${dir.path}${Platform.pathSeparator}logo_${DateTime.now().millisecondsSinceEpoch}.$ext',
      );
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<Directory> _dir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}branding');
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _store(ResidenceBranding value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, jsonEncode(value.toMap()));
    await _cleanup(value.logoColorPath);
    branding.value = value;
  }

  Future<void> _cleanup(String? keep) async {
    try {
      final dir = await _dir();
      for (final entity in dir.listSync()) {
        if (entity is File && entity.path != keep) {
          await entity.delete();
        }
      }
    } catch (_) {
      return;
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKey);
    await _cleanup(null);
    branding.value = ResidenceBranding.none;
  }
}
