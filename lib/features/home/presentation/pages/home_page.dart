import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:async';
import 'package:collection/collection.dart';
import '../widgets/menu_grid.dart';
import '../widgets/home_news_section.dart';
import '../widgets/security_home_header.dart';
import '../widgets/security_shift_card.dart';
import '../widgets/home_sections.dart';
import '../widgets/incoming_emergency_view.dart';
import '../../../cctv_monitoring/data/cctv_monitoring_models.dart';
import '../../../cctv_monitoring/data/cctv_monitoring_repository.dart';
import '../../../cctv_monitoring/presentation/pages/cctv_live_page.dart';
import '../../../cctv_monitoring/presentation/widgets/cctv_player.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';
import '../../../visitor_gate/data/visitor_gate_models.dart';
import '../../../visitor_gate/data/visitor_gate_repository.dart';
import '../../../visitor_gate/presentation/widgets/gate_widgets.dart';
import 'employee_location_tracking_page.dart';
import 'tim_jaga_detail_page.dart';
import '../widgets/custom_bottom_nav.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/live_location_tracker.dart';
import '../../../../core/design/colors.dart';
import '../../../attendance/presentation/pages/check_in_page.dart';
import '../../../attendance/presentation/pages/check_out_page.dart';
import '../../../attendance/presentation/pages/attendance_rekap_screen.dart';
import '../../../bmi/presentation/pages/bmi_navigation_page.dart';
import '../../../panic_button/presentation/pages/panic_verification_page.dart';
import '../../../panic_button/presentation/pages/panic_button_history_page.dart';
import '../../../panic_button/presentation/bloc/panic_button_bloc.dart';
import '../../../../core/branding/residence_branding.dart';
import '../../../../core/branding/residence_branding_controller.dart';
import '../../../company_regulations/presentation/pages/company_regulations_page.dart';
import '../../../company_regulations/presentation/bloc/document_bloc.dart';
import '../../../patrol/presentation/pages/patrol_detail_page.dart';
import '../../../patrol/presentation/pages/home_patrol_page.dart';
import '../../../patrol/domain/entities/patrol_route.dart';
import '../../../profile/presentation/pages/profile_screen.dart';
import '../../../test_result/presentation/pages/test_result_page.dart';
import '../../../chat/presentation/pages/chat_list_page.dart';
import '../../../chat/presentation/pages/chat_conversation_page.dart';
import '../../../chat/presentation/bloc/chat_bloc.dart';
import '../../../chat/presentation/bloc/chat_event.dart';
import '../../../chat/domain/entities/chat.dart';
import '../../../news/presentation/pages/news_list_page.dart';
import '../../../news/presentation/bloc/news_bloc.dart';
import '../../../personnel/presentation/pages/personnel_list_page.dart';
import '../../../visitor_gate/data/gate_access_service.dart';
import '../../../visitor_gate/presentation/pages/visitor_home_page.dart';
import '../../../cctv_monitoring/presentation/pages/cctv_monitoring_page.dart';
import '../../../info_create/presentation/pages/info_create_page.dart';
import '../../../tugas_lanjutan/presentation/pages/tugas_lanjutan_page.dart';
import '../../../tugas_lanjutan/presentation/bloc/tugas_lanjutan_bloc.dart';
import '../../../notification/presentation/pages/notification_list_page.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/security/security_manager.dart';
import '../../../../core/services/location_service.dart';
import '../../../shift/data/datasources/shift_remote_data_source.dart';
import '../../../schedule/data/datasources/schedule_remote_data_source.dart';
import '../../../schedule/domain/repositories/schedule_repository.dart';
import '../../../keluar_wilayah/keluar_wilayah_banner.dart';
import '../../../keluar_wilayah/keluar_wilayah_controller.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late HomeBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = getIt<HomeBloc>();
    _bloc.add(const HomeInitialEvent());
    LiveLocationTracker.instance.resume();
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: const _HomePageView(),
    );
  }
}

class _HomePageView extends StatefulWidget {
  const _HomePageView();

  @override
  State<_HomePageView> createState() => __HomePageViewState();
}

class __HomePageViewState extends State<_HomePageView> {
  Timer? _timer;
  Timer? _emergencyTimer;
  int _unreadCount = 0;
  CctvEmergencyItem? _emergency;
  bool _emergencyBusy = false;
  final Set<String> _alertedEmergencies = <String>{};
  int _refreshTick = 0;
  VisitorSummary? _visitorSummary;
  Future<Map<String, String>>? _cachedAreaMapFuture;
  Map<String, String>? _cachedAreaMap;
  GateAccess _gateAccess = const GateAccess();

  Future<void> _loadGateAccess() async {
    try {
      final access = await GateAccessService(getIt<Dio>()).load();
      if (mounted) setState(() => _gateAccess = access);
      await Future.wait([_loadVisitorSummary(), _loadEmergency()]);
    } catch (_) {
      return;
    }
  }

  Future<void> _loadVisitorSummary() async {
    if (!_gateAccess.visitorView) return;
    try {
      final summary = await VisitorGateRepository(getIt<Dio>()).summary();
      if (mounted) setState(() => _visitorSummary = summary);
    } catch (_) {
      return;
    }
  }

  bool _isOnDuty(HomeLoaded state) {
    if (state.userRole == UserRole.pengawas) return true;
    return state.attendanceInfo.isCheckedIn && !state.attendanceInfo.isCheckedOut;
  }

