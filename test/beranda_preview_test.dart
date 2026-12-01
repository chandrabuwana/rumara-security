import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardify_app/features/home/presentation/bloc/home_state.dart';
import 'package:guardify_app/features/cctv_monitoring/data/cctv_monitoring_models.dart';
import 'package:guardify_app/features/home/presentation/widgets/custom_bottom_nav.dart';
import 'package:guardify_app/features/home/presentation/widgets/emergency_hold_button.dart';
import 'package:guardify_app/features/home/presentation/widgets/incoming_emergency_view.dart';
import 'package:guardify_app/features/home/presentation/widgets/home_news_section.dart';
import 'package:guardify_app/features/home/presentation/widgets/home_sections.dart';
import 'package:guardify_app/features/home/presentation/widgets/security_home_header.dart';
import 'package:guardify_app/features/home/presentation/widgets/security_shift_card.dart';
import 'package:guardify_app/features/news/domain/entities/news.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final f = File(p);
    if (f.existsSync()) {
      final bytes = f.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
  }
  await loader.load();
}

News _news(String id, String title, String category, int daysAgo) {
  final d = DateTime.now().subtract(Duration(days: daysAgo));
  return News(
    id: id,
    title: title,
    content: '',
    category: category,
    source: '',
    publishedAt: d,
    createdAt: d,
    updatedAt: d,
  );
}

final _sampleNews = [
  _news('1', 'Kerja bakti Minggu pagi di taman cluster', 'Pengumuman', 1),
  _news('2', 'Perbaikan pipa air Blok C, aliran berhenti 3 jam', 'Berita', 2),
  _news('3', 'Portal belakang ditutup pukul 22.00', 'Pengumuman', 3),
];

const _tasks = [
  TaskItem(
    id: 'a',
    title: 'Cek gerbang belakang',
    subtitle: 'Selesai 08:15',
    progress: 1,
    completedTasks: 0,
    totalTasks: 0,
    isCompleted: true,
  ),
  TaskItem(
    id: 'b',
    title: 'Patroli Blok C – D',
    subtitle: '10:30',
    progress: 0.4,
    completedTasks: 2,
    totalTasks: 5,
  ),
  TaskItem(
    id: 'c',
    title: 'Serah terima paket',
    subtitle: '14:00 · Pos 1',
    progress: 0,
    completedTasks: 0,
    totalTasks: 0,
  ),
];

