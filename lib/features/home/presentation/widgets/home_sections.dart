import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../bloc/home_state.dart';

class HomePalette {
  const HomePalette._();

  static const navy = Color(0xFF0B3D91);
  static const navyDeep = Color(0xFF051F4D);
  static const ink = Color(0xFF0E1B33);
  static const muted = Color(0xFF56627A);
  static const line = Color(0xFFE1E6EF);
  static const soft = Color(0xFFEEF1F6);
  static const green = Color(0xFF12A579);
  static const orange = Color(0xFFFF8A3D);
  static const orangeText = Color(0xFF9A4A06);
  static const red = Color(0xFFB4232A);
  static const purple = Color(0xFF7A45DA);
  static const blue = Color(0xFF0A7CFF);
}

class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle(
      {super.key, required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: HomePalette.ink),
          ),
        ),
        if (action != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              constraints: BoxConstraints(minHeight: 44.h),
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              alignment: Alignment.center,
              child: Text(
                action!,
                style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: HomePalette.navy),
              ),
            ),
          ),
      ],
    );
  }
}

class QuickAccessItem {
  const QuickAccessItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
    this.iconBg = HomePalette.soft,
    this.iconFg = HomePalette.navy,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  final Color iconBg;
  final Color iconFg;
}

class HomeQuickAccess extends StatelessWidget {
  const HomeQuickAccess({
    super.key,
    required this.items,
    required this.locked,
    required this.onLockedTap,
  });

  static const lockedMessage = 'Aktif setelah Anda mulai bekerja.';

