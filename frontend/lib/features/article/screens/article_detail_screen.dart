import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/user_store.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/paw_bottom_nav.dart';
import '../../shell/screens/main_shell.dart';
import '../data/article_content.dart';
import '../data/article_data.dart';

/// Detail artikel: foto penuh di atas, kartu putih membulat berisi tag, judul,
/// penulis, lalu isi artikel (judul bagian, paragraf, kotak catatan).
/// Bottom nav tetap tampil dengan tab Article aktif, seperti di desain.
class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({super.key, required this.article});

  final Article article;

  static const Color _brown = Color(0xFF6D4C41);
  static const Color _brownSoft = Color(0xFF7F6259);
  static const Color _bodyInk = Color(0xFF101010);

  static Future<void> open(BuildContext context, Article article) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/article/${article.id}'),
        builder: (_) => ArticleDetailScreen(article: article),
      ),
    );
  }

  void _goTab(BuildContext context, int i) {
    if (i != 1) MainShell.tab.value = i;
    Navigator.of(context).popUntil(
      (r) => r.settings.name == MainShell.routeName || r.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final content = ArticleContentData.of(article);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: d(401),
                    child: Image.asset(
                      article.hero ?? article.photo,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: d(375)),
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(minHeight: d(917 - 375)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(d(26))),
                        ),
                        child: _Body(article: article, content: content),
                      ),
                      Container(
                        color: Colors.white,
                        height: d(70 + 24) + bottomInset,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(left: d(23), top: d(56), child: const PawBackButton()),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PawBottomNav(currentIndex: 1, onTap: (i) => _goTab(context, i)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.article, required this.content});

  final Article article;
  final ArticleContent content;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final blocks = content.blocks;
    final children = <Widget>[
      SizedBox(height: d(28)),
      Padding(
        padding: EdgeInsets.only(left: d(24)),
        child: Row(children: [_TagChip(text: content.tags)]),
      ),
      SizedBox(height: d(15.7)),
      Padding(
        padding: EdgeInsets.only(left: d(25), right: d(17)),
        child: Text(
          article.title,
          style: AppText.inter(context, 26.7, weight: FontWeight.w700, height: 34 / 26.7),
        ),
      ),
      SizedBox(height: d(17.3)),
      _AuthorRow(article: article, readers: content.readers),
      SizedBox(height: d(30.7)),
    ];

    for (var i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (i > 0) {
        final prev = blocks[i - 1];
        final double gap = prev.kind == ArticleBlockKind.heading
            ? 10
            : (b.kind == ArticleBlockKind.heading
                ? 16
                : (b.kind == ArticleBlockKind.callout ? 7.5 : 10));
        children.add(SizedBox(height: d(gap)));
      }
      switch (b.kind) {
        case ArticleBlockKind.heading:
          children.add(Padding(
            padding: EdgeInsets.only(left: d(25), right: d(17)),
            child: Text(b.text, style: AppText.inter(context, 14, weight: FontWeight.w600, height: 1.2)),
          ));
        case ArticleBlockKind.paragraph:
          children.add(Padding(
            padding: EdgeInsets.only(left: d(25), right: d(17)),
            child: _bodyText(context, b.text),
          ));
        case ArticleBlockKind.callout:
          children.add(_Callout(title: b.title ?? '', text: b.text));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

Widget _bodyText(BuildContext context, String text) {
  return Text(
    text,
    style: AppText.inter(
      context,
      13.9,
      weight: FontWeight.w300,
      color: ArticleDetailScreen._bodyInk,
      height: 17 / 13.9,
    ),
  );
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      height: d(19),
      padding: EdgeInsets.symmetric(horizontal: d(9.5)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(10)),
        border: Border.all(color: const Color(0xFFEDEDED), width: 1),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          text,
          style: AppText.inter(context, 9.9, weight: FontWeight.w500, height: 1.0),
        ),
      ),
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: d(24),
          child: Row(
            children: [
              SizedBox(width: d(25)),
              Container(width: d(1.5), height: d(24), color: ArticleDetailScreen._brown),
              SizedBox(width: d(13.5)),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: d(17)),
                  child: Text(
                    title,
                    style: AppText.inter(context, 14, weight: FontWeight.w600, height: 1.2),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: d(5.5)),
        Padding(
          padding: EdgeInsets.only(left: d(40), right: d(17)),
          child: _bodyText(context, text),
        ),
      ],
    );
  }
}

class _AuthorRow extends StatelessWidget {
  const _AuthorRow({required this.article, required this.readers});

  final Article article;
  final String readers;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    TextStyle brown(double size) => AppText.inter(
          context,
          size,
          color: ArticleDetailScreen._brown,
          height: 1.0,
        );
    TextStyle soft(double size) => AppText.inter(
          context,
          size,
          color: ArticleDetailScreen._brownSoft,
          height: 1.0,
        );
    Widget dot(double cx, double cy, Color c) => Positioned(
          left: d(cx - 1.75),
          top: d(cy - 1.75),
          child: Container(
            width: d(3.5),
            height: d(3.5),
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
        );

    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final following = userStore.isFollowing(article.author.name);
        return SizedBox(
          height: d(29),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: d(25),
                top: 0,
                child: Container(
                  width: d(29),
                  height: d(29),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
                  ),
                  child: ClipOval(
                    child: Image.asset(article.author.avatar, fit: BoxFit.cover),
                  ),
                ),
              ),
              Positioned(left: d(60.5), top: d(3.6), child: Text(article.author.name, style: brown(10.2))),
              dot(123.5, 9.5, ArticleDetailScreen._brown),
              Positioned(
                left: d(130),
                top: d(-2),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => userStore.toggleFollow(article.author.name),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(d(6), d(6), d(10), d(10)),
                    child: Text(
                      following ? 'Following' : 'Follow',
                      style: brown(10.2).copyWith(
                        fontWeight: following ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(left: d(60.5), top: d(16.9), child: Text(article.date, style: soft(8))),
              dot(125, 21.5, ArticleDetailScreen._brown),
              Positioned(left: d(138.6), top: d(16.9), child: Text('${article.readMinutes} min read', style: soft(8))),
              dot(191, 21.5, ArticleDetailScreen._brown),
              Positioned(
                left: d(205),
                top: d(13.5),
                child: AssetIcon('pf_people', width: 16, height: 16, color: ArticleDetailScreen._brown),
              ),
              Positioned(left: d(221.7), top: d(17.9), child: Text('$readers People read this', style: soft(7.8))),
            ],
          ),
        );
      },
    );
  }
}