Widget _screen({
  required AttendanceInfo info,
  String? checkin,
  required List<TaskItem> tasks,
  required List<News> news,
  double designHeight = 1924,
}) {
  final now = DateTime.now();
  final date = DateTime(now.year, now.month, now.day).toIso8601String();
  final onDuty = info.isCheckedIn && !info.isCheckedOut;
  return ScreenUtilInit(
    designSize: Size(375, designHeight),
    builder: (_, __) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto', useMaterial3: true),
      home: Scaffold(
        backgroundColor: const Color(0xFFF4F6FA),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SecurityHomeHeader(
                name: 'Jamil',
                placeText: 'Pos Gerbang Utama · Residence Satu',
                unreadCount: 3,
                onAvatarTap: () {},
                onBellTap: () {},
              ),
              Transform.translate(
                offset: Offset(0, -70.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SecurityShiftCard(
                      attendanceInfo: info,
                      isPengawas: false,
                      teamNames: const [
                        'Rudi Hartono',
                        'Agus Salim',
                        'Dedi Wijaya',
                        'Bambang',
                      ],
                      shiftName: 'Shift 24 jam',
                      shiftDate: date,
                      startTime: '07:00:00',
                      endTime: '07:00:00',
                      checkinTime: checkin,
                      onStartWork: () {},
                      onFinish: () {},
                    ),
                    18.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const HomeSectionTitle(title: 'Akses cepat'),
                          4.verticalSpace,
                          HomeQuickAccess(
                            locked: !onDuty,
                            onLockedTap: () {},
                            items: [
                              QuickAccessItem(
                                label: 'Scan QR Tamu',
                                icon: Icons.qr_code_scanner_rounded,
                                primary: true,
                                onTap: () {},
                              ),
                              QuickAccessItem(
                                label: 'Walk-In',
                                icon: Icons.person_add_alt_1_outlined,
                                iconBg: const Color(0xFFFFF1E2),
                                iconFg: HomePalette.orangeText,
                                onTap: () {},
                              ),
                              QuickAccessItem(
                                label: 'CCTV',
                                icon: Icons.videocam_outlined,
                                iconBg: const Color(0xFFFFE9EA),
                                iconFg: HomePalette.red,
                                onTap: () {},
                              ),
                            ],
                          ),
                          14.verticalSpace,
                          if (onDuty) ...[
                            VisitorSummaryTiles(
                              inside: 5,
                              expected: 12,
                              overstay: 1,
                              onTap: () {},
                            ),
                            14.verticalSpace,
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: TodayTaskCard(
                        tasks: tasks,
                        loading: false,
                        onTap: (_) {},
                      ),
                    ),
                    18.verticalSpace,
                    HomeNewsStrip(
                      items: news,
                      loading: false,
                      onSeeAll: () {},
                      onOpen: (_) {},
                    ),
                    18.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const HomeSectionTitle(title: 'Menu lainnya'),
                          4.verticalSpace,
                          HomeMenuGrid(
                            entries: [
                              HomeMenuEntry(
                                label: 'Kehadiran',
                                icon: Icons.assignment,
                                color: HomePalette.green,
                                onTap: () {},
                              ),
                              HomeMenuEntry(
                                label: 'Hasil Ujian',
                                icon: Icons.quiz,
                                color: HomePalette.purple,
                                onTap: () {},
                              ),
                              HomeMenuEntry(
                                label: 'Pengajuan Cuti',
                                icon: Icons.calendar_month,
                                color: HomePalette.orange,
                                onTap: () {},
                              ),
                              HomeMenuEntry(
                                label: 'Riwayat Darurat',
                                icon: Icons.history,
                                color: HomePalette.red,
                                onTap: () {},
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    40.verticalSpace,
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: CustomBottomNav(
          currentIndex: 0,
          onTap: (_) {},
          notificationCount: 3,
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    const win = r'C:\Windows\Fonts\';
    await _loadFont('Roboto', [
      '${win}segoeui.ttf',
      '${win}seguisb.ttf',
      '${win}segoeuib.ttf',
      '${win}seguibl.ttf',
    ]);
    await _loadFont('MaterialIcons', [
      r'C:\src\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
    ]);
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    Size size = const Size(1170, 6000),
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(key: const ValueKey('preview-root'), child: screen),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 300));
    }
    await expectLater(
      find.byKey(const ValueKey('preview-root')),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  final now = DateTime.now();
  final belum = AttendanceInfo(
    isCheckedIn: false,
    isCheckedOut: false,
    currentTime: '',
    shift: 'Shift 24 jam',
    position: 'Security',
    date: now,
    hasShift: true,
  );
  final tugas = AttendanceInfo(
    isCheckedIn: true,
    isCheckedOut: false,
    currentTime: '07:02',
    shift: 'Shift 24 jam',
    position: 'Security',
    date: now,
    hasShift: true,
  );
  final masuk = DateTime(now.year, now.month, now.day, 7, 2).toIso8601String();

  testWidgets('belum absen', (tester) async {
    await shot(
      tester,
      'beranda_belum_absen',
      _screen(info: belum, tasks: const [], news: _sampleNews),
    );
  });

  testWidgets('bertugas', (tester) async {
    await shot(
      tester,
      'beranda_bertugas',
      _screen(info: tugas, checkin: masuk, tasks: _tasks, news: _sampleNews),
    );
  });

  testWidgets('berita kosong', (tester) async {
    await shot(
      tester,
      'beranda_berita_kosong',
      _screen(info: tugas, checkin: masuk, tasks: _tasks, news: const []),
    );
  });

  testWidgets('tahan darurat', (tester) async {
    await shot(
      tester,
      'darurat_tahan',
      Stack(
        textDirection: TextDirection.ltr,
        children: [
          _screen(
            info: tugas,
            checkin: masuk,
            tasks: _tasks,
            news: _sampleNews,
            designHeight: 812,
          ),
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, __) => MaterialApp(
              debugShowCheckedModeBanner: false,
              color: Colors.transparent,
              theme: ThemeData(
                fontFamily: 'Roboto',
                scaffoldBackgroundColor: Colors.transparent,
              ),
              home: const EmergencyHoldOverlay(
                progress: AlwaysStoppedAnimation(0.6),
              ),
            ),
          ),
        ],
      ),
      size: const Size(1170, 2532),
    );
  });

  testWidgets('darurat masuk', (tester) async {
    final item = CctvEmergencyItem(
      code: 'EMG-20261130-001',
      cameraId: 'cam-1',
      cameraName: 'Jalan Blok D',
      location: 'Jalan Blok D',
      unitNumber: 'D-5/19',
      reporterName: 'Andi Pratama',
      reporterPhone: '0812',
      dispatchedAt: DateTime.now().subtract(const Duration(minutes: 1)),
      status: 'PENDING',
    );
    await shot(
      tester,
      'darurat_masuk',
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Roboto', useMaterial3: true),
          home: Scaffold(
            backgroundColor: const Color(0xFFF4F6FA),
            body: SingleChildScrollView(
              child: IncomingEmergencyView(
                item: item,
                busy: false,
                onAccept: () {},
                onResolve: () {},
                onCall: () {},
                onOpenLive: () {},
                cameraPreview: const SizedBox.shrink(),
              ),
            ),
            bottomNavigationBar: CustomBottomNav(
              currentIndex: 0,
              onTap: (_) {},
              notificationCount: 3,
            ),
          ),
        ),
      ),
      size: const Size(1170, 2532),
      settle: false,
    );
  });
}
