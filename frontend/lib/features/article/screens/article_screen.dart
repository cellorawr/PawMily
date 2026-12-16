import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/user_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/glyphs.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../shell/screens/main_shell.dart';
import '../data/article_data.dart';
import 'article_detail_screen.dart';

/// Tab Article: sapaan, chip kategori (geser horizontal), banner (geser
/// kiri-kanan, snap per kartu), dan daftar "Just For You" yang bisa di-scroll.
class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  static const double _bannerW = 309;
  static const double _bannerGap = 18;
  static const double _bannerPitch = _bannerW + _bannerGap;

  final ScrollController _banner = ScrollController();
  String _chip = 'All';
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _banner.addListener(_onBannerScroll);
  }

  @override
  void dispose() {
    _banner.dispose();
    super.dispose();
  }

  void _onBannerScroll() {
    if (!_banner.hasClients) return;
    final page = (_banner.offset / context.dp(_bannerPitch))
        .round()
        .clamp(0, ArticleData.banners.length - 1)
        .toInt();
    if (page != _page) setState(() => _page = page);
  }

  /// Setelah geser selesai, tempel ke kartu terdekat.
  bool _onScrollEnd(ScrollNotification n) {
    if (n is ScrollEndNotification && _banner.hasClients) {
      final pitch = context.dp(_bannerPitch);
      final max = _banner.position.maxScrollExtent;
      final target = math.min(max, (_banner.offset / pitch).round() * pitch);
      if ((target - _banner.offset).abs() > 0.5) {
        _banner.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    }
    return false;
  }

  void _open(Article article) => ArticleDetailScreen.open(context, article);

  void _openBanner(ArticleBanner banner) {
    final article = ArticleData.byId(banner.articleId);
    if (article != null) _open(article);
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final articles = ArticleData.all.where((a) => a.inCategory(_chip)).toList();
    const cardPitch = 124.0;

    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SingleChildScrollView(
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: d(176.5),
                  child: Stack(
                    children: [
                      Positioned(
                        left: d(24),
                        top: d(76.5),
                        child: Text(
                          'Wednesday, November 25th',
                          style: AppText.inter(context, 12, color: AppColors.primary, height: 1.3),
                        ),
                      ),
                      Positioned(
                        left: d(24),
                        top: d(97.5),
                        child: Text(
                          'Welcome back,\n${userStore.hasName ? userStore.firstName : 'Pawparent'}',
                          style: AppText.inter(
                            context,
                            23.5,
                            weight: FontWeight.w700,
                            color: const Color(0xFF6D4C41),
                            height: 1.21,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      Positioned(
                        right: d(30),
                        top: d(77.5),
                        child: GestureDetector(
                          onTap: () => MainShell.tab.value = 3,
                          child: Container(
                            width: d(39),
                            height: d(39),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF6D4C41), width: 1),
                            ),
                            child: userStore.hasPhoto
                                ? ClipOval(
                                    child: Image.memory(
                                      userStore.photo!,
                                      width: d(37),
                                      height: d(37),
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : const ProfileGlyph(width: 18, color: Color(0xFF6D4C41), stroke: 1.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Chip kategori
                SizedBox(
                  height: d(40),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.only(left: d(24), right: d(24), bottom: d(6)),
                    itemCount: ArticleData.categories.length,
                    separatorBuilder: (_, __) => SizedBox(width: d(13)),
                    itemBuilder: (context, i) {
                      final c = ArticleData.categories[i];
                      return _TextChip(
                        label: c,
                        selected: c == _chip,
                        onTap: () => setState(() => _chip = c),
                      );
                    },
                  ),
                ),
                SizedBox(height: d(14.5)),
                // Banner (geser kiri-kanan)
                SizedBox(
                  height: d(191),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScrollEnd,
                    child: ListView.separated(
                      controller: _banner,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: d(22)),
                      itemCount: ArticleData.banners.length,
                      separatorBuilder: (_, __) => SizedBox(width: d(_bannerGap)),
                      itemBuilder: (context, i) => _BannerCard(
                        banner: ArticleData.banners[i],
                        onTap: () => _openBanner(ArticleData.banners[i]),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: d(10.5)),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < ArticleData.banners.length; i++)
                        Container(
                          width: d(5),
                          height: d(5),
                          margin: EdgeInsets.symmetric(horizontal: d(1.5)),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _page ? const Color(0xFF6D4C41) : const Color(0xFFD9D9D9),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: d(21)),
                Padding(
                  padding: EdgeInsets.only(left: d(22)),
                  child: Text(
                    'Just For You',
                    style: AppText.inter(context, 23.5, weight: FontWeight.w700, height: 1.2, letterSpacing: 0.2),
                  ),
                ),
                SizedBox(height: d(8.5)),
                if (articles.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: d(22), vertical: d(40)),
                    child: Text(
                      'No articles in this category yet.',
                      style: AppText.inter(context, 13, color: AppColors.muted),
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.only(left: d(20)),
                    child: SizedBox(
                      width: d(368),
                      height: d(cardPitch * articles.length + 12),
                      child: Stack(
                        children: [
                          for (var i = 0; i < articles.length; i++)
                            Positioned(
                              top: d(cardPitch * i),
                              left: 0,
                              right: 0,
                              child: _ArticleCard(article: articles[i], onTap: () => _open(articles[i])),
                            ),
                        ],
                      ),
                    ),
                  ),
                SizedBox(height: d(70 + 24) + bottomInset),
              ],
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _TextChip extends StatelessWidget {
  const _TextChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: d(32),
        constraints: BoxConstraints(minWidth: d(51.5)),
        padding: EdgeInsets.symmetric(horizontal: d(20)),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(d(16)),
          border: Border.all(color: selected ? AppColors.primary : AppColors.chipBorder, width: 1),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1)),
          ],
        ),
        child: Text(
          label,
          style: AppText.inter(
            context,
            12,
            weight: FontWeight.w500,
            color: selected ? Colors.white : const Color(0xFF6D4C41),
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.onTap});

  final ArticleBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final r = BorderRadius.circular(d(24));
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: d(309),
        height: d(191),
        child: ClipRRect(
          borderRadius: r,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(banner.photo, fit: BoxFit.cover, filterQuality: FilterQuality.high),
              if (!banner.darkText)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0x59000000), Color(0x00000000)],
                      stops: [0, 0.6],
                    ),
                  ),
                ),
              Positioned(
                left: d(15),
                top: d(35.5),
                child: Text(
                  banner.title,
                  style: AppText.inter(context, 14, weight: FontWeight.w600, color: banner.darkText ? Colors.black : Colors.white, height: 1.18),
                ),
              ),
              Positioned(
                left: d(15),
                top: d(72),
                child: Text(
                  banner.subtitle,
                  style: AppText.inter(context, 10, color: banner.darkText ? Colors.black : Colors.white, height: 1.35),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article, required this.onTap});

  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: d(134),
        decoration: BoxDecoration(
          color: const Color(0xFFFBFAF8),
          borderRadius: BorderRadius.circular(d(24)),
        ),
        child: Stack(
          children: [
            Positioned(
              left: d(2),
              top: d(22.5),
              width: d(105),
              height: d(101.5),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(d(20)),
                child: Image.asset(article.photo, fit: BoxFit.cover, filterQuality: FilterQuality.high),
              ),
            ),
            Positioned(
              left: d(131.5),
              top: d(20),
              child: Container(
                height: d(11),
                padding: EdgeInsets.symmetric(horizontal: d(7)),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(d(5.5)),
                  border: Border.all(color: const Color(0xFFE6DAD3), width: 1),
                ),
                child: Text(
                  article.species,
                  style: AppText.inter(context, 7, color: const Color(0xFF6D4C41), height: 1.1),
                ),
              ),
            ),
            Positioned(
              left: d(131.5),
              right: d(14),
              top: d(40.5),
              child: Text(
                article.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.inter(context, 15.7, weight: FontWeight.w700, height: 1.24),
              ),
            ),
            Positioned(
              left: d(131.5),
              top: d(99),
              width: d(21),
              height: d(21),
              child: ClipOval(
                child: Image.asset(article.author.avatar, fit: BoxFit.cover),
              ),
            ),
            Positioned(
              left: d(157.5),
              top: d(100),
              child: Text(
                article.author.name,
                style: AppText.inter(context, 7.5, color: AppColors.muted, height: 1.3),
              ),
            ),
            Positioned(
              left: d(157.5),
              top: d(110.5),
              child: Text(
                article.meta,
                style: AppText.inter(context, 6, color: AppColors.muted, height: 1.3),
              ),
            ),
            Positioned(
              right: d(14),
              top: d(15),
              child: Column(
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(
                      width: d(3.2),
                      height: d(3.2),
                      margin: EdgeInsets.only(bottom: i == 2 ? 0 : d(2.3)),
                      decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
