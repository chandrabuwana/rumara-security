import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/injection.dart';
import '../../../news/domain/entities/news.dart';
import '../../../news/presentation/bloc/news_bloc.dart';
import '../../../news/presentation/bloc/news_event.dart';
import '../../../news/presentation/bloc/news_state.dart';
import '../../../news/presentation/pages/news_detail_page.dart';
import '../../../news/presentation/pages/news_list_page.dart';
import 'home_sections.dart';

class HomeNewsSection extends StatelessWidget {
  const HomeNewsSection({super.key});

  static const int _maxItems = 5;
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NewsBloc>()..add(const NewsLoadNews()),
      child: BlocBuilder<NewsBloc, NewsState>(
        builder: (context, state) {
          final items = state.news.take(_maxItems).toList();
          return HomeNewsStrip(
            items: items,
            loading: items.isEmpty &&
                (state.isLoading ||
                    (!state.hasReachedMax && state.errorMessage == null)),
            onSeeAll: () => _openList(context),
            onOpen: (news) => _openDetail(context, news),
          );
        },
      ),
    );
  }

  void _openList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => getIt<NewsBloc>(),
          child: const NewsListPage(),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, News news) {
    final bloc = context.read<NewsBloc>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: NewsDetailPage(news: news),
        ),
      ),
    );
  }

  static String formatDate(DateTime date) {
    final d = date.toLocal();
    return '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';
  }
}

class HomeNewsStrip extends StatelessWidget {
  const HomeNewsStrip({
    super.key,
    required this.items,
    required this.loading,
    required this.onSeeAll,
    required this.onOpen,
  });

  final List<News> items;
  final bool loading;
  final VoidCallback onSeeAll;
  final void Function(News news) onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: HomeSectionTitle(
            title: 'Berita & Pengumuman Terbaru',
            action: items.isEmpty ? null : 'Lihat semua',
            onAction: onSeeAll,
          ),
        ),
        6.verticalSpace,
        if (loading)
          SizedBox(
            height: 120.h,
            child: const Center(
              child: CircularProgressIndicator(color: HomePalette.navy),
            ),
          )
        else if (items.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _emptyCard(),
          )
        else
          SizedBox(
            height: 214.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: items.length,
              separatorBuilder: (_, __) => 12.horizontalSpace,
              itemBuilder: (context, index) => _NewsCard(
                news: items[index],
                dateText: HomeNewsSection.formatDate(items[index].publishedAt),
                onTap: () => onOpen(items[index]),
              ),
            ),
          ),
      ],
    );
  }

  Widget _emptyCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(12.r),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.campaign_outlined,
                size: 20.sp, color: HomePalette.navy),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada berita',
                  style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: HomePalette.ink),
                ),
                Text(
                  'Berita dan pengumuman residence akan muncul di sini.',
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

class _NewsCard extends StatelessWidget {
  const _NewsCard({
    required this.news,
    required this.dateText,
    required this.onTap,
  });

  final News news;
  final String dateText;
  final VoidCallback onTap;

  static const _tones = [
    [Color(0xFFADCBFF), Color(0xFF4D8DF7), Color(0xFF0F4CB5)],
    [Color(0xFF9FE3EC), Color(0xFF0EA5B7), Color(0xFF0B7C8A)],
    [Color(0xFFFFD2B3), Color(0xFFFF8A3D), Color(0xFF9A4A06)],
  ];

  String get _label {
    final c = news.category.trim();
    return c.isEmpty ? 'Berita' : c;
  }

  List<Color> get _tone {
    final key = _label.toLowerCase();
    if (key.contains('pengumuman')) return _tones[0];
    if (key.contains('berita')) return _tones[1];
    return _tones[key.codeUnits.fold<int>(0, (a, b) => a + b) % _tones.length];
  }

  @override
  Widget build(BuildContext context) {
    final tone = _tone;
    return SizedBox(
      width: 250.w,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: HomePalette.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 104.h,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildImage(tone),
                      Positioned(
                        left: 10.w,
                        bottom: 10.h,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            _label,
                            style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w800,
                                color: tone[2]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dateText,
                            style: TextStyle(
                                fontSize: 12.sp, color: HomePalette.muted)),
                        4.verticalSpace,
                        Text(
                          news.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                            color: HomePalette.ink,
                            height: 1.3,
                          ),
                        ),
                        const Spacer(),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Selengkapnya ›',
                            style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w800,
                                color: HomePalette.navy),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(List<Color> tone) {
    final url = news.imageUrl?.trim() ?? '';
    Widget fallback() => _placeholder(tone);
    if (url.startsWith('data:image')) {
      try {
        final bytes = UriData.parse(url).contentAsBytes();
        return Image.memory(bytes,
            fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback());
      } catch (_) {
        return fallback();
      }
    }
    if (url.startsWith('http')) {
      return Image.network(url,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback());
    }
    if (url.isNotEmpty && !url.contains('/')) {
      try {
        return Image.memory(base64Decode(url),
            fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback());
      } catch (_) {
        return fallback();
      }
    }
    return fallback();
  }

  Widget _placeholder(List<Color> tone) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [tone[0], tone[1]],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}