  List<Widget> _topSections(BuildContext context, HomeLoaded state) {
    final onDuty = _isOnDuty(state);
    final items = <QuickAccessItem>[
      if (_gateAccess.visitorView)
        QuickAccessItem(
          label: 'Scan QR Tamu',
          icon: Icons.qr_code_scanner_rounded,
          primary: true,
          onTap: () => _openVisitor(startAction: VisitorFlowAction.scan),
        ),
      if (_gateAccess.visitorCreate)
        QuickAccessItem(
          label: 'Walk-In',
          icon: Icons.person_add_alt_1_outlined,
          iconBg: const Color(0xFFFFF1E2),
          iconFg: HomePalette.orangeText,
          onTap: () => _openVisitor(startAction: VisitorFlowAction.walkIn),
        ),
      if (_gateAccess.cctvView)
        QuickAccessItem(
          label: 'CCTV',
          icon: Icons.videocam_outlined,
          iconBg: const Color(0xFFFFE9EA),
          iconFg: HomePalette.red,
          onTap: () => CctvMonitoringPage.open(context, _gateAccess),
        ),
    ];
    final summary = _visitorSummary;
    return [
      if (items.isNotEmpty) ...[
        const HomeSectionTitle(title: 'Akses cepat'),
        4.verticalSpace,
        HomeQuickAccess(
          items: items,
          locked: !onDuty,
          onLockedTap: () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('🔒 ${HomeQuickAccess.lockedMessage}')),
              );
          },
        ),
        14.verticalSpace,
      ],
      if (onDuty && _gateAccess.visitorView && summary != null) ...[
        VisitorSummaryTiles(
          inside: summary.inside,
          expected: summary.expected,
          overstay: summary.overstay,
          onTap: () => _openVisitor(),
        ),
        14.verticalSpace,
      ],
    ];
  }

  Future<void> _openVisitor({String? startAction}) async {
    await VisitorHomePage.open(context, _gateAccess, startAction: startAction);
    await _loadVisitorSummary();
  }

  static const Map<String, Color> _menuColors = {
    'attendance_recap': HomePalette.green,
    'test_result': HomePalette.purple,
    'leave_request': HomePalette.orange,
    'emergency_history': HomePalette.red,
    'personnel_list': HomePalette.blue,
    'activity_report': Color(0xFF0EA5B7),
    'info_create': HomePalette.navy,
  };

  static const Map<String, String> _menuLabels = {
    'attendance_recap': 'Kehadiran',
    'emergency_history': 'Riwayat Darurat',
  };

  List<HomeMenuEntry> _menuEntries(UserRole role) {
    return _buildMenuItems(role)
        .where((m) => m.id != 'visitor' && m.id != 'cctv')
        .map(
          (m) => HomeMenuEntry(
            label: _menuLabels[m.id] ?? m.title,
            icon: m.icon,
            color: _menuColors[m.id] ?? HomePalette.navy,
            onTap: m.onTap,
          ),
        )
        .toList();
  }

  List<MenuItem> _gateMenuItems() {
    return [
      if (_gateAccess.visitorView)
        MenuItem(
          id: 'visitor',
          title: 'Visitor',
          icon: Icons.qr_code_scanner,
          onTap: () => VisitorHomePage.open(context, _gateAccess),
        ),
      if (_gateAccess.cctvView)
        MenuItem(
          id: 'cctv',
          title: 'CCTV',
          icon: Icons.videocam_outlined,
          onTap: () => CctvMonitoringPage.open(context, _gateAccess),
        ),
      if (_gateAccess.newsCreate)
        MenuItem(
          id: 'info_create',
          title: 'Buat Informasi',
          icon: Icons.campaign_outlined,
          onTap: () => InfoCreatePage.open(context),
        ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadGateAccess();
    _loadUnreadCount();
    unawaited(ResidenceBrandingController.instance.refresh());
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) setState(() {});
    });
    _emergencyTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _loadEmergency();
    });
  }

  CctvMonitoringRepository get _cctvRepository =>
      CctvMonitoringRepository(getIt<Dio>());

  Future<void> _loadEmergency() async {
    if (!_gateAccess.cctvView) {
      if (_emergency != null && mounted) setState(() => _emergency = null);
      return;
    }
    try {
      final now = DateTime.now();
      final items = (await _cctvRepository.activeEmergencies())
          .where((e) =>
              e.dispatchedAt == null ||
              now.difference(e.dispatchedAt!.toLocal()) < const Duration(hours: 12))
          .toList()
        ..sort((a, b) => (a.isAccepted ? 1 : 0).compareTo(b.isAccepted ? 1 : 0));
      final next = items.isEmpty ? null : items.first;
      if (!mounted) return;
      if (next != null && !next.isAccepted && _alertedEmergencies.add(next.code)) {
        unawaited(_alertEmergency());
      }
      setState(() => _emergency = next);
    } catch (_) {
      return;
    }
  }

  Future<void> _alertEmergency() async {
    try {
      await SystemSound.play(SystemSoundType.alert);
      await Vibration.vibrate(pattern: const [0, 600, 300, 600, 300, 600]);
    } catch (_) {
      await HapticFeedback.heavyImpact();
    }
  }

  Future<void> _acceptEmergency(CctvEmergencyItem item) async {
    setState(() => _emergencyBusy = true);
    try {
      final userId = await SecurityManager.readSecurely(AppConstants.userIdKey) ?? '';
      await _cctvRepository.acceptEmergency(item.code, userId);
      await _loadEmergency();
    } catch (e) {
      _toast(e.toString());
    } finally {
      if (mounted) setState(() => _emergencyBusy = false);
    }
  }

  Future<void> _resolveEmergency(CctvEmergencyItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tandai selesai ditangani?'),
        content: const Text('Panggilan darurat ini akan ditutup untuk semua petugas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _emergencyBusy = true);
    try {
      await _cctvRepository.resolveEmergency(item.code);
      _toast('Panggilan darurat ditandai selesai.');
      await _loadEmergency();
    } catch (e) {
      _toast(e.toString());
    } finally {
      if (mounted) setState(() => _emergencyBusy = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  CctvCameraItem? _emergencyCamera(CctvEmergencyItem item) {
    final id = (item.cameraId ?? '').trim();
    if (id.isEmpty) return null;
    return CctvCameraItem(
      id: id,
      name: item.cameraName ?? 'Kamera',
      location: item.location,
      thumbnailUrl: item.thumbnailUrl,
      capLive: true,
    );
  }

  Widget _emergencyView(BuildContext context) {
    final item = _emergency!;
    final camera = _emergencyCamera(item);
    final repository = _cctvRepository;
    final phone = (item.reporterPhone ?? '').trim();
    return IncomingEmergencyView(
      key: ValueKey(item.code),
      item: item,
      busy: _emergencyBusy,
      onAccept: () => _acceptEmergency(item),
      onResolve: () => _resolveEmergency(item),
      onCall: phone.isEmpty
          ? null
          : () => launchUrl(Uri(scheme: 'tel', path: phone)),
      cameraPreview: camera == null
          ? null
          : CctvPlayer(
              repository: repository,
              camera: camera,
              sd: true,
              muted: true,
              compact: true,
            ),
      onOpenLive: camera == null
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CctvLivePage(
                    repository: repository,
                    camera: camera,
                    emergency: item,
                    canHandle: _gateAccess.cctvUpdate,
                  ),
                ),
              ).then((_) => _loadEmergency()),
    );
  }

  Future<void> _loadUnreadCount() async {
    try {
      final response = await getIt<Dio>().post(
        '/Notification/list',
        data: {
          'Filter': [
            {'Field': 'isopen', 'Search': 'false'},
          ],
          'Start': 1,
          'Length': 1,
        },
      );
      final data = response.data;
      final count = data is Map ? (data['Count'] as num?)?.toInt() ?? 0 : 0;
      if (mounted) setState(() => _unreadCount = count);
    } catch (_) {
      return;
    }
  }

  Future<void> _refreshHome(BuildContext context) async {
    final bloc = context.read<HomeBloc>();
    final next = bloc.stream.firstWhere((s) => s is HomeLoaded || s is HomeError);
    bloc.add(const HomeInitialEvent());
    setState(() => _refreshTick++);
    _loadGateAccess();
    unawaited(ResidenceBrandingController.instance.refresh());
    unawaited(KeluarWilayahController.instance.refresh());
    await Future.wait([
      _loadUnreadCount(),
      next.timeout(const Duration(seconds: 20), onTimeout: () => bloc.state),
    ]);
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationListPage()),
    ).then((_) => _loadUnreadCount());
  }

  Future<void> _confirmFinishShift(BuildContext context, HomeLoaded state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Akhiri shift?'),
        content: const Text('Anda akan absen pulang dengan foto wajah dan lokasi pos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Akhiri shift'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await _startCheckOutFlow(context, state);
    }
  }

  List<String> _teamNames(HomeLoaded state) {
    if (state.userRole == UserRole.pengawas) {
      return state.shiftNow?.listPersonel.map((p) => p.fullname).where((n) => n.trim().isNotEmpty).toList() ?? const [];
    }
    return state.currentShift?.listPersonel.map((p) => p.fullname).where((n) => n.trim().isNotEmpty).toList() ?? const [];
  }

  String? _placeText(HomeLoaded state) {
    final parts = [
      state.currentShift?.location,
      state.currentShift?.residenceName,
    ].whereType<String>().map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(' · ');
  }

  void _showTeamSheet(BuildContext context, HomeLoaded state) {
    if (state.userRole == UserRole.pengawas) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const TimJagaDetailPage()),
      );
      return;
    }
    final names = _teamNames(state);
    final location = state.currentShift?.location;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tim jaga',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
              ),
              8.verticalSpace,
              for (final name in names)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFEAF3FF),
                    child: Text(
                      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
                      style: const TextStyle(color: Color(0xFF0B3D91), fontWeight: FontWeight.w800),
                    ),
                  ),
                  title: Text(name, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700)),
                  subtitle: location == null || location.trim().isEmpty ? null : Text(location),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _emergencyTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeBloc, HomeState>(
      listener: (context, state) {
        if (state is HomeLoaded) {
          // Handle navigation
          if (state.navigationRoute != null &&
              state.navigationRoute!.isNotEmpty) {
            switch (state.navigationRoute) {
              case '/attendance':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CheckInPage(
                      userId: state.navigationArguments?['userId'] ?? '1',
                      namaPersonil:
                          state.navigationArguments?['userName'] ?? 'User',
                      prefillCurrentLocation: state
                          .navigationArguments?['currentLocation'] as String?,
                      prefillRouteName:
                          state.navigationArguments?['routeName'] as String?,
                      prefillLocation:
                          state.navigationArguments?['locationName'] as String?,
                      prefillShiftDetailId: state
                          .navigationArguments?['shiftDetailId'] as String?,
                    ),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/attendance-recap':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AttendanceRekapScreen(),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/bmi':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BMINavigationPage(),
                    settings: RouteSettings(
                      arguments: {
                        'userId': state.navigationArguments?['userId'] ?? '2',
                        'userRole':
                            state.navigationArguments?['userRole'] ?? 'danton',
                      },
                    ),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                // Clear navigation route after navigation
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/panic-verification':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => getIt<PanicButtonBloc>(),
                      child: const PanicVerificationPage(),
                    ),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/regulations':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => getIt<DocumentBloc>(),
                      child: const CompanyRegulationsPage(),
                    ),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/patrol':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HomePatrolPage(),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/cuti':
                Navigator.pushNamed(context, '/cuti').then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/laporan-kegiatan':
                Navigator.pushNamed(
                  context,
                  '/laporan-kegiatan',
                  arguments: {
                    'userId': state.navigationArguments?['userId'] ?? 'user_1',
                    'userRole':
                        state.navigationArguments?['userRole'] ?? 'anggota',
                  },
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/test-result':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TestResultPage(
                      userId: state.navigationArguments?[
                          'userId'], // Null jika tidak ada, akan dibaca dari secure storage
                      userRole:
                          state.navigationArguments?['userRole'] as UserRole? ??
                              UserRole.anggota,
                    ),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/chat':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => getIt<ChatBloc>(),
                      child: const ChatListPage(),
                    ),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                // Clear navigation route after navigation
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/news':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => getIt<NewsBloc>(),
                      child: const NewsListPage(),
                    ),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                // Clear navigation route after navigation
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/schedule':
                // Navigate to Schedule feature via named route
                Navigator.pushNamed(context, '/schedule').then((_) {
                  // After returning from schedule, reset bottom nav to home
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                // Clear navigation route after navigation
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/emergency-history':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => getIt<PanicButtonBloc>(),
                      child: const PanicButtonHistoryPage(),
                    ),
                  ),
                ).then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/notification':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationListPage(),
                  ),
                ).then((_) {
                  _loadUnreadCount();
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              case '/incident-report':
              case '/laporan-kejadian':
                Navigator.pushNamed(context, '/laporan-kejadian').then((_) {
                  context
                      .read<HomeBloc>()
                      .add(const BottomNavigationTappedEvent(0));
                });
                context.read<HomeBloc>().add(const ClearNavigationEvent());
                break;
              default:
                // For other routes, do nothing
                break;
            }
          }

          // Handle panic dialog
          if (state.showPanicDialog) {
            _showPanicDialog();
          }
        }
      },
      builder: (context, state) {
        if (state is HomeLoading) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: primaryColor),
            ),
          );
        }

        if (state is HomeError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64.r,
                    color: Colors.red,
                  ),
                  16.verticalSpace,
                  Text(
                    'Terjadi kesalahan',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  8.verticalSpace,
                  Text(
                    state.message,
                    style: TextStyle(fontSize: 14.sp),
                    textAlign: TextAlign.center,
                  ),
                  24.verticalSpace,
                  ElevatedButton(
                    onPressed: () {
                      context.read<HomeBloc>().add(const HomeInitialEvent());
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is! HomeLoaded) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: primaryColor),
            ),
          );
        }

        return Scaffold(
          backgroundColor: bgColor,
          body: RefreshIndicator(
            color: const Color(0xFF0B3D91),
            onRefresh: () => _refreshHome(context),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _emergency != null
                    ? [
                        _emergencyView(context),
                        40.verticalSpace,
                      ]
                    : [
                  ValueListenableBuilder<ResidenceBranding>(
                    valueListenable:
                        ResidenceBrandingController.instance.branding,
                    builder: (context, branding, _) => SecurityHomeHeader(
                    branding: branding,
                    name: state.userProfile.name,
                    photoUrl: state.userProfile.profileImageUrl,
                    placeText: _placeText(state),
                    unreadCount: _unreadCount,
                    onAvatarTap: () => _navigateToProfile(context, state.userProfile),
                    onBellTap: _openNotifications,
                  ),
                  ),
                  Transform.translate(
                    offset: Offset(0, -70.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const KeluarWilayahBanner(),
                        SecurityShiftCard(
                          attendanceInfo: state.attendanceInfo,
                          isPengawas: state.userRole == UserRole.pengawas,
                          teamNames: _teamNames(state),
                          shiftName: state.userRole == UserRole.pengawas
                              ? state.shiftNow?.shiftName
                              : state.currentShift?.name,
                          shiftDate: state.currentShift?.shiftDate,
                          startTime: state.currentShift?.startTime,
                          endTime: state.currentShift?.endTime,
                          checkinTime: state.currentShift?.checkinTime,
                          presentCount: state.shiftNow?.totalAttendance,
                          totalCount: state.shiftNow?.totalPersonel,
                          onStartWork: () {
                            unawaited(_handleWorkButtonPressed(context, state));
                          },
                          onFinish: () {
                            unawaited(_confirmFinishShift(context, state));
                          },
                          onTeamTap: () => _showTeamSheet(context, state),
                          onTrackLocation: state.userRole == UserRole.pengawas
                              ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const EmployeeLocationTrackingPage(),
                                    ),
                                  );
                                }
                              : null,
                        ),

                        18.verticalSpace,
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _topSections(context, state),
                          ),
                        ),
                        if (state.userRole == UserRole.pengawas) ...[
                          _buildTimJagaSection(state),
                          14.verticalSpace,
                        ],
                        _buildTodayTasksSection(state.todayTasks),
                        18.verticalSpace,
                        HomeNewsSection(key: ValueKey(_refreshTick)),
                        18.verticalSpace,
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const HomeSectionTitle(title: 'Menu lainnya'),
                              4.verticalSpace,
                              HomeMenuGrid(entries: _menuEntries(state.userRole)),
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
          ),
          bottomNavigationBar: CustomBottomNav(
            currentIndex: state.currentBottomNavIndex,
            notificationCount: _unreadCount,
            onTap: (index) {
              context.read<HomeBloc>().add(BottomNavigationTappedEvent(index));
            },
            onEmergencyPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BlocProvider(
                    create: (context) => getIt<PanicButtonBloc>(),
                    child: const PanicVerificationPage(),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _handleWorkButtonPressed(
    BuildContext context,
    HomeLoaded state,
  ) async {
    if (!state.attendanceInfo.isCheckedIn) {
      await _startCheckInFlow(context, state);
    } else {
      await _startCheckOutFlow(context, state);
    }
  }

  Future<void> _startCheckInFlow(
    BuildContext context,
    HomeLoaded state,
  ) async {
    if (!mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    bool loadingShown = false;

    void closeLoading() {
      if (loadingShown && navigator.canPop()) {
        navigator.pop();
        loadingShown = false;
      }
    }

    // Get userId first before try-catch so it's available in catch block
    final userId =
        await SecurityManager.readSecurely(AppConstants.userIdKey) ?? '1';

    try {
      loadingShown = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final locService = getIt<LocationService>();
      final shiftDs = getIt<ShiftRemoteDataSource>();

      final pos = await locService.getCurrentLatLng();
      final lat = pos?.lat ?? 0;
      final lng = pos?.lng ?? 0;
      final resp = await shiftDs.getCurrentLocation(
        latitude: lat,
        longitude: lng,
      );
      final data = resp.data;
      
      // Debug: Log carryOverTasks
      if (data != null) {
        final carryOverTasks = data.carryOverTasks;
        print('📋 CheckIn Flow - carryOverTasks from getCurrentLocation: $carryOverTasks');
      }
      
      // Ambil IdShiftDetail dari /Shift/get_current (gunakan field Id dari response)
      String? shiftDetailId;
      try {
        final scheduleDs = getIt<ScheduleRemoteDataSource>();
        final body = {'IdUser': userId};
        final currentShiftResp = await scheduleDs.getCurrentShift(body);
        // Gunakan field Id dari response sebagai IdShiftDetail
        shiftDetailId = currentShiftResp.data?.id;
        
        // Simpan IdShiftDetail ke storage jika ada
        if (shiftDetailId != null && shiftDetailId.isNotEmpty) {
          await SecurityManager.storeSecurely(
            AppConstants.shiftDetailIdKey,
            shiftDetailId,
          );
        }
      } catch (e) {
        print('Error getting IdShiftDetail from /Shift/get_current: $e');
      }
      
      closeLoading();
      if (!mounted) return;
      
      final checkInResult = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => CheckInPage(
            userId: userId,
            namaPersonil: state.userProfile.name,
            prefillFullname: data?.fullname,
            prefillLocation: data?.location,
            prefillCurrentLocation: data?.currentLocation,
            prefillRouteName: data?.routeName,
            prefillShiftDetailId: shiftDetailId,
            prefillTugasLanjutan: data?.carryOverTasks, // Tugas lanjutan dari ListCarryOver
          ),
        ),
      );

      // Reload data setelah check-in berhasil
      if (checkInResult == true && mounted) {
        print('🔄 Reloading home data after successful check-in...');
        // Reload get_current (current shift) dan get_current_task (patrol tasks)
        context.read<HomeBloc>().add(const HomeInitialEvent());
      }
    } catch (e) {
      closeLoading();
      if (!mounted) return;
      
      // Tetap navigasi ke CheckInPage meskipun ada error
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CheckInPage(
            userId: userId,
            namaPersonil: state.userProfile.name,
          ),
        ),
      );
    }
  }

  Future<void> _startCheckOutFlow(
    BuildContext context,
    HomeLoaded state,
  ) async {
    if (!mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    bool loadingShown = false;

    void closeLoading() {
      if (loadingShown && navigator.canPop()) {
        navigator.pop();
        loadingShown = false;
      }
    }

    try {
      loadingShown = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      print('🚀 CheckOut Flow - Starting...');
      final userId =
          await SecurityManager.readSecurely(AppConstants.userIdKey) ?? '1';
      print('🚀 CheckOut Flow - userId: $userId');

      // Ambil IdShiftDetail dari /Shift/get_current (gunakan field Id dari response)
      // Ini juga untuk validasi bahwa Checkin: true dan Checkout: false
      String? shiftDetailId;
      try {
        final scheduleDs = getIt<ScheduleRemoteDataSource>();
        final body = {'IdUser': userId};
        final currentShiftResp = await scheduleDs.getCurrentShift(body);
        print('📋 CheckOut Flow - Response from /Shift/get_current:');
        print('  - succeeded: ${currentShiftResp.succeeded}');
        print('  - checkin: ${currentShiftResp.data?.checkin}');
        print('  - checkout: ${currentShiftResp.data?.checkout}');
        print('  - data.id: ${currentShiftResp.data?.id}');
        
        // Validasi: harus Checkin: true dan Checkout: false
        if (currentShiftResp.data == null) {
          throw Exception('Data shift tidak ditemukan');
        }
        
        if (currentShiftResp.data!.checkin != true) {
          throw Exception('Anda belum melakukan check-in. Silakan check-in terlebih dahulu.');
        }
        
        if (currentShiftResp.data!.checkout == true) {
          throw Exception('Anda sudah melakukan check-out hari ini.');
        }
        
        // Gunakan field Id dari response sebagai IdShiftDetail
        shiftDetailId = currentShiftResp.data?.id;
        print('✅ CheckOut Flow - shiftDetailId from API: $shiftDetailId');
        
        // Simpan IdShiftDetail ke storage jika ada
        if (shiftDetailId != null && shiftDetailId.isNotEmpty) {
          await SecurityManager.storeSecurely(
            AppConstants.shiftDetailIdKey,
            shiftDetailId,
          );
          print('💾 CheckOut Flow - shiftDetailId saved to storage');
        }
      } catch (e) {
        print('❌ CheckOut Flow - Error getting shiftDetailId from /Shift/get_current: $e');
        throw Exception('Gagal mendapatkan data shift: $e');
      }

      if (shiftDetailId == null || shiftDetailId.isEmpty) {
        print('❌ CheckOut Flow - shiftDetailId still empty after all attempts');
        throw Exception('Shift detail tidak ditemukan. Silakan coba lagi.');
      }

      // Get current location (untuk logging saja, lat/lng akan di-hardcode di API call)
      final locService = getIt<LocationService>();
      final position = await locService.getCurrentLatLng();
      final lat = position?.lat ?? 0;
      final lng = position?.lng ?? 0;
      print('📍 CheckOut Flow - Location: lat=$lat, lng=$lng (akan di-hardcode di API)');

      print('📤 CheckOut Flow - Calling getCheckoutDetail API...');
      print('  - shiftDetailId: $shiftDetailId');
      print('  - latitude: $lat');
      print('  - longitude: $lng');

      final shiftDs = getIt<ShiftRemoteDataSource>();

      final checkoutResp = await shiftDs.getCheckoutDetail(
        shiftDetailId: shiftDetailId,
        latitude: lat,
        longitude: lng,
      );

      print('✅ CheckOut Flow - getCheckoutDetail response received');
      print('  - succeeded: ${checkoutResp.succeeded}');
      print('  - data: ${checkoutResp.data}');

      closeLoading();
      if (!mounted) return;

      print('✅ CheckOut Flow - Navigating to CheckOutPage');
      // attendanceId tidak diperlukan untuk checkout flow, bisa dikosongkan
      final checkoutResult = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => CheckOutPage(
            userId: userId,
            attendanceId: '', // Tidak diperlukan untuk checkout flow
            checkoutDetail: checkoutResp.data,
          ),
        ),
      );

      // Reload data setelah checkout berhasil
      if (checkoutResult == true && mounted) {
        print('🔄 Reloading home data after successful checkout...');
        // Reload get_current (current shift) dan get_current_task (patrol tasks)
        context.read<HomeBloc>().add(const HomeInitialEvent());
      }
    } catch (e, stackTrace) {
      print('❌ CheckOut Flow - Error caught: $e');
      print('❌ CheckOut Flow - Stack trace: $stackTrace');
      closeLoading();
      if (!mounted) return;
      
      String errorMessage = 'Gagal membuka form check out';
      if (e is Exception) {
        errorMessage = e.toString().replaceAll('Exception: ', '');
      } else {
        errorMessage = e.toString();
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Widget _buildTimJagaSection(HomeLoaded state) {
    // Jika tidak ada data shiftNow, tampilkan empty state
    if (state.shiftNow == null || state.shiftNow!.listPersonel.isEmpty) {
      return const SizedBox.shrink();
    }

    // Jika sudah ada cached data, langsung gunakan tanpa FutureBuilder
    if (_cachedAreaMap != null) {
      return _buildTimJagaContent(state, _cachedAreaMap!);
    }

    // Cache future untuk menghindari multiple API calls
    if (_cachedAreaMapFuture == null) {
      _cachedAreaMapFuture = _getUserIdToAreaMap(state).then((data) {
        if (mounted) {
          setState(() {
            _cachedAreaMap = data;
          });
        }
        return data;
      });
    }

    // Gunakan FutureBuilder hanya jika belum ada cached data
    return FutureBuilder<Map<String, String>>(
      future: _cachedAreaMapFuture,
      builder: (context, snapshot) {
        // Gunakan cached data jika ada, atau data dari snapshot
        final Map<String, String> userIdToAreaMap = _cachedAreaMap ?? snapshot.data ?? {};
        
        return _buildTimJagaContent(state, userIdToAreaMap);
      },
    );
  }

  Widget _buildTimJagaContent(HomeLoaded state, Map<String, String> userIdToAreaMap) {
    // Gunakan data dari state.shiftNow.listPersonel (sama dengan card Tim Jaga)
    final List<Map<String, String>> timJaga = [];
    
    for (final personnel in state.shiftNow!.listPersonel) {
      timJaga.add({
        'userId': personnel.userId,
        'nama': personnel.fullname,
        'posisi': userIdToAreaMap[personnel.userId] ?? 'Pos', // Default jika tidak ada
        'image': personnel.images ?? '',
      });
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tim Jaga Hari Ini',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: neutral90,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TimJagaDetailPage(),
                    ),
                  );
                },
                child: Text(
                  'Lihat Detail',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          12.verticalSpace,

          // Horizontal scrollable list of team members
          SizedBox(
            height: 200.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: timJaga.length,
              itemBuilder: (context, index) {
                final member = timJaga[index];
                return Container(
                  width: 120.w,
                  margin: EdgeInsets.only(right: 12.w),
                  decoration: BoxDecoration(
                    color: babyBlueColor,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(12.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Avatar with larger size
                      CircleAvatar(
                        radius: 35.r,
                        backgroundColor: neutral30,
                        backgroundImage: member['image']!.isNotEmpty
                            ? NetworkImage(member['image']!)
                            : null,
                        child: member['image']!.isEmpty
                            ? Icon(
                                Icons.person,
                                size: 35.sp,
                                color: neutral50,
                              )
                            : null,
                      ),
                      10.verticalSpace,

                      // Nama
                      Text(
                        member['nama']!,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: neutral90,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      6.verticalSpace,

                      // Posisi Badge
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          member['posisi']!,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      10.verticalSpace,

                      // Kirim Pesan button (solid filled) - navigasi ke chat
                      SizedBox(
                        width: double.infinity,
                        height: 32.h,
                        child: ElevatedButton(
                          onPressed: () {
                            _navigateToChat(
                              member['userId'] ?? '',
                              member['nama'] ?? 'Anggota Tim',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: Text(
                            'Kirim Pesan',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Memanggil get_schedule_pengawas untuk mendapatkan mapping userId -> areaName
  Future<Map<String, String>> _getUserIdToAreaMap(HomeLoaded state) async {
    final Map<String, String> userIdToAreaMap = {};
    
    try {
      final scheduleRepository = getIt<ScheduleRepository>();
      final today = DateTime.now();
      
      // Panggil get_schedule_pengawas untuk mendapatkan informasi area
      final result = await scheduleRepository.getSchedulePengawas(date: today);
      
      if (result.isSuccess && result.shiftDetail != null) {
        final shiftDetail = result.shiftDetail!;
        
        // Loop melalui team members untuk mendapatkan mapping userId -> position (area)
        for (final member in shiftDetail.teamMembers) {
          // Position field contains "AreaName|ShiftName" format for pengawas schedule
          // Extract area name (before |)
          final areaName = member.position.contains('|') 
              ? member.position.split('|')[0] 
              : member.position;
          
          // Jika sudah ada mapping untuk userId ini, gabungkan area names
          if (userIdToAreaMap.containsKey(member.id)) {
            final existingAreas = userIdToAreaMap[member.id]!.split(', ');
            if (!existingAreas.contains(areaName)) {
              userIdToAreaMap[member.id] = '${userIdToAreaMap[member.id]}, $areaName';
            }
          } else {
            userIdToAreaMap[member.id] = areaName;
          }
        }
      }
    } catch (e) {
      print('⚠️ Error getting schedule pengawas for area mapping: $e');
    }
    
    return userIdToAreaMap;
  }

  Widget _buildTodayTasksSection(List<TaskItem> tasks) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return TodayTaskCard(
            tasks: tasks,
            loading: state is HomeLoaded && state.isLoadingPatrolTasks,
            onTap: (task) => _onTaskTap(context, state, task),
          );
        },
      ),
    );
  }

  Future<void> _onTaskTap(BuildContext context, HomeState state, TaskItem task) async {
    print('🖱️ Task card tapped! Task ID: ${task.id}, Title: ${task.title}');

    // Navigate to Tugas Lanjutan page first (before patrol check)
    if (task.id == 'patrol_continue') {
      final userId = await SecurityManager.readSecurely(
            AppConstants.userIdKey,
          ) ??
          'user_1';
      final isCheckedIn = state is HomeLoaded ? state.currentShift?.checkin : null;
      final isCheckedOut = state is HomeLoaded ? (state.currentShift?.checkin == true && state.currentShift?.checkout == true) : null;
      debugPrint('🔍 [HOME] Navigating to TugasLanjutanPage');
      debugPrint('  - isCheckedIn: $isCheckedIn');
      debugPrint('  - isCheckedOut: $isCheckedOut');
      debugPrint('  - currentShift.checkin: ${state is HomeLoaded ? state.currentShift?.checkin : "N/A"}');
      debugPrint('  - currentShift.checkout: ${state is HomeLoaded ? state.currentShift?.checkout : "N/A"}');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => getIt<TugasLanjutanBloc>(),
            child: TugasLanjutanPage(
              userId: userId,
              isCheckedIn: isCheckedIn,
              isCheckedOut: isCheckedOut,
            ),
          ),
        ),
      ).then((_) async {
        final homeBloc = context.read<HomeBloc>();
        final shiftId = await SecurityManager.readSecurely(
          AppConstants.shiftDetailIdKey,
        );
        if (shiftId != null && shiftId.isNotEmpty) {
          homeBloc.add(LoadCurrentTaskEvent(idShiftDetail: shiftId));
        } else {
          homeBloc.add(const HomeInitialEvent());
        }

        homeBloc.add(const BottomNavigationTappedEvent(0));
      });
    } else if (task.id == 'patrol_summary') {
      // Navigate directly to patrol detail page using data from get_current_task
      print('🚀 Navigating to patrol detail page from patrol_summary task');
      final homeState = context.read<HomeBloc>().state;
      if (homeState is HomeLoaded && homeState.currentTask != null) {
        final currentTask = homeState.currentTask!;

        // Get first route from listRoute
        if (currentTask.listRoute.isNotEmpty) {
          final firstRoute = currentTask.listRoute.first;
          final idAreas = firstRoute.idAreas;

          // Create PatrolRoute with empty locations - will be loaded from ListRoute
          final patrolRoute = PatrolRoute(
            id: idAreas,
            name: firstRoute.areasName,
            description: 'Status: ${firstRoute.status}',
            locations: [], // Empty - will be loaded from ListRoute by bloc
            additionalLocations: const [],
            date: DateTime.now(),
            status: firstRoute.status.toUpperCase() == 'SELESAI' || 
                    firstRoute.status.toUpperCase() == 'DONE'
                ? PatrolRouteStatus.completed
                : firstRoute.status.toUpperCase() == 'BELUM'
                    ? PatrolRouteStatus.pending
                    : PatrolRouteStatus.inProgress,
          );

          // Navigate with ListRoute data - bloc will use it instead of calling API
          final isCheckedOut = homeState.currentShift?.checkin == true && homeState.currentShift?.checkout == true;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PatrolDetailPage(
                route: patrolRoute,
                listRoute: currentTask.listRoute, // Pass ListRoute data
                isCheckedIn: homeState.currentShift?.checkin,
                isCheckedOut: isCheckedOut,
              ),
            ),
          ).then((shouldReload) async {
            // Always reload data when returning from patrol detail to ensure fresh data
            final homeBloc = context.read<HomeBloc>();
            final shiftId = await SecurityManager.readSecurely(
              AppConstants.shiftDetailIdKey,
            );
            if (shiftId != null && shiftId.isNotEmpty) {
              print('🔄 Reloading home data after returning from patrol detail');
              print('🔄 Shift ID: $shiftId');
              // Force reload by dispatching LoadCurrentTaskEvent
              homeBloc.add(LoadCurrentTaskEvent(idShiftDetail: shiftId));
              // Wait a bit to ensure the event is processed
              await Future.delayed(const Duration(milliseconds: 100));
            }
            context
                .read<HomeBloc>()
                .add(const BottomNavigationTappedEvent(0));
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak ada rute patroli yang tersedia'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data patroli tidak tersedia'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else if (task.id.startsWith('patrol_')) {
      // Navigate to patrol detail page for specific patrol tasks
      // Get the route ID from task ID (format: patrol_xxx)
      final routeId =
          task.id.replaceFirst('patrol_', '');

      // Get the patrol route from state
      final homeState = context.read<HomeBloc>().state;
      if (homeState is HomeLoaded) {
        // Use currentTask data if available for more accurate routing
        if (homeState.currentTask != null) {
          final currentTask = homeState.currentTask!;
          final matchingRoute = currentTask.listRoute
              .where((route) => route.idAreas == routeId)
              .firstOrNull;

          if (matchingRoute != null) {
            // Create PatrolRoute from RouteTask and navigate
            final patrolRoute = PatrolRoute(
              id: matchingRoute.idAreas,
              name: matchingRoute.areasName,
              description: 'Status: ${matchingRoute.status}',
              locations: [], // Empty - will be loaded from ListRoute by bloc
              additionalLocations: const [],
              date: DateTime.now(),
              status: matchingRoute.status.toUpperCase() == 'SELESAI' || 
                      matchingRoute.status.toUpperCase() == 'DONE'
                  ? PatrolRouteStatus.completed
                  : matchingRoute.status.toUpperCase() == 'BELUM'
                      ? PatrolRouteStatus.pending
                      : PatrolRouteStatus.inProgress,
            );

            // Navigate with ListRoute data - bloc will use it instead of calling API
            final isCheckedOut = homeState.currentShift?.checkin == true && homeState.currentShift?.checkout == true;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    PatrolDetailPage(
                      route: patrolRoute,
                      listRoute: currentTask.listRoute, // Pass ListRoute data
                      isCheckedIn: homeState.currentShift?.checkin,
                      isCheckedOut: isCheckedOut,
                    ),
              ),
            ).then((shouldReload) async {
              // Always reload data when returning from patrol detail
              final homeBloc = context.read<HomeBloc>();
              final shiftId = await SecurityManager.readSecurely(
                AppConstants.shiftDetailIdKey,
              );
              if (shiftId != null && shiftId.isNotEmpty) {
                print('🔄 Reloading home data after returning from patrol detail');
                homeBloc.add(LoadCurrentTaskEvent(idShiftDetail: shiftId));
                await Future.delayed(const Duration(milliseconds: 100));
              }
              context
                  .read<HomeBloc>()
                  .add(const BottomNavigationTappedEvent(0));
            });
            return;
          }
        }

        // Fallback to existing patrol routes
        if (homeState.patrolRoutes.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Data rute patroli tidak tersedia'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        // Find route by ID
        final routeIndex =
            homeState.patrolRoutes.indexWhere(
          (r) => r.id == routeId,
        );

        // If route not found, use first route
        final route = routeIndex != -1
            ? homeState.patrolRoutes[routeIndex]
            : homeState.patrolRoutes.first;

        final isCheckedOut = homeState.currentShift?.checkin == true && homeState.currentShift?.checkout == true;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                PatrolDetailPage(
                  route: route,
                  isCheckedIn: homeState.currentShift?.checkin,
                  isCheckedOut: isCheckedOut,
                ),
          ),
        ).then((shouldReload) async {
          // Always reload data when returning from patrol detail
          final homeBloc = context.read<HomeBloc>();
          final shiftId = await SecurityManager.readSecurely(
            AppConstants.shiftDetailIdKey,
          );
          if (shiftId != null && shiftId.isNotEmpty) {
            print('🔄 Reloading home data after returning from patrol detail');
            homeBloc.add(LoadCurrentTaskEvent(idShiftDetail: shiftId));
            await Future.delayed(const Duration(milliseconds: 100));
          }
          context
              .read<HomeBloc>()
              .add(const BottomNavigationTappedEvent(0));
        });
      }
    } else {
      context.read<HomeBloc>().add(
            ShowSnackbarEvent('Tugas: ${task.title}'),
          );
    }
  }

  List<MenuItem> _buildMenuItems(UserRole userRole) {
    // Menu khusus untuk role Pengawas
    if (userRole == UserRole.pengawas) {
      return [
        ..._gateMenuItems(),
        MenuItem(
          id: 'personnel_list',
          title: 'Daftar Personil',
          icon: Icons.people,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PersonnelListPage(),
              ),
            ).then((_) {
              context
                  .read<HomeBloc>()
                  .add(const BottomNavigationTappedEvent(0));
            });
          },
        ),
        MenuItem(
          id: 'activity_report',
          title: 'Laporan Kegiatan',
          icon: Icons.description,
          onTap: () => context
              .read<HomeBloc>()
              .add(const NavigateToActivityReportEvent()),
        ),
        MenuItem(
          id: 'test_result',
          title: 'Hasil Ujian',
          icon: Icons.quiz,
          hasNotification: true,
          onTap: () =>
              context.read<HomeBloc>().add(const NavigateToTestResultEvent()),
        ),
        MenuItem(
          id: 'leave_request',
          title: 'Pengajuan Cuti',
          icon: Icons.calendar_month,
          onTap: () =>
              context.read<HomeBloc>().add(const NavigateToLeaveRequestEvent()),
        ),
        MenuItem(
          id: 'emergency_history',
          title: 'Riwayat Tombol Darurat',
          icon: Icons.history,
          onTap: () => context
              .read<HomeBloc>()
              .add(const NavigateToEmergencyHistoryEvent()),
        ),
      ];
    }

    // Menu default untuk role lainnya (Anggota, Danton, PJO, Deputy, Admin)
    // print('✅ BUILDING DEFAULT MENU (With Rekapitulasi Kehadiran)');
    final menuItems = <MenuItem>[
      ..._gateMenuItems(),
      MenuItem(
        id: 'attendance_recap',
        title: 'Rekapitulasi Kehadiran',
        icon: Icons.assignment,
        onTap: () => context
            .read<HomeBloc>()
            .add(const NavigateToAttendanceRecapEvent()),
      ),
    ];

    // Laporan Kegiatan hanya untuk role selain anggota
    if (userRole != UserRole.anggota) {
      menuItems.add(
        MenuItem(
          id: 'activity_report',
          title: 'Laporan Kegiatan',
          icon: Icons.description,
          onTap: () =>
              context.read<HomeBloc>().add(const NavigateToActivityReportEvent()),
        ),
      );
    }

    menuItems.addAll([
      MenuItem(
        id: 'test_result',
        title: 'Hasil Ujian',
        icon: Icons.quiz,
        hasNotification: true,
        onTap: () =>
            context.read<HomeBloc>().add(const NavigateToTestResultEvent()),
      ),
      MenuItem(
        id: 'leave_request',
        title: 'Pengajuan Cuti',
        icon: Icons.calendar_month,
        onTap: () =>
            context.read<HomeBloc>().add(const NavigateToLeaveRequestEvent()),
      ),
      MenuItem(
        id: 'emergency_history',
        title: 'Riwayat Tombol Darurat',
        icon: Icons.history,
        onTap: () => context
            .read<HomeBloc>()
            .add(const NavigateToEmergencyHistoryEvent()),
      ),
    ]);

    return menuItems;
  }

  /// Navigate to chat with a specific user (create conversation and open chat)
  Future<void> _navigateToChat(String userId, String userName) async {
    if (userId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ID pengguna tidak valid'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Get current user ID to verify
    final currentUserId = await SecurityManager.readSecurely(AppConstants.userIdKey);
    if (currentUserId == null || currentUserId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mendapatkan ID pengguna saat ini'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Don't create conversation if trying to chat with self
    if (userId == currentUserId) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat mengirim pesan ke diri sendiri'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    try {
      // Create ChatBloc instance
      final chatBloc = getIt<ChatBloc>();

      // Create conversation with the user
      chatBloc.add(ChatCreateConversation(memberUserIds: [userId]));

      // Wait for conversation to be created
      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      final currentState = chatBloc.state;
      if (currentState.selectedChatId != null) {
        // Find the chat that was just created
        final newChat = currentState.chats.firstWhere(
          (chat) => chat.id == currentState.selectedChatId,
          orElse: () => Chat(
            id: currentState.selectedChatId!,
            name: userName.isNotEmpty ? userName : 'Anggota Tim',
            type: ChatType.direct,
            participantIds: [userId],
            unreadCount: 0,
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BlocProvider.value(
              value: chatBloc,
              child: ChatConversationPage(chat: newChat),
            ),
          ),
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal membuka chat'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error navigating to chat: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka chat: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showPanicDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          content: SizedBox(
            width: 300.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning Icon
                Container(
                  width: 80.w,
                  height: 80.h,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.warning,
                    color: Colors.white,
                    size: 45.r,
                  ),
                ),
                20.verticalSpace,

                Text(
                  'TOMBOL DARURAT',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                8.verticalSpace,
                Text(
                  'Apakah anda yakin ingin mengaktifkan Panic Button? Pastikan situasi darurat yang terjadi valid',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: neutral70,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                24.verticalSpace,

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          context.read<HomeBloc>().add(
                                const ShowSnackbarEvent(
                                    'Tombol darurat telah diaktifkan!'),
                              );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Text(
                          'Ya, Aktifkan',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Navigate to Profile screen when profile avatar is tapped
  void _navigateToProfile(BuildContext context, UserProfile userProfile) async {
    // Get user ID from secure storage
    final userId = await SecurityManager.readSecurely(AppConstants.userIdKey);

    if (!context.mounted) return;

    if (userId == null || userId.isEmpty) {
      // If no user ID, show error and logout
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User ID tidak ditemukan. Silakan login kembali.'),
          backgroundColor: Colors.red,
        ),
      );
      // Navigate to login
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          userId: userId, // Real user ID from secure storage
        ),
      ),
    );
  }
}
