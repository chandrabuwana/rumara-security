import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardify_app/core/branding/residence_brand_widgets.dart';
import 'package:guardify_app/core/branding/residence_branding.dart';
import 'package:guardify_app/core/design/palettes.dart';
import 'package:guardify_app/core/design/theme_controller.dart';
import 'package:guardify_app/features/home/presentation/widgets/security_home_header.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var any = false;
  for (final p in paths) {
    final f = File(p);
    if (f.existsSync()) {
      final bytes = f.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      any = true;
    }
  }
  if (any) await loader.load();
}

const _logoSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="18" fill="#1F7A4D"/><path d="M14 34 L32 18 L50 34" fill="none" stroke="#F4D06F" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/><path d="M20 32 V47 H44 V32" fill="none" stroke="#fff" stroke-width="4" stroke-linejoin="round"/><path d="M32 47 C32 39 36 35 41 34 C41 41 37 45 32 47 Z" fill="#9BE3B4"/><path d="M32 47 C32 41 28 38 24 37 C24 42 27 46 32 47 Z" fill="#CFF3DB"/></svg>';

ResidenceBranding _griya(String logoPath) => ResidenceBranding(
      enabled: true,
      displayName: 'Griya Asri',
      displaySuffixLabel: 'Residence',
      fullName: 'Griya Asri Residence',
      logoColorType: 'svg',
      logoColorPath: logoPath,
    );

Widget _app(Widget home) => ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Roboto', useMaterial3: true),
        home: home,
      ),
    );

void main() {
  late String logoPath;

  setUpAll(() async {
    const win = r'C:\Windows\Fonts\';
    await _loadFont('Roboto', [
      '${win}segoeui.ttf',
      '${win}seguisb.ttf',
      '${win}segoeuib.ttf',
      '${win}seguibl.ttf',
    ]);
    await _loadFont('serif', ['${win}georgiab.ttf', '${win}georgia.ttf']);
    await _loadFont('sans-serif', ['${win}seguisb.ttf']);
    await _loadFont('MaterialIcons', [
      r'C:\src\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
    ]);
    ThemeController.instance.palette.value = Palettes.rumara;
    final dir = Directory.systemTemp.createTempSync('cobranding_security');
    logoPath = '${dir.path}${Platform.pathSeparator}logo.svg';
    File(logoPath).writeAsStringSync(_logoSvg);
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    Size size = const Size(1125, 2436),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(key: const ValueKey('preview-root'), child: screen),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(
      find.byKey(const ValueKey('preview-root')),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('security pembuka co-branding', (tester) async {
    await shot(
      tester,
      'security_pembuka_cobranding',
      _app(CoSecuritySplash(branding: _griya(logoPath))),
    );
  });

  testWidgets('security masuk dan beranda co-branding', (tester) async {
    await shot(
      tester,
      'security_masuk_beranda_cobranding',
      _app(
        Scaffold(
          backgroundColor: const Color(0xFFF4F6FA),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SecurityHomeHeader(
                name: 'Jamil',
                placeText: 'Pos Gerbang Utama',
                unreadCount: 3,
                onAvatarTap: () {},
                onBellTap: () {},
                branding: _griya(logoPath),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: CoLoginBrandCard(branding: _griya(logoPath)),
              ),
              const Center(child: PoweredByRumara()),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Griya Asri Residence · Ditenagai RUMARA',
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  });
}
