import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mola_gemini_flutter_template/common/localization/fixed_ui_localizations.dart';
import 'package:mola_gemini_flutter_template/l10n/generated/app_localizations.dart';
import 'package:mola_gemini_flutter_template/presentation/common/widgets/sake_brand_logo.dart';
import 'package:mola_gemini_flutter_template/presentation/my_page/widgets/picks_invitation.dart';
import 'package:mola_gemini_flutter_template/presentation/new_home/widgets/home_section_title.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_picks/picks_pages.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_comparison/comparison_cart_view.dart';
import 'package:mola_gemini_flutter_template/presentation/sake_comparison/comparison_item.dart';

Widget app(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: ThemeData(fontFamily: 'UiPreview'),
  home: RepaintBoundary(key: const Key('english-ui-preview'), child: child),
);
Future<void> capture(WidgetTester t, String name) async {
  const output = String.fromEnvironment('UI_PREVIEW_OUTPUT');
  if (output.isEmpty) return;
  final boundary = t.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('english-ui-preview')),
  );
  await t.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(output).create(recursive: true);
    await File('$output/$name.png').writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
    final icons = File(
      '/Users/mukae-mini/.asdf/installs/flutter/3.44.0/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync())
      await (FontLoader('MaterialIcons')..addFont(
            Future.value(ByteData.sublistView(icons.readAsBytesSync())),
          ))
          .load();
    final font = File('/System/Library/Fonts/Supplemental/Arial.ttf');
    if (font.existsSync()) {
      await (FontLoader('UiPreview')..addFont(
            Future.value(ByteData.sublistView(font.readAsBytesSync())),
          ))
          .load();
      await (FontLoader('Roboto')..addFont(
            Future.value(ByteData.sublistView(font.readAsBytesSync())),
          ))
          .load();
    }
  });
  test(
    'fixed resources have matching keys and English contains no Japanese script',
    () {
      final ja =
          jsonDecode(File('lib/l10n/app_ja.arb').readAsStringSync()) as Map;
      final en =
          jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map;
      expect(en.keys.toSet(), ja.keys.toSet());
      for (final key in ja.keys.where(
        (k) =>
            k.toString().startsWith('fixed') ||
            k.toString().startsWith('audit'),
      )) {
        expect(en[key], isNotEmpty, reason: '$key');
        expect(
          RegExp(r'[ぁ-んァ-ヶ一-龠]').hasMatch(en[key]),
          isFalse,
          reason: '$key',
        );
      }
    },
  );
  testWidgets(
    'fixed labels update with locale while sake names and notes remain unchanged',
    (t) async {
      Widget view(Locale locale) => app(
        locale,
        Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                Text(context.uiText('人の顔が検出されました')),
                Text(context.uiText('ブロックしたユーザー')),
                Text(context.uiText('酔鯨 特別純米酒')),
                Text(context.uiText('友人と飲んだ、私のメモ')),
                const PicksIllustratedHeading.signature(),
              ],
            ),
          ),
        ),
      );
      await t.pumpWidget(view(const Locale('en')));
      await t.pumpAndSettle();
      expect(find.text('A face was detected'), findsOneWidget);
      expect(find.text('Blocked users'), findsOneWidget);
      expect(find.text('Signature three'), findsOneWidget);
      expect(find.text('酔鯨 特別純米酒'), findsOneWidget);
      expect(find.text('友人と飲んだ、私のメモ'), findsOneWidget);
      await t.pumpWidget(view(const Locale('ja')));
      await t.pumpAndSettle();
      expect(find.text('人の顔が検出されました'), findsOneWidget);
      expect(find.text('A face was detected'), findsNothing);
    },
  );
  testWidgets(
    'in-app logo and English section headings render without Japanese title artwork',
    (t) async {
      t.view.physicalSize = const Size(390, 500);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        app(
          const Locale('en'),
          Scaffold(
            body: Column(
              children: [
                Container(
                  color: const Color(0xFF143861),
                  width: double.infinity,
                  height: 90,
                  child: const Center(child: SakeBrandLogo()),
                ),
                const SizedBox(height: 24),
                HomeSectionTitle(
                  title: 'Recently scanned sake',
                  japaneseTitleAsset: 'assets/images/home_heading_recent.webp',
                  onMoreTap: () {},
                ),
                const SizedBox(height: 24),
                const ColoredBox(
                  color: Color(0xFF1D3567),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: PicksIllustratedHeading.signature(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('See more'), findsOneWidget);
      expect(find.text('Signature three'), findsOneWidget);
      final images = t.widgetList<Image>(find.byType(Image)).toList();
      expect(images, hasLength(1));
      expect(
        (images.single.image as AssetImage).assetName,
        'assets/images/sake_mikke_logo_white.png',
      );
      await t.runAsync(
        () => precacheImage(
          const AssetImage('assets/images/sake_mikke_logo_white.png'),
          t.element(find.byType(SakeBrandLogo)),
        ),
      );
      await t.pump();
      expect(
        t.widgetList<RawImage>(find.byType(RawImage)).single.image,
        isNotNull,
      );
      expect(t.takeException(), isNull);
      await capture(t, 'header-and-headings');
    },
  );
  testWidgets(
    'English pick invitation uses text rather than Japanese heading image',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      await t.pumpWidget(
        app(
          const Locale('en'),
          Scaffold(
            body: PicksInvitation(ownerUid: 'english-test', onRegister: () {}),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('My seven picks'), findsOneWidget);
      expect(find.text('Add your picks'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(t.takeException(), isNull);
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();
      expect(find.text('My seven picks'), findsNothing);
    },
  );
  testWidgets(
    'English comparison cart and filters remain usable on a small screen',
    (t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await t.pumpWidget(
        app(
          const Locale('en'),
          ComparisonCartView(
            items: const [],
            recommended: const {},
            preference: null,
            mood: ComparisonMood.any,
            ready: true,
            busy: false,
            progress: '',
            error: null,
            scrollController: scroll,
            cartKey: GlobalKey(),
            readKey: GlobalKey(),
            onCamera: () {},
            onGallery: () {},
            onSamples: () {},
            onRecommend: () {},
            onReset: () {},
            onHelp: () {},
            onDetail: (_) {},
            onRemove: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text("Scan sake you'd like to try"), findsOneWidget);
      expect(find.text('Try a sample'), findsOneWidget);
      expect(find.text('メニュー'), findsNothing);
      expect(find.text('Scan to add'), findsOneWidget);
      for (final text in t.widgetList<Text>(find.byType(Text))) {
        expect(
          RegExp(r'[ぁ-んァ-ヶ一-龠]').hasMatch(text.data ?? ''),
          isFalse,
          reason: text.data,
        );
      }
      expect(t.takeException(), isNull);
      await capture(t, 'comparison-cart');
    },
  );
}