  final List<QuickAccessItem> items;
  final bool locked;
  final VoidCallback onLockedTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) 10.horizontalSpace,
                Expanded(child: _tile(items[i])),
              ],
            ],
          ),
        ),
        if (locked) ...[
          8.verticalSpace,
          Row(
            children: [
              Icon(Icons.lock_outline_rounded,
                  size: 14.sp, color: HomePalette.muted),
              6.horizontalSpace,
              Text(lockedMessage,
                  style:
                      TextStyle(fontSize: 12.5.sp, color: HomePalette.muted)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _tile(QuickAccessItem item) {
    final fg = item.primary ? Colors.white : HomePalette.ink;
    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: locked ? onLockedTap : item.onTap,
          borderRadius: BorderRadius.circular(18.r),
          child: Ink(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
            decoration: BoxDecoration(
              color: item.primary ? null : Colors.white,
              gradient: item.primary
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [HomePalette.navyDeep, HomePalette.navy],
                    )
                  : null,
              borderRadius: BorderRadius.circular(18.r),
              border: item.primary
                  ? null
                  : Border.all(color: HomePalette.line, width: 1.5),
            ),
            child: Column(
              children: [
                Container(
                  width: 46.r,
                  height: 46.r,
                  decoration: BoxDecoration(
                    color: item.primary
                        ? Colors.white.withValues(alpha: 0.16)
                        : item.iconBg,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  alignment: Alignment.center,
                  child: Icon(item.icon,
                      size: 25.sp,
                      color: item.primary ? Colors.white : item.iconFg),
                ),
                8.verticalSpace,
                Text(
                  item.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                      fontSize: 13.sp, fontWeight: FontWeight.w800, color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VisitorSummaryTiles extends StatelessWidget {
  const VisitorSummaryTiles({
    super.key,
    required this.inside,
    required this.expected,
    required this.overstay,
    required this.onTap,
  });

  final int inside;
  final int expected;
  final int overstay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _tile('$inside', 'Tamu di dalam', HomePalette.navy)),
        8.horizontalSpace,
        Expanded(
            child: _tile('$expected', 'Akan datang', HomePalette.orangeText)),
        8.horizontalSpace,
        Expanded(child: _tile('$overstay', 'Lewat batas', HomePalette.red)),
      ],
    );
  }

  Widget _tile(String value, String label, Color color) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      color: color)),
              Text(label,
                  style: TextStyle(fontSize: 12.sp, color: HomePalette.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class TodayTaskCard extends StatelessWidget {
  const TodayTaskCard({
    super.key,
    required this.tasks,
    required this.loading,
    required this.onTap,
  });

  final List<TaskItem> tasks;
  final bool loading;
  final void Function(TaskItem task) onTap;

  @override
  Widget build(BuildContext context) {
    if (!loading && tasks.isEmpty) return _empty();
    final done = tasks.where((t) => t.isCompleted).length;
    final nextId =
        tasks.where((t) => !t.isCompleted).map((t) => t.id).firstOrNull;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 4.h),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(22.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tugas hari ini',
                  style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      color: HomePalette.ink),
                ),
              ),
              if (!loading)
                Text(
                  '$done dari ${tasks.length} selesai',
                  style: TextStyle(fontSize: 12.5.sp, color: HomePalette.muted),
                ),
            ],
          ),
          8.verticalSpace,
          if (loading)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: const Center(
                  child: CircularProgressIndicator(color: HomePalette.navy)),
            )
          else
            for (final task in tasks) _row(task, task.id == nextId),
        ],
      ),
    );
  }

  Widget _row(TaskItem task, bool isNext) {
    final sub = [
      if (task.subtitle.trim().isNotEmpty) task.subtitle.trim(),
      if (task.totalTasks > 0)
        '${task.completedTasks}/${task.totalTasks} titik',
    ].join(' · ');
    return InkWell(
      onTap: () => onTap(task),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: HomePalette.soft))),
        child: Row(
          children: [
            Container(
              width: 26.r,
              height: 26.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: task.isCompleted ? HomePalette.green : null,
                border: task.isCompleted
                    ? null
                    : Border.all(
                        color:
                            isNext ? HomePalette.blue : const Color(0xFFC3CCDA),
                        width: 2),
              ),
              alignment: Alignment.center,
              child: task.isCompleted
                  ? Icon(Icons.check_rounded, size: 16.sp, color: Colors.white)
                  : null,
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: isNext ? FontWeight.w800 : FontWeight.w700,
                      color: task.isCompleted
                          ? HomePalette.muted
                          : HomePalette.ink,
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (sub.isNotEmpty)
                    Text(
                      sub,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: task.isCompleted
                            ? const Color(0xFF8A94A8)
                            : HomePalette.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (isNext)
              Container(
                height: 28.h,
                padding: EdgeInsets.symmetric(horizontal: 11.w),
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius: BorderRadius.circular(999)),
                alignment: Alignment.center,
                child: Text(
                  'Berikutnya',
                  style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w800,
                      color: HomePalette.navy),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(22.r)),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
                color: const Color(0xFFEAF3FF),
                borderRadius: BorderRadius.circular(12.r)),
            alignment: Alignment.center,
            child:
                Icon(Icons.check_rounded, size: 20.sp, color: HomePalette.navy),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tidak ada tugas hari ini',
                  style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: HomePalette.ink),
                ),
                Text(
                  'Tugas dari komandan akan muncul di sini.',
                  style: TextStyle(fontSize: 12.5.sp, color: HomePalette.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HomeMenuEntry {
  const HomeMenuEntry({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge = 0,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final int badge;
}

class HomeMenuGrid extends StatelessWidget {
  const HomeMenuGrid({super.key, required this.entries});

  final List<HomeMenuEntry> entries;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: entries.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8.r,
        crossAxisSpacing: 8.r,
        mainAxisExtent: 116.h,
      ),
      itemBuilder: (context, index) => _tile(entries[index]),
    );
  }

  Widget _tile(HomeMenuEntry e) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: e.onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(6.w, 14.h, 6.w, 10.h),
              child: Column(
                children: [
                  Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: e.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    alignment: Alignment.center,
                    child: Icon(e.icon, size: 22.sp, color: e.color),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: Text(
                      e.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: HomePalette.ink,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (e.badge > 0)
              Positioned(
                top: 8.r,
                right: 10.r,
                child: Container(
                  constraints: BoxConstraints(minWidth: 20.r),
                  height: 20.r,
                  padding: EdgeInsets.symmetric(horizontal: 5.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5484D),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    e.badge > 99 ? '99+' : '${e.badge}',
                    style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
