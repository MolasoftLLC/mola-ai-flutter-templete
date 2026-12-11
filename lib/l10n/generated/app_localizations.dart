import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ja, this message translates to:
  /// **'SAKE MIKKE'**
  String get appTitle;

  /// No description provided for @navigationSearch.
  ///
  /// In ja, this message translates to:
  /// **'検索'**
  String get navigationSearch;

  /// No description provided for @navigationHome.
  ///
  /// In ja, this message translates to:
  /// **'ホーム'**
  String get navigationHome;

  /// No description provided for @navigationMap.
  ///
  /// In ja, this message translates to:
  /// **'マップ'**
  String get navigationMap;

  /// No description provided for @newFeatureBadge.
  ///
  /// In ja, this message translates to:
  /// **'NEW&便利'**
  String get newFeatureBadge;

  /// No description provided for @convenientFeatureBadge.
  ///
  /// In ja, this message translates to:
  /// **'便利'**
  String get convenientFeatureBadge;

  /// No description provided for @mapSearchShortcut.
  ///
  /// In ja, this message translates to:
  /// **'地図検索'**
  String get mapSearchShortcut;

  /// No description provided for @mapSearchShortcutDescription.
  ///
  /// In ja, this message translates to:
  /// **'お店から日本酒を探す'**
  String get mapSearchShortcutDescription;

  /// No description provided for @fastSearchShortcut.
  ///
  /// In ja, this message translates to:
  /// **'高速ラベル検索'**
  String get fastSearchShortcut;

  /// No description provided for @fastSearchShortcutDescription.
  ///
  /// In ja, this message translates to:
  /// **'ラベルを撮ってすぐ検索'**
  String get fastSearchShortcutDescription;

  /// No description provided for @scanMethodGoogleLens.
  ///
  /// In ja, this message translates to:
  /// **'Google Lens'**
  String get scanMethodGoogleLens;

  /// No description provided for @scanMethodChatGpt.
  ///
  /// In ja, this message translates to:
  /// **'ChatGPT画像解析'**
  String get scanMethodChatGpt;

  /// No description provided for @registeredVenueCount.
  ///
  /// In ja, this message translates to:
  /// **'登録店舗 {count}件'**
  String registeredVenueCount(int count);

  /// No description provided for @navigationMenuAnalysis.
  ///
  /// In ja, this message translates to:
  /// **'メニュー解析'**
  String get navigationMenuAnalysis;

  /// No description provided for @navigationRecommendation.
  ///
  /// In ja, this message translates to:
  /// **'おすすめ'**
  String get navigationRecommendation;

  /// No description provided for @navigationScan.
  ///
  /// In ja, this message translates to:
  /// **'スキャン'**
  String get navigationScan;

  /// No description provided for @navigationTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムライン'**
  String get navigationTimeline;

  /// No description provided for @navigationMyPage.
  ///
  /// In ja, this message translates to:
  /// **'マイページ'**
  String get navigationMyPage;

  /// No description provided for @newHomeSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'いろいろな条件で検索'**
  String get newHomeSearchHint;

  /// No description provided for @newHomeRecentSakes.
  ///
  /// In ja, this message translates to:
  /// **'最近調べたお酒'**
  String get newHomeRecentSakes;

  /// No description provided for @newHomeTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムライン'**
  String get newHomeTimeline;

  /// No description provided for @searchPageTitle.
  ///
  /// In ja, this message translates to:
  /// **'日本酒検索'**
  String get searchPageTitle;

  /// No description provided for @menuSearchPageTitle.
  ///
  /// In ja, this message translates to:
  /// **'メニュー検索'**
  String get menuSearchPageTitle;

  /// No description provided for @preferenceSearchPageTitle.
  ///
  /// In ja, this message translates to:
  /// **'好みで検索'**
  String get preferenceSearchPageTitle;

  /// No description provided for @helpGuide.
  ///
  /// In ja, this message translates to:
  /// **'使い方ガイド'**
  String get helpGuide;

  /// No description provided for @back.
  ///
  /// In ja, this message translates to:
  /// **'戻る'**
  String get back;

  /// No description provided for @next.
  ///
  /// In ja, this message translates to:
  /// **'次へ'**
  String get next;

  /// No description provided for @done.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get done;

  /// No description provided for @mainSearchHelpTitle.
  ///
  /// In ja, this message translates to:
  /// **'日本酒検索の使い方'**
  String get mainSearchHelpTitle;

  /// No description provided for @menuSearchHelpTitle.
  ///
  /// In ja, this message translates to:
  /// **'メニュー検索の使い方'**
  String get menuSearchHelpTitle;

  /// No description provided for @myPageHelpTitle.
  ///
  /// In ja, this message translates to:
  /// **'マイページの使い方'**
  String get myPageHelpTitle;

  /// No description provided for @helpBottleFlowTitle.
  ///
  /// In ja, this message translates to:
  /// **'酒瓶検索の流れ'**
  String get helpBottleFlowTitle;

  /// No description provided for @helpBottleFlowDescription.
  ///
  /// In ja, this message translates to:
  /// **'酒瓶検索タブではカメラボタンから写真を撮影・選択できます。AIがラベルを解析し、日本酒情報を自動で取得します。解析した日本酒は保存ボタンでマイページに追加できます。'**
  String get helpBottleFlowDescription;

  /// No description provided for @helpAfterAnalysisTitle.
  ///
  /// In ja, this message translates to:
  /// **'解析が終わったら'**
  String get helpAfterAnalysisTitle;

  /// No description provided for @helpAfterAnalysisDescription.
  ///
  /// In ja, this message translates to:
  /// **'銘柄名を入力して「解析だけ」を押すと蔵元や味わいなどの詳細が表示されます。お気に入りや保存を活用して、自分だけのリストを作りましょう。'**
  String get helpAfterAnalysisDescription;

  /// No description provided for @helpMenuCaptureTitle.
  ///
  /// In ja, this message translates to:
  /// **'メニューを撮影・アップロード'**
  String get helpMenuCaptureTitle;

  /// No description provided for @helpMenuCaptureDescription.
  ///
  /// In ja, this message translates to:
  /// **'メニュー検索タブでは飲食店のメニュー写真をアップロードすると、写っている日本酒を自動でリスト化します。解析が終わるまで画面はそのままお待ちください。'**
  String get helpMenuCaptureDescription;

  /// No description provided for @helpMenuResultTitle.
  ///
  /// In ja, this message translates to:
  /// **'解析結果をチェック'**
  String get helpMenuResultTitle;

  /// No description provided for @helpMenuResultDescription.
  ///
  /// In ja, this message translates to:
  /// **'解析で取得した日本酒をタップすると蔵元や味わい、おすすめ度が表示されます。ハートでお気に入り登録、しおりでマイページに保存して飲み比べメモに活用しましょう。'**
  String get helpMenuResultDescription;

  /// No description provided for @helpSavedListTitle.
  ///
  /// In ja, this message translates to:
  /// **'保存した日本酒を一覧で確認'**
  String get helpSavedListTitle;

  /// No description provided for @helpSavedListDescription.
  ///
  /// In ja, this message translates to:
  /// **'マイページには保存した日本酒やお気に入りがまとまります。タイルをタップすると詳細やメモ、写真を編集できます。'**
  String get helpSavedListDescription;

  /// No description provided for @helpPreferenceAnalysisTitle.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りから好みを解析'**
  String get helpPreferenceAnalysisTitle;

  /// No description provided for @helpPreferenceAnalysisDescription.
  ///
  /// In ja, this message translates to:
  /// **'「お気に入り」の日本酒を元にAIがあなたの好みを解析します。解析した傾向は自分で変更することもできます。'**
  String get helpPreferenceAnalysisDescription;

  /// No description provided for @termsTitle.
  ///
  /// In ja, this message translates to:
  /// **'SAKE MIKKE利用規約'**
  String get termsTitle;

  /// No description provided for @termsAiUsage.
  ///
  /// In ja, this message translates to:
  /// **'SAKE MIKKEはGoogle LLCおよびOpenAI社が提供するAIを利用した日本酒特化型のアプリです。以下の内容に抵触する場合サービスがご利用いただけなくなる場合があります。\n\n・不必要な回数のリクエストを送る\n・生成されたデータの商用利用\n・その他Google LLCやOpenAI社が定める規約の違反'**
  String get termsAiUsage;

  /// No description provided for @termsAiDisclaimer.
  ///
  /// In ja, this message translates to:
  /// **'また、利用するAIの状況によっては応答しない、誤情報、信憑性が疑わしい情報が回答されるなどが発生する可能性がありますが、ユーザーの不都合について開発陣は一切の責任を負いません。ご了承ください。'**
  String get termsAiDisclaimer;

  /// No description provided for @termsAccount.
  ///
  /// In ja, this message translates to:
  /// **'本サービスではメールアドレスとパスワードによるログインを採用しており、不正利用が疑われる場合には機能の制限またはご利用を停止させていただくことがあります。'**
  String get termsAccount;

  /// No description provided for @termsContentPolicy.
  ///
  /// In ja, this message translates to:
  /// **'ユーザーは以下のような不適切な写真や情報を投稿できません。\n\n・人物が写っている写真\n・暴力、脅迫、差別、ハラスメントなどの表現\n・性的内容（アルコール関連を除く）\n・著作権その他の知的財産権を侵害する内容\n・その他、当社が不適切と判断する内容\n\n本アプリではAIによって酒瓶以外の写真は投稿できない仕組みを採用していますが、不適切な投稿が確認された場合は投稿の非表示や削除を行うことがあります。'**
  String get termsContentPolicy;

  /// No description provided for @termsServiceAvailability.
  ///
  /// In ja, this message translates to:
  /// **'運営上の都合により予告なくサービスを停止・終了する場合があり、その際はサーバーに保存された解析画像や各種データが消去されることがあります。重要なデータは必ずご自身でも保管してください。'**
  String get termsServiceAvailability;

  /// No description provided for @termsClosing.
  ///
  /// In ja, this message translates to:
  /// **'以上をご承諾の上、SAKE MIKKEを楽しく使っていただけたらと思います。'**
  String get termsClosing;

  /// No description provided for @sakeTrivia.
  ///
  /// In ja, this message translates to:
  /// **'SAKE豆知識'**
  String get sakeTrivia;

  /// No description provided for @triviaLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'豆知識の読み込みに失敗しました'**
  String get triviaLoadFailed;

  /// No description provided for @triviaQuestionFallback.
  ///
  /// In ja, this message translates to:
  /// **'この豆知識って何？'**
  String get triviaQuestionFallback;

  /// No description provided for @triviaTailOne.
  ///
  /// In ja, this message translates to:
  /// **'覚えておくと注文のときにちょっと通っぽく語れるんだ。'**
  String get triviaTailOne;

  /// No description provided for @triviaTailTwo.
  ///
  /// In ja, this message translates to:
  /// **'知っているとペアリングの幅がぐっと広がるんだよね。'**
  String get triviaTailTwo;

  /// No description provided for @triviaTailThree.
  ///
  /// In ja, this message translates to:
  /// **'友だちに披露すると話のタネとして盛り上がるよ。'**
  String get triviaTailThree;

  /// No description provided for @triviaTailFour.
  ///
  /// In ja, this message translates to:
  /// **'蔵見学や試飲会で自信を持って語れる小ネタなんだ。'**
  String get triviaTailFour;

  /// No description provided for @triviaTailFive.
  ///
  /// In ja, this message translates to:
  /// **'頭の片隅に入れておくと日本酒選びがもっと楽しくなるんだ。'**
  String get triviaTailFive;

  /// No description provided for @everyoneSake.
  ///
  /// In ja, this message translates to:
  /// **'みんなの日本酒'**
  String get everyoneSake;

  /// No description provided for @publicTimelineEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだタイムラインには保存酒がありません。\nほかのユーザーが保存するとここに表示されます。'**
  String get publicTimelineEmpty;

  /// No description provided for @myPosts.
  ///
  /// In ja, this message translates to:
  /// **'自分のタイムライン投稿'**
  String get myPosts;

  /// No description provided for @myPostsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだタイムラインに公開した投稿がありません。\nお気に入りのお酒をシェアしてみましょう。'**
  String get myPostsEmpty;

  /// No description provided for @understood.
  ///
  /// In ja, this message translates to:
  /// **'了解'**
  String get understood;

  /// No description provided for @envyTutorialTitle.
  ///
  /// In ja, this message translates to:
  /// **'「うらやま」を送ってみよう'**
  String get envyTutorialTitle;

  /// No description provided for @envyTutorialDescription.
  ///
  /// In ja, this message translates to:
  /// **'気になった羨ましい日本酒に気軽Goodを送ろう！\n匿名だから気にせずどんどん押してね。'**
  String get envyTutorialDescription;

  /// No description provided for @timelineLoginTitle.
  ///
  /// In ja, this message translates to:
  /// **'ログインでさらに楽しもう'**
  String get timelineLoginTitle;

  /// No description provided for @timelineLoginMessage.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインから保存・お気に入り・うらやま・報告するにはログインが必要です。'**
  String get timelineLoginMessage;

  /// No description provided for @rankingLoginMessage.
  ///
  /// In ja, this message translates to:
  /// **'ランキングからうらやまを送るにはログインが必要です。'**
  String get rankingLoginMessage;

  /// No description provided for @dataFetchFailed.
  ///
  /// In ja, this message translates to:
  /// **'データの取得に失敗しました。通信環境をご確認ください。'**
  String get dataFetchFailed;

  /// No description provided for @reload.
  ///
  /// In ja, this message translates to:
  /// **'再読み込み'**
  String get reload;

  /// No description provided for @envySent.
  ///
  /// In ja, this message translates to:
  /// **'うらやまを送信しました！'**
  String get envySent;

  /// No description provided for @envySendFailed.
  ///
  /// In ja, this message translates to:
  /// **'うらやまの送信に失敗しました。通信環境をご確認ください。'**
  String get envySendFailed;

  /// No description provided for @envyAlready.
  ///
  /// In ja, this message translates to:
  /// **'すでにうらやま済みです！'**
  String get envyAlready;

  /// No description provided for @reportAccepted.
  ///
  /// In ja, this message translates to:
  /// **'ありがとうございました。報告を受け付けました。'**
  String get reportAccepted;

  /// No description provided for @reportAlready.
  ///
  /// In ja, this message translates to:
  /// **'この投稿は既に報告済みです。'**
  String get reportAlready;

  /// No description provided for @reportFailed.
  ///
  /// In ja, this message translates to:
  /// **'報告に失敗しました。通信環境をご確認ください。'**
  String get reportFailed;

  /// No description provided for @refresh.
  ///
  /// In ja, this message translates to:
  /// **'更新'**
  String get refresh;

  /// No description provided for @envyRankingTitle.
  ///
  /// In ja, this message translates to:
  /// **'羨ましい日本酒ランキング'**
  String get envyRankingTitle;

  /// No description provided for @envyRankingSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'うらやまが多い投稿ベスト20をチェック'**
  String get envyRankingSubtitle;

  /// No description provided for @tasteLabel.
  ///
  /// In ja, this message translates to:
  /// **'味わい: {taste}'**
  String tasteLabel(String taste);

  /// No description provided for @readMore.
  ///
  /// In ja, this message translates to:
  /// **'続きを読む'**
  String get readMore;

  /// No description provided for @anonymousUser.
  ///
  /// In ja, this message translates to:
  /// **'名無しユーザー'**
  String get anonymousUser;

  /// No description provided for @reportPostTitle.
  ///
  /// In ja, this message translates to:
  /// **'投稿を報告しますか？'**
  String get reportPostTitle;

  /// No description provided for @reportPostDescription.
  ///
  /// In ja, this message translates to:
  /// **'問題のある投稿として運営に報告します。よろしいですか？'**
  String get reportPostDescription;

  /// No description provided for @no.
  ///
  /// In ja, this message translates to:
  /// **'いいえ'**
  String get no;

  /// No description provided for @yes.
  ///
  /// In ja, this message translates to:
  /// **'はい'**
  String get yes;

  /// No description provided for @rankingEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだランキングを表示できる投稿がありません。'**
  String get rankingEmpty;

  /// No description provided for @rankingFetchFailed.
  ///
  /// In ja, this message translates to:
  /// **'ランキングを取得できませんでした。時間をおいて再度お試しください。'**
  String get rankingFetchFailed;

  /// No description provided for @ownPostsLoginRequired.
  ///
  /// In ja, this message translates to:
  /// **'自分の投稿を表示するにはログインしてください。'**
  String get ownPostsLoginRequired;

  /// No description provided for @sessionExpired.
  ///
  /// In ja, this message translates to:
  /// **'認証の有効期限が切れました。再度ログインしてください。'**
  String get sessionExpired;

  /// No description provided for @timelineLoginRequired.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインを表示するにはログインしてください。'**
  String get timelineLoginRequired;

  /// No description provided for @preferenceSweet.
  ///
  /// In ja, this message translates to:
  /// **'甘口'**
  String get preferenceSweet;

  /// No description provided for @preferenceDry.
  ///
  /// In ja, this message translates to:
  /// **'辛口'**
  String get preferenceDry;

  /// No description provided for @preferenceClean.
  ///
  /// In ja, this message translates to:
  /// **'スッキリ'**
  String get preferenceClean;

  /// No description provided for @preferenceFruity.
  ///
  /// In ja, this message translates to:
  /// **'フルーティ'**
  String get preferenceFruity;

  /// No description provided for @preferenceNigori.
  ///
  /// In ja, this message translates to:
  /// **'にごり'**
  String get preferenceNigori;

  /// No description provided for @preferenceSparkling.
  ///
  /// In ja, this message translates to:
  /// **'微発泡'**
  String get preferenceSparkling;

  /// No description provided for @preferenceAcidic.
  ///
  /// In ja, this message translates to:
  /// **'酸味'**
  String get preferenceAcidic;

  /// No description provided for @favoriteSakeQuestion.
  ///
  /// In ja, this message translates to:
  /// **'どんな日本酒が好き？'**
  String get favoriteSakeQuestion;

  /// No description provided for @selectPreferenceFeatures.
  ///
  /// In ja, this message translates to:
  /// **'好みの特徴を選んでください（複数選択可）'**
  String get selectPreferenceFeatures;

  /// No description provided for @selectAtLeastOne.
  ///
  /// In ja, this message translates to:
  /// **'少なくとも1つは選択してください'**
  String get selectAtLeastOne;

  /// No description provided for @preferencesChangeAnytime.
  ///
  /// In ja, this message translates to:
  /// **'マイページからいつでも変更できます！'**
  String get preferencesChangeAnytime;

  /// No description provided for @betaVersion.
  ///
  /// In ja, this message translates to:
  /// **'ベータ版 {version}'**
  String betaVersion(String version);

  /// No description provided for @noBottleImages.
  ///
  /// In ja, this message translates to:
  /// **'保存された酒瓶画像はありません'**
  String get noBottleImages;

  /// No description provided for @captureBottleHint.
  ///
  /// In ja, this message translates to:
  /// **'酒瓶検索で画像を撮影してみましょう'**
  String get captureBottleHint;

  /// No description provided for @errorOccurred.
  ///
  /// In ja, this message translates to:
  /// **'エラーが発生しました'**
  String get errorOccurred;

  /// No description provided for @unknownSake.
  ///
  /// In ja, this message translates to:
  /// **'不明な酒'**
  String get unknownSake;

  /// No description provided for @capturedDate.
  ///
  /// In ja, this message translates to:
  /// **'撮影日: {date}'**
  String capturedDate(String date);

  /// No description provided for @deleteBottleImageTitle.
  ///
  /// In ja, this message translates to:
  /// **'画像を削除'**
  String get deleteBottleImageTitle;

  /// No description provided for @deleteBottleImageDescription.
  ///
  /// In ja, this message translates to:
  /// **'この酒瓶画像を削除してもよろしいですか？'**
  String get deleteBottleImageDescription;

  /// No description provided for @errorSelectImage.
  ///
  /// In ja, this message translates to:
  /// **'画像の選択に失敗しました'**
  String get errorSelectImage;

  /// No description provided for @unanalyzedBottle.
  ///
  /// In ja, this message translates to:
  /// **'未分析の酒瓶'**
  String get unanalyzedBottle;

  /// No description provided for @errorSaveBottleImage.
  ///
  /// In ja, this message translates to:
  /// **'酒瓶画像の保存に失敗しました'**
  String get errorSaveBottleImage;

  /// No description provided for @errorLoadBottleImages.
  ///
  /// In ja, this message translates to:
  /// **'酒瓶画像の読み込みに失敗しました'**
  String get errorLoadBottleImages;

  /// No description provided for @errorDeleteBottleImage.
  ///
  /// In ja, this message translates to:
  /// **'酒瓶画像の削除に失敗しました'**
  String get errorDeleteBottleImage;

  /// No description provided for @axisFruity.
  ///
  /// In ja, this message translates to:
  /// **'フルーティ'**
  String get axisFruity;

  /// No description provided for @axisCalm.
  ///
  /// In ja, this message translates to:
  /// **'穏やか'**
  String get axisCalm;

  /// No description provided for @axisSweetness.
  ///
  /// In ja, this message translates to:
  /// **'甘味'**
  String get axisSweetness;

  /// No description provided for @axisDry.
  ///
  /// In ja, this message translates to:
  /// **'辛口'**
  String get axisDry;

  /// No description provided for @axisSweet.
  ///
  /// In ja, this message translates to:
  /// **'甘口'**
  String get axisSweet;

  /// No description provided for @axisAcidity.
  ///
  /// In ja, this message translates to:
  /// **'酸味'**
  String get axisAcidity;

  /// No description provided for @axisLowAcid.
  ///
  /// In ja, this message translates to:
  /// **'低酸'**
  String get axisLowAcid;

  /// No description provided for @axisHighAcid.
  ///
  /// In ja, this message translates to:
  /// **'高酸'**
  String get axisHighAcid;

  /// No description provided for @axisUmami.
  ///
  /// In ja, this message translates to:
  /// **'旨味'**
  String get axisUmami;

  /// No description provided for @axisLight.
  ///
  /// In ja, this message translates to:
  /// **'淡麗'**
  String get axisLight;

  /// No description provided for @axisRich.
  ///
  /// In ja, this message translates to:
  /// **'濃醇'**
  String get axisRich;

  /// No description provided for @axisFinish.
  ///
  /// In ja, this message translates to:
  /// **'キレ'**
  String get axisFinish;

  /// No description provided for @axisMellow.
  ///
  /// In ja, this message translates to:
  /// **'まろやか'**
  String get axisMellow;

  /// No description provided for @axisSharp.
  ///
  /// In ja, this message translates to:
  /// **'シャープ'**
  String get axisSharp;

  /// No description provided for @axisSpiciness.
  ///
  /// In ja, this message translates to:
  /// **'辛さ'**
  String get axisSpiciness;

  /// No description provided for @axisGentle.
  ///
  /// In ja, this message translates to:
  /// **'穏やか'**
  String get axisGentle;

  /// No description provided for @axisKick.
  ///
  /// In ja, this message translates to:
  /// **'ピリッ'**
  String get axisKick;

  /// No description provided for @tasteTrendSample.
  ///
  /// In ja, this message translates to:
  /// **'好きなお酒の傾向（サンプル表示）'**
  String get tasteTrendSample;

  /// No description provided for @tasteTrend.
  ///
  /// In ja, this message translates to:
  /// **'好きなお酒の傾向'**
  String get tasteTrend;

  /// No description provided for @tasteTrendSampleDescription.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りデータがそろったら、あなた専用のチャートをここに表示します。'**
  String get tasteTrendSampleDescription;

  /// No description provided for @editTasteProfile.
  ///
  /// In ja, this message translates to:
  /// **'自分で編集'**
  String get editTasteProfile;

  /// No description provided for @editTasteProfileTitle.
  ///
  /// In ja, this message translates to:
  /// **'好きなお酒の傾向を編集'**
  String get editTasteProfileTitle;

  /// No description provided for @tasteTrendDescription.
  ///
  /// In ja, this message translates to:
  /// **'あなたの好みの傾向です。自分で調整して、マッチ度に反映できます。'**
  String get tasteTrendDescription;

  /// No description provided for @signedInUsersOnly.
  ///
  /// In ja, this message translates to:
  /// **'ログインユーザー限定'**
  String get signedInUsersOnly;

  /// No description provided for @tasteChartLoginDescription.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りの日本酒から傾向チャートを自動生成します。ログインして自分専用の分析を確認しましょう。'**
  String get tasteChartLoginDescription;

  /// No description provided for @loginToViewChart.
  ///
  /// In ja, this message translates to:
  /// **'ログインしてチャートを見る'**
  String get loginToViewChart;

  /// No description provided for @sakeDiagnosisTitle.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りからお酒診断'**
  String get sakeDiagnosisTitle;

  /// No description provided for @tasteChartUpdated.
  ///
  /// In ja, this message translates to:
  /// **'味覚チャートを更新しました！\nお気に入りを増やすとさらに精度が上がります。'**
  String get tasteChartUpdated;

  /// No description provided for @sakeDiagnosisFailed.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りのお酒から診断できませんでした。別のお酒を登録してみてください。'**
  String get sakeDiagnosisFailed;

  /// No description provided for @savePreferenceAndClose.
  ///
  /// In ja, this message translates to:
  /// **'好きな傾向に保存して閉じる'**
  String get savePreferenceAndClose;

  /// No description provided for @badges.
  ///
  /// In ja, this message translates to:
  /// **'バッジ'**
  String get badges;

  /// No description provided for @achievementWelcomeTitle.
  ///
  /// In ja, this message translates to:
  /// **'ウェルカム乾杯'**
  String get achievementWelcomeTitle;

  /// No description provided for @achievementWelcomeDescription.
  ///
  /// In ja, this message translates to:
  /// **'たくさん利用してバッジを集めましょう'**
  String get achievementWelcomeDescription;

  /// No description provided for @achievementBottleTitle.
  ///
  /// In ja, this message translates to:
  /// **'ボトルマスター'**
  String get achievementBottleTitle;

  /// No description provided for @achievementBottleDescription.
  ///
  /// In ja, this message translates to:
  /// **'酒瓶解析で日本酒の知識を深めよう'**
  String get achievementBottleDescription;

  /// No description provided for @achievementEnvyTitle.
  ///
  /// In ja, this message translates to:
  /// **'うらやまコレクター'**
  String get achievementEnvyTitle;

  /// No description provided for @achievementEnvyDescription.
  ///
  /// In ja, this message translates to:
  /// **'うらやまを集めて注目の的になろう'**
  String get achievementEnvyDescription;

  /// No description provided for @badgeComplete.
  ///
  /// In ja, this message translates to:
  /// **'コンプリート！バッジを獲得しました'**
  String get badgeComplete;

  /// No description provided for @badgeRemaining.
  ///
  /// In ja, this message translates to:
  /// **'あと{count}回で次のバッジ'**
  String badgeRemaining(int count);

  /// No description provided for @badgeStart.
  ///
  /// In ja, this message translates to:
  /// **'まずは最初の挑戦から始めてみましょう'**
  String get badgeStart;

  /// No description provided for @goldBadge.
  ///
  /// In ja, this message translates to:
  /// **'ゴールドバッジ'**
  String get goldBadge;

  /// No description provided for @silverBadge.
  ///
  /// In ja, this message translates to:
  /// **'シルバーバッジ'**
  String get silverBadge;

  /// No description provided for @bronzeBadge.
  ///
  /// In ja, this message translates to:
  /// **'ブロンズバッジ'**
  String get bronzeBadge;

  /// No description provided for @badgeNotEarned.
  ///
  /// In ja, this message translates to:
  /// **'未獲得'**
  String get badgeNotEarned;

  /// No description provided for @totalEnvyPoints.
  ///
  /// In ja, this message translates to:
  /// **'累計うらやまポイント'**
  String get totalEnvyPoints;

  /// No description provided for @mapContributionPoints.
  ///
  /// In ja, this message translates to:
  /// **'マップ貢献ポイント'**
  String get mapContributionPoints;

  /// No description provided for @mapContributionPointCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} pt'**
  String mapContributionPointCount(int count);

  /// No description provided for @mapContributionHint.
  ///
  /// In ja, this message translates to:
  /// **'店舗と日本酒の登録で10pt。同じ店舗・同じお酒は初回のみ加算されます。'**
  String get mapContributionHint;

  /// No description provided for @collectEnvy.
  ///
  /// In ja, this message translates to:
  /// **'うらやまを集めよう'**
  String get collectEnvy;

  /// No description provided for @envyEarnedCount.
  ///
  /// In ja, this message translates to:
  /// **'これまでに {count} 件のうらやまを獲得しています'**
  String envyEarnedCount(int count);

  /// No description provided for @envyShareHint.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインで共有すると仲間からうらやまが届きます'**
  String get envyShareHint;

  /// No description provided for @everyonePraises.
  ///
  /// In ja, this message translates to:
  /// **'みんなが賞賛！'**
  String get everyonePraises;

  /// No description provided for @tryCollecting.
  ///
  /// In ja, this message translates to:
  /// **'集めてみよう'**
  String get tryCollecting;

  /// No description provided for @timelineIntroTitle.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインへようこそ'**
  String get timelineIntroTitle;

  /// No description provided for @timelineIntroDescription.
  ///
  /// In ja, this message translates to:
  /// **'みんなが飲んだお酒がここにずらり。\n気になる一杯は保存して、あなただけのリストに加えましょう！'**
  String get timelineIntroDescription;

  /// No description provided for @timelineIntroEnvyHint.
  ///
  /// In ja, this message translates to:
  /// **'うらやましい日本酒は気軽に👍ボタンしてあげよう。'**
  String get timelineIntroEnvyHint;

  /// No description provided for @timelinePublishingTitle.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインへの掲載について'**
  String get timelinePublishingTitle;

  /// No description provided for @timelinePublishingDescription.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインで表示されるのは日本酒情報と1枚目の写真だけです。あなたの感想やメモなどは表示されません。ぜひみんなが日本酒を知る機会にご協力ください。'**
  String get timelinePublishingDescription;

  /// No description provided for @continueAnalysis.
  ///
  /// In ja, this message translates to:
  /// **'このまま解析'**
  String get continueAnalysis;

  /// No description provided for @removeCheck.
  ///
  /// In ja, this message translates to:
  /// **'チェックを外す'**
  String get removeCheck;

  /// No description provided for @loginToToggleAutoPost.
  ///
  /// In ja, this message translates to:
  /// **'ログインすると自動投稿を切り替えられます。'**
  String get loginToToggleAutoPost;

  /// No description provided for @autoPostUpdateFailed.
  ///
  /// In ja, this message translates to:
  /// **'自動投稿の更新に失敗しました。時間をおいて再試行してください。'**
  String get autoPostUpdateFailed;

  /// No description provided for @autoPostUpdated.
  ///
  /// In ja, this message translates to:
  /// **'Xへの自動投稿を{status}にしました。'**
  String autoPostUpdated(String status);

  /// No description provided for @statusOn.
  ///
  /// In ja, this message translates to:
  /// **'オン'**
  String get statusOn;

  /// No description provided for @statusOff.
  ///
  /// In ja, this message translates to:
  /// **'オフ'**
  String get statusOff;

  /// No description provided for @autoPostDialogTitle.
  ///
  /// In ja, this message translates to:
  /// **'Xへの自動投稿について'**
  String get autoPostDialogTitle;

  /// No description provided for @autoPostDialogDescription.
  ///
  /// In ja, this message translates to:
  /// **'写真1枚と解析結果をSAKEPEDIAのXアカウントに投稿します。ご自身のXアカウントとの連携は不要です。'**
  String get autoPostDialogDescription;

  /// No description provided for @continuePosting.
  ///
  /// In ja, this message translates to:
  /// **'このまま投稿する'**
  String get continuePosting;

  /// No description provided for @disableAutoPost.
  ///
  /// In ja, this message translates to:
  /// **'自動投稿をオフにする'**
  String get disableAutoPost;

  /// No description provided for @settings.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In ja, this message translates to:
  /// **'言語'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In ja, this message translates to:
  /// **'端末の設定に従う'**
  String get languageSystem;

  /// No description provided for @languageJapanese.
  ///
  /// In ja, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @languageEnglish.
  ///
  /// In ja, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @termsOfUse.
  ///
  /// In ja, this message translates to:
  /// **'利用規約'**
  String get termsOfUse;

  /// No description provided for @licenseInformation.
  ///
  /// In ja, this message translates to:
  /// **'ライセンス情報'**
  String get licenseInformation;

  /// No description provided for @developer.
  ///
  /// In ja, this message translates to:
  /// **'開発会社'**
  String get developer;

  /// No description provided for @cancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @saveAction.
  ///
  /// In ja, this message translates to:
  /// **'保存する'**
  String get saveAction;

  /// No description provided for @apply.
  ///
  /// In ja, this message translates to:
  /// **'適用する'**
  String get apply;

  /// No description provided for @clearFilters.
  ///
  /// In ja, this message translates to:
  /// **'絞り込みを解除'**
  String get clearFilters;

  /// No description provided for @search.
  ///
  /// In ja, this message translates to:
  /// **'検索'**
  String get search;

  /// No description provided for @close.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get close;

  /// No description provided for @unknown.
  ///
  /// In ja, this message translates to:
  /// **'不明'**
  String get unknown;

  /// No description provided for @unknownName.
  ///
  /// In ja, this message translates to:
  /// **'名称不明'**
  String get unknownName;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In ja, this message translates to:
  /// **'ご利用ありがとうございます。現在のバージョンではご利用いただけないため、ストアからアプリをアップデートしてください。'**
  String get updateRequiredMessage;

  /// No description provided for @openAppStore.
  ///
  /// In ja, this message translates to:
  /// **'App Storeを開く'**
  String get openAppStore;

  /// No description provided for @openPlayStore.
  ///
  /// In ja, this message translates to:
  /// **'Google Playを開く'**
  String get openPlayStore;

  /// No description provided for @welcomeTitle.
  ///
  /// In ja, this message translates to:
  /// **'SAKE MIKKEにようこそ！'**
  String get welcomeTitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスでログインしておくと、保存酒やお気に入りを端末間で同期できます。ログイン後に届く確認メールから認証を完了してください。'**
  String get welcomeDescription;

  /// No description provided for @welcomeFree.
  ///
  /// In ja, this message translates to:
  /// **'もちろん無料で利用可能'**
  String get welcomeFree;

  /// No description provided for @welcomeBackup.
  ///
  /// In ja, this message translates to:
  /// **'保存酒やお気に入りを自動バックアップ'**
  String get welcomeBackup;

  /// No description provided for @welcomeMoreStorage.
  ///
  /// In ja, this message translates to:
  /// **'保存できるお酒が増える！'**
  String get welcomeMoreStorage;

  /// No description provided for @loginOrRegisterWithEmail.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスでログイン・登録'**
  String get loginOrRegisterWithEmail;

  /// No description provided for @continueAsGuest.
  ///
  /// In ja, this message translates to:
  /// **'今はログインせずに使う'**
  String get continueAsGuest;

  /// No description provided for @loginLaterHint.
  ///
  /// In ja, this message translates to:
  /// **'あとからマイページでもログインできます。'**
  String get loginLaterHint;

  /// No description provided for @loginBenefitsTitle.
  ///
  /// In ja, this message translates to:
  /// **'ログインでさらに便利に'**
  String get loginBenefitsTitle;

  /// No description provided for @loginBenefitsDescription.
  ///
  /// In ja, this message translates to:
  /// **'登録なしでも利用できますが、ログインすると保存数が増え、保存酒リストのバックアップや端末間同期が利用できます。'**
  String get loginBenefitsDescription;

  /// No description provided for @userFallbackName.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー'**
  String get userFallbackName;

  /// No description provided for @signedIn.
  ///
  /// In ja, this message translates to:
  /// **'ログイン中'**
  String get signedIn;

  /// No description provided for @helloUser.
  ///
  /// In ja, this message translates to:
  /// **'こんにちは{name}さん！'**
  String helloUser(String name);

  /// No description provided for @authPageTitle.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスでログイン・登録'**
  String get authPageTitle;

  /// No description provided for @signIn.
  ///
  /// In ja, this message translates to:
  /// **'ログイン'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In ja, this message translates to:
  /// **'新規登録'**
  String get signUp;

  /// No description provided for @signInAction.
  ///
  /// In ja, this message translates to:
  /// **'ログインする'**
  String get signInAction;

  /// No description provided for @signUpAction.
  ///
  /// In ja, this message translates to:
  /// **'登録する'**
  String get signUpAction;

  /// No description provided for @signInDescription.
  ///
  /// In ja, this message translates to:
  /// **'登録済みのメールアドレスとパスワードでログインします。パスワードを忘れた場合は再設定メールを送信できます。'**
  String get signInDescription;

  /// No description provided for @signUpDescription.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスとパスワードを設定してアカウントを作成できます。登録後は同じ情報でログインできます。'**
  String get signUpDescription;

  /// No description provided for @emailAddress.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレス'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In ja, this message translates to:
  /// **'パスワード'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In ja, this message translates to:
  /// **'パスワード（確認用）'**
  String get confirmPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In ja, this message translates to:
  /// **'パスワードをお忘れの方はこちら'**
  String get forgotPassword;

  /// No description provided for @guestUseAvailable.
  ///
  /// In ja, this message translates to:
  /// **'登録しなくてもアプリをご利用いただけます。'**
  String get guestUseAvailable;

  /// No description provided for @passwordMismatch.
  ///
  /// In ja, this message translates to:
  /// **'確認用パスワードが一致しません。'**
  String get passwordMismatch;

  /// No description provided for @passwordResetSent.
  ///
  /// In ja, this message translates to:
  /// **'パスワード再設定メールを送信しました。迷惑メールフォルダもご確認ください。'**
  String get passwordResetSent;

  /// No description provided for @verificationEmailSent.
  ///
  /// In ja, this message translates to:
  /// **'確認メールを送信しました。迷惑メールもご確認ください。メール内のリンクから認証を完了し、再度ログインしてください。'**
  String get verificationEmailSent;

  /// No description provided for @passwordResetEmailSent.
  ///
  /// In ja, this message translates to:
  /// **'パスワード再設定用のメールを送信しました。'**
  String get passwordResetEmailSent;

  /// No description provided for @loginCompleted.
  ///
  /// In ja, this message translates to:
  /// **'ログインしました。'**
  String get loginCompleted;

  /// No description provided for @logoutCompleted.
  ///
  /// In ja, this message translates to:
  /// **'ログアウトしました。'**
  String get logoutCompleted;

  /// No description provided for @withdrawalAccepted.
  ///
  /// In ja, this message translates to:
  /// **'退会処理を受け付けました。'**
  String get withdrawalAccepted;

  /// No description provided for @withdrawalAcceptedNotice.
  ///
  /// In ja, this message translates to:
  /// **'画像が多い場合、削除まで時間がかかることがあります。アプリを閉じても処理は続きます。'**
  String get withdrawalAcceptedNotice;

  /// No description provided for @withdrawalUnconfirmed.
  ///
  /// In ja, this message translates to:
  /// **'退会処理の受付を確認できませんでした。通信状況をご確認ください。'**
  String get withdrawalUnconfirmed;

  /// No description provided for @accountDeleted.
  ///
  /// In ja, this message translates to:
  /// **'アカウントを削除しました。'**
  String get accountDeleted;

  /// No description provided for @accountDeletedLocalDataNotice.
  ///
  /// In ja, this message translates to:
  /// **'調べた履歴や一部の画像、ログインせずに集めた酒印は、退会後もお使いの端末に残る場合があります。アプリをアンインストールすると、このアプリ内に残ったデータを削除できます。\n\n端末の「写真」や「ギャラリー」に保存した画像は残ります。'**
  String get accountDeletedLocalDataNotice;

  /// No description provided for @nicknameUpdated.
  ///
  /// In ja, this message translates to:
  /// **'ニックネームを更新しました。'**
  String get nicknameUpdated;

  /// No description provided for @accountSettings.
  ///
  /// In ja, this message translates to:
  /// **'アカウント設定'**
  String get accountSettings;

  /// No description provided for @notSet.
  ///
  /// In ja, this message translates to:
  /// **'未設定'**
  String get notSet;

  /// No description provided for @nickname.
  ///
  /// In ja, this message translates to:
  /// **'ニックネーム'**
  String get nickname;

  /// No description provided for @nicknameHint.
  ///
  /// In ja, this message translates to:
  /// **'例）日本酒好き太郎'**
  String get nicknameHint;

  /// No description provided for @saveNickname.
  ///
  /// In ja, this message translates to:
  /// **'ニックネームを保存'**
  String get saveNickname;

  /// No description provided for @errorEnterNickname.
  ///
  /// In ja, this message translates to:
  /// **'ニックネームを入力してください。'**
  String get errorEnterNickname;

  /// No description provided for @errorNicknameLength.
  ///
  /// In ja, this message translates to:
  /// **'ニックネームは10文字以内で入力してください。'**
  String get errorNicknameLength;

  /// No description provided for @errorNicknameUpdate.
  ///
  /// In ja, this message translates to:
  /// **'ニックネームの更新に失敗しました。時間をおいて再度お試しください。'**
  String get errorNicknameUpdate;

  /// No description provided for @updating.
  ///
  /// In ja, this message translates to:
  /// **'更新中...'**
  String get updating;

  /// No description provided for @changeIcon.
  ///
  /// In ja, this message translates to:
  /// **'アイコンを変更'**
  String get changeIcon;

  /// No description provided for @iconUpdated.
  ///
  /// In ja, this message translates to:
  /// **'アイコンを更新しました。'**
  String get iconUpdated;

  /// No description provided for @errorIconUpdate.
  ///
  /// In ja, this message translates to:
  /// **'アイコンの更新に失敗しました。時間をおいて再度お試しください。'**
  String get errorIconUpdate;

  /// No description provided for @selectFromPhotoLibrary.
  ///
  /// In ja, this message translates to:
  /// **'フォトライブラリから選択'**
  String get selectFromPhotoLibrary;

  /// No description provided for @emailChangeUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'※ 現在アプリ内でメールアドレスの変更はできません。'**
  String get emailChangeUnavailable;

  /// No description provided for @signingOut.
  ///
  /// In ja, this message translates to:
  /// **'ログアウト中...'**
  String get signingOut;

  /// No description provided for @signOut.
  ///
  /// In ja, this message translates to:
  /// **'ログアウト'**
  String get signOut;

  /// No description provided for @accountDeletion.
  ///
  /// In ja, this message translates to:
  /// **'アカウント削除'**
  String get accountDeletion;

  /// No description provided for @accountDeletionConfirmation.
  ///
  /// In ja, this message translates to:
  /// **'アカウント削除の確認'**
  String get accountDeletionConfirmation;

  /// No description provided for @accountDeletionWarning.
  ///
  /// In ja, this message translates to:
  /// **'アカウントを削除すると、保存酒・お気に入り・嗜好設定などのデータはすべて削除されます。削除後は元に戻せません。'**
  String get accountDeletionWarning;

  /// No description provided for @accountDeletionWarningShort.
  ///
  /// In ja, this message translates to:
  /// **'アカウントを削除すると、保存酒・お気に入り・嗜好設定などのデータはすべて削除されます。'**
  String get accountDeletionWarningShort;

  /// No description provided for @enterPasswordToConfirm.
  ///
  /// In ja, this message translates to:
  /// **'確認のため、パスワードを入力してください。'**
  String get enterPasswordToConfirm;

  /// No description provided for @deleteAction.
  ///
  /// In ja, this message translates to:
  /// **'削除する'**
  String get deleteAction;

  /// No description provided for @deleteAccountAction.
  ///
  /// In ja, this message translates to:
  /// **'アカウントを削除する'**
  String get deleteAccountAction;

  /// No description provided for @nameSearch.
  ///
  /// In ja, this message translates to:
  /// **'名前で検索'**
  String get nameSearch;

  /// No description provided for @bottleSearch.
  ///
  /// In ja, this message translates to:
  /// **'酒瓶検索'**
  String get bottleSearch;

  /// No description provided for @sakeName.
  ///
  /// In ja, this message translates to:
  /// **'日本酒名'**
  String get sakeName;

  /// No description provided for @enterSakeName.
  ///
  /// In ja, this message translates to:
  /// **'日本酒名を入力'**
  String get enterSakeName;

  /// No description provided for @sakeType.
  ///
  /// In ja, this message translates to:
  /// **'種類'**
  String get sakeType;

  /// No description provided for @enterOptionalSakeType.
  ///
  /// In ja, this message translates to:
  /// **'種類を入力（任意）'**
  String get enterOptionalSakeType;

  /// No description provided for @selectBottleImage.
  ///
  /// In ja, this message translates to:
  /// **'日本酒のラベルや瓶の画像を選択してください'**
  String get selectBottleImage;

  /// No description provided for @tapToSelectImage.
  ///
  /// In ja, this message translates to:
  /// **'タップして画像を選択'**
  String get tapToSelectImage;

  /// No description provided for @takePhoto.
  ///
  /// In ja, this message translates to:
  /// **'カメラで撮影'**
  String get takePhoto;

  /// No description provided for @shareToTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインにも表示する'**
  String get shareToTimeline;

  /// No description provided for @onlyFirstImageShared.
  ///
  /// In ja, this message translates to:
  /// **'画像は1枚目だけ共有されます。'**
  String get onlyFirstImageShared;

  /// No description provided for @autoPostToX.
  ///
  /// In ja, this message translates to:
  /// **'Xに自動投稿'**
  String get autoPostToX;

  /// No description provided for @scanPostToX.
  ///
  /// In ja, this message translates to:
  /// **'Xにも投稿する'**
  String get scanPostToX;

  /// No description provided for @scanPostToXDescription.
  ///
  /// In ja, this message translates to:
  /// **'「詳細を見る」で写真1枚と解析結果をSAKEPEDIAのXに投稿します。このチェックでON／OFFできます。'**
  String get scanPostToXDescription;

  /// No description provided for @autoPostToXDescription.
  ///
  /// In ja, this message translates to:
  /// **'写真と解析結果をSAKEPEDIAのXに投稿します。このチェックでON／OFFできます。'**
  String get autoPostToXDescription;

  /// No description provided for @loginToChangeSetting.
  ///
  /// In ja, this message translates to:
  /// **'ログインすると設定を変更できます。'**
  String get loginToChangeSetting;

  /// No description provided for @loadingAutoPostSetting.
  ///
  /// In ja, this message translates to:
  /// **'自動投稿の設定を取得中です...'**
  String get loadingAutoPostSetting;

  /// No description provided for @updatingSetting.
  ///
  /// In ja, this message translates to:
  /// **'設定を更新中...'**
  String get updatingSetting;

  /// No description provided for @analyzeAndSave.
  ///
  /// In ja, this message translates to:
  /// **'解析して保存'**
  String get analyzeAndSave;

  /// No description provided for @analyzeOnly.
  ///
  /// In ja, this message translates to:
  /// **'解析だけ'**
  String get analyzeOnly;

  /// No description provided for @analyzingWithAd.
  ///
  /// In ja, this message translates to:
  /// **'解析中...広告の表示にご協力ください...'**
  String get analyzingWithAd;

  /// No description provided for @loadingSakeInfo.
  ///
  /// In ja, this message translates to:
  /// **'日本酒情報を取得しています...'**
  String get loadingSakeInfo;

  /// No description provided for @aiAnalysisResult.
  ///
  /// In ja, this message translates to:
  /// **'AIの解析結果'**
  String get aiAnalysisResult;

  /// No description provided for @tryBackLabelHint.
  ///
  /// In ja, this message translates to:
  /// **'裏のラベルなら解析できるかもしれません。'**
  String get tryBackLabelHint;

  /// No description provided for @saveSake.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get saveSake;

  /// No description provided for @removeSavedSake.
  ///
  /// In ja, this message translates to:
  /// **'保存を解除'**
  String get removeSavedSake;

  /// No description provided for @savedToMyPage.
  ///
  /// In ja, this message translates to:
  /// **'マイページに保存しました！'**
  String get savedToMyPage;

  /// No description provided for @favorite.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り'**
  String get favorite;

  /// No description provided for @removeFavorite.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り解除'**
  String get removeFavorite;

  /// No description provided for @unknownType.
  ///
  /// In ja, this message translates to:
  /// **'種類不明'**
  String get unknownType;

  /// No description provided for @loadingDetails.
  ///
  /// In ja, this message translates to:
  /// **'詳細情報を取得中...'**
  String get loadingDetails;

  /// No description provided for @detailsUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'詳細情報を取得できませんでした'**
  String get detailsUnavailable;

  /// No description provided for @expand.
  ///
  /// In ja, this message translates to:
  /// **'展開'**
  String get expand;

  /// No description provided for @highlyRecommended.
  ///
  /// In ja, this message translates to:
  /// **'超おすすめ！'**
  String get highlyRecommended;

  /// No description provided for @recommended.
  ///
  /// In ja, this message translates to:
  /// **'おすすめ！'**
  String get recommended;

  /// No description provided for @goodSake.
  ///
  /// In ja, this message translates to:
  /// **'良い日本酒'**
  String get goodSake;

  /// No description provided for @characteristics.
  ///
  /// In ja, this message translates to:
  /// **'特徴'**
  String get characteristics;

  /// No description provided for @brewery.
  ///
  /// In ja, this message translates to:
  /// **'蔵元'**
  String get brewery;

  /// No description provided for @sakeMeterValue.
  ///
  /// In ja, this message translates to:
  /// **'日本酒度'**
  String get sakeMeterValue;

  /// No description provided for @searchByType.
  ///
  /// In ja, this message translates to:
  /// **'タイプ別検索'**
  String get searchByType;

  /// No description provided for @sweet.
  ///
  /// In ja, this message translates to:
  /// **'甘口'**
  String get sweet;

  /// No description provided for @dry.
  ///
  /// In ja, this message translates to:
  /// **'辛口'**
  String get dry;

  /// No description provided for @savedSake.
  ///
  /// In ja, this message translates to:
  /// **'保存酒'**
  String get savedSake;

  /// No description provided for @savedSakeEmpty.
  ///
  /// In ja, this message translates to:
  /// **'保存した日本酒はまだありません。'**
  String get savedSakeEmpty;

  /// No description provided for @savedSakeEmptyHint.
  ///
  /// In ja, this message translates to:
  /// **'まだ保存したお酒はありません。\nメニュー検索からブックマークしてみましょう！'**
  String get savedSakeEmptyHint;

  /// No description provided for @sort.
  ///
  /// In ja, this message translates to:
  /// **'並び替え'**
  String get sort;

  /// No description provided for @gridView.
  ///
  /// In ja, this message translates to:
  /// **'グリッド表示'**
  String get gridView;

  /// No description provided for @listView.
  ///
  /// In ja, this message translates to:
  /// **'リスト表示'**
  String get listView;

  /// No description provided for @filterByTag.
  ///
  /// In ja, this message translates to:
  /// **'タグで絞り込む'**
  String get filterByTag;

  /// No description provided for @noAvailableTags.
  ///
  /// In ja, this message translates to:
  /// **'利用可能なタグがまだありません。'**
  String get noAvailableTags;

  /// No description provided for @savedSakeLimit.
  ///
  /// In ja, this message translates to:
  /// **'保存酒は{count}件まで保存できます。不要な保存酒を削除してください。'**
  String savedSakeLimit(int count);

  /// No description provided for @removedFromSaved.
  ///
  /// In ja, this message translates to:
  /// **'{name} を保存リストから削除しました'**
  String removedFromSaved(String name);

  /// No description provided for @sakeDetails.
  ///
  /// In ja, this message translates to:
  /// **'日本酒詳細'**
  String get sakeDetails;

  /// No description provided for @price.
  ///
  /// In ja, this message translates to:
  /// **'価格'**
  String get price;

  /// No description provided for @recommendationScore.
  ///
  /// In ja, this message translates to:
  /// **'おすすめ度'**
  String get recommendationScore;

  /// No description provided for @tasteAndFeatures.
  ///
  /// In ja, this message translates to:
  /// **'テイスト・特徴'**
  String get tasteAndFeatures;

  /// No description provided for @description.
  ///
  /// In ja, this message translates to:
  /// **'説明'**
  String get description;

  /// No description provided for @basicInformation.
  ///
  /// In ja, this message translates to:
  /// **'基本情報'**
  String get basicInformation;

  /// No description provided for @noDetailedInformation.
  ///
  /// In ja, this message translates to:
  /// **'詳細情報が登録されていません。'**
  String get noDetailedInformation;

  /// No description provided for @processing.
  ///
  /// In ja, this message translates to:
  /// **'処理中…'**
  String get processing;

  /// No description provided for @savedDate.
  ///
  /// In ja, this message translates to:
  /// **'保存日 {date}'**
  String savedDate(String date);

  /// No description provided for @syncedToServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーに保存済み'**
  String get syncedToServer;

  /// No description provided for @localOnly.
  ///
  /// In ja, this message translates to:
  /// **'未同期（この端末にのみ保存されています）'**
  String get localOnly;

  /// No description provided for @notSynced.
  ///
  /// In ja, this message translates to:
  /// **'未同期'**
  String get notSynced;

  /// No description provided for @consumedAt.
  ///
  /// In ja, this message translates to:
  /// **'飲んだ場所・買った場所: {place}'**
  String consumedAt(String place);

  /// No description provided for @noMatchingTags.
  ///
  /// In ja, this message translates to:
  /// **'選択中のタグに該当するお酒がありません。'**
  String get noMatchingTags;

  /// No description provided for @syncToServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーへ同期'**
  String get syncToServer;

  /// No description provided for @manualNameSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'名前を手動で検索可能です'**
  String get manualNameSearchHint;

  /// No description provided for @reanalyze.
  ///
  /// In ja, this message translates to:
  /// **'再解析'**
  String get reanalyze;

  /// No description provided for @change.
  ///
  /// In ja, this message translates to:
  /// **'変更'**
  String get change;

  /// No description provided for @loginToReanalyze.
  ///
  /// In ja, this message translates to:
  /// **'ログインすると再解析できます'**
  String get loginToReanalyze;

  /// No description provided for @loginToReanalyzeAfterRename.
  ///
  /// In ja, this message translates to:
  /// **'ログインすると名前変更後に再解析できます'**
  String get loginToReanalyzeAfterRename;

  /// No description provided for @memo.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get memo;

  /// No description provided for @memoFilterHint.
  ///
  /// In ja, this message translates to:
  /// **'設定しておくと一覧でフィルタリングできます。'**
  String get memoFilterHint;

  /// No description provided for @impressionLabel.
  ///
  /// In ja, this message translates to:
  /// **'感想（200文字まで）'**
  String get impressionLabel;

  /// No description provided for @impressionHint.
  ///
  /// In ja, this message translates to:
  /// **'味わいや香りの印象を記録しましょう'**
  String get impressionHint;

  /// No description provided for @placeConsumed.
  ///
  /// In ja, this message translates to:
  /// **'飲んだ場所・買った場所'**
  String get placeConsumed;

  /// No description provided for @registeredShop.
  ///
  /// In ja, this message translates to:
  /// **'登録店舗：{shop}'**
  String registeredShop(String shop);

  /// No description provided for @placeConsumedHint.
  ///
  /// In ja, this message translates to:
  /// **'タップで店舗の候補から登録！'**
  String get placeConsumedHint;

  /// No description provided for @addConsumedPlace.
  ///
  /// In ja, this message translates to:
  /// **'店舗を登録'**
  String get addConsumedPlace;

  /// No description provided for @changeConsumedPlace.
  ///
  /// In ja, this message translates to:
  /// **'登録店舗を変更'**
  String get changeConsumedPlace;

  /// No description provided for @shopContributionNotice.
  ///
  /// In ja, this message translates to:
  /// **'店舗を選ぶと、この店舗と日本酒、撮影した写真が匿名でマップに登録されます。初回登録で10ptを獲得します。'**
  String get shopContributionNotice;

  /// No description provided for @findPlaceNearby.
  ///
  /// In ja, this message translates to:
  /// **'近くで探す'**
  String get findPlaceNearby;

  /// No description provided for @findPlaceByName.
  ///
  /// In ja, this message translates to:
  /// **'名前で探す'**
  String get findPlaceByName;

  /// No description provided for @placeNameSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'店名・施設名を入力'**
  String get placeNameSearchHint;

  /// No description provided for @searchingNearbyPlaces.
  ///
  /// In ja, this message translates to:
  /// **'現在地付近を検索しています…'**
  String get searchingNearbyPlaces;

  /// No description provided for @searchingPlaces.
  ///
  /// In ja, this message translates to:
  /// **'場所を検索しています…'**
  String get searchingPlaces;

  /// No description provided for @noNearbyPlaces.
  ///
  /// In ja, this message translates to:
  /// **'近くに候補が見つかりませんでした'**
  String get noNearbyPlaces;

  /// No description provided for @noPlaceResults.
  ///
  /// In ja, this message translates to:
  /// **'一致する場所が見つかりませんでした'**
  String get noPlaceResults;

  /// No description provided for @useEnteredPlace.
  ///
  /// In ja, this message translates to:
  /// **'「{place}」を入力する'**
  String useEnteredPlace(String place);

  /// No description provided for @placeSearchFailed.
  ///
  /// In ja, this message translates to:
  /// **'店舗を検索できませんでした。時間をおいて再度お試しください。'**
  String get placeSearchFailed;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In ja, this message translates to:
  /// **'端末の位置情報をオンにしてください'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In ja, this message translates to:
  /// **'近くのお店を探すには位置情報の許可が必要です'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionPermanentlyDenied.
  ///
  /// In ja, this message translates to:
  /// **'設定画面から位置情報を許可してください'**
  String get locationPermissionPermanentlyDenied;

  /// No description provided for @openSettings.
  ///
  /// In ja, this message translates to:
  /// **'設定を開く'**
  String get openSettings;

  /// No description provided for @poweredByGoogle.
  ///
  /// In ja, this message translates to:
  /// **'Powered by Google'**
  String get poweredByGoogle;

  /// No description provided for @saveMemories.
  ///
  /// In ja, this message translates to:
  /// **'思い出も残そう'**
  String get saveMemories;

  /// No description provided for @recordPrompt.
  ///
  /// In ja, this message translates to:
  /// **'このお酒の記録を残しませんか？'**
  String get recordPrompt;

  /// No description provided for @add.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get add;

  /// No description provided for @maxThreeImages.
  ///
  /// In ja, this message translates to:
  /// **'画像は最大3枚までです'**
  String get maxThreeImages;

  /// No description provided for @syncToAddImages.
  ///
  /// In ja, this message translates to:
  /// **'サーバー同期をすると画像を追加できます'**
  String get syncToAddImages;

  /// No description provided for @memoSaved.
  ///
  /// In ja, this message translates to:
  /// **'メモを保存しました'**
  String get memoSaved;

  /// No description provided for @savingToServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーに保存中…'**
  String get savingToServer;

  /// No description provided for @savedToServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーに保存しました'**
  String get savedToServer;

  /// No description provided for @errorSaveToServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーへの保存に失敗しました。通信環境をご確認ください。'**
  String get errorSaveToServer;

  /// No description provided for @errorEnterSakeNameDetail.
  ///
  /// In ja, this message translates to:
  /// **'日本酒の名前を入力してください'**
  String get errorEnterSakeNameDetail;

  /// No description provided for @noChanges.
  ///
  /// In ja, this message translates to:
  /// **'変更された内容がありません'**
  String get noChanges;

  /// No description provided for @nameSaved.
  ///
  /// In ja, this message translates to:
  /// **'名前を保存しました'**
  String get nameSaved;

  /// No description provided for @reanalyzing.
  ///
  /// In ja, this message translates to:
  /// **'再解析中…'**
  String get reanalyzing;

  /// No description provided for @reanalyzeCompleted.
  ///
  /// In ja, this message translates to:
  /// **'再解析が完了しました'**
  String get reanalyzeCompleted;

  /// No description provided for @errorReanalyze.
  ///
  /// In ja, this message translates to:
  /// **'再解析に失敗しました。通信環境をご確認のうえ再度お試しください。'**
  String get errorReanalyze;

  /// No description provided for @syncingWithServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーと同期中…'**
  String get syncingWithServer;

  /// No description provided for @syncedWithServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーと同期しました！'**
  String get syncedWithServer;

  /// No description provided for @errorSync.
  ///
  /// In ja, this message translates to:
  /// **'同期に失敗しました。通信環境をご確認のうえ再度お試しください。'**
  String get errorSync;

  /// No description provided for @imageAdded.
  ///
  /// In ja, this message translates to:
  /// **'画像を追加しました'**
  String get imageAdded;

  /// No description provided for @deleteImageConfirmation.
  ///
  /// In ja, this message translates to:
  /// **'画像を削除しますか？'**
  String get deleteImageConfirmation;

  /// No description provided for @deleteImageDescription.
  ///
  /// In ja, this message translates to:
  /// **'この画像をリストから削除します。'**
  String get deleteImageDescription;

  /// No description provided for @deleteImage.
  ///
  /// In ja, this message translates to:
  /// **'画像を削除'**
  String get deleteImage;

  /// No description provided for @imageDeleted.
  ///
  /// In ja, this message translates to:
  /// **'画像を削除しました'**
  String get imageDeleted;

  /// No description provided for @errorImageAdd.
  ///
  /// In ja, this message translates to:
  /// **'画像の追加に失敗しました'**
  String get errorImageAdd;

  /// No description provided for @errorImageDelete.
  ///
  /// In ja, this message translates to:
  /// **'画像の削除に失敗しました'**
  String get errorImageDelete;

  /// No description provided for @addedToFavorites.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りに追加しました'**
  String get addedToFavorites;

  /// No description provided for @removedFromFavoritesToast.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りから削除しました'**
  String get removedFromFavoritesToast;

  /// No description provided for @missingSavedIdReanalyze.
  ///
  /// In ja, this message translates to:
  /// **'保存IDが未設定のため再解析は利用できません'**
  String get missingSavedIdReanalyze;

  /// No description provided for @errorVisibilityUpdate.
  ///
  /// In ja, this message translates to:
  /// **'公開設定の更新に失敗しました。通信環境をご確認ください。'**
  String get errorVisibilityUpdate;

  /// No description provided for @missingSavedIdServerSave.
  ///
  /// In ja, this message translates to:
  /// **'保存IDが未設定のためサーバー保存はできません'**
  String get missingSavedIdServerSave;

  /// No description provided for @loginForServerReanalyze.
  ///
  /// In ja, this message translates to:
  /// **'ログインするとサーバー再解析を利用できます'**
  String get loginForServerReanalyze;

  /// No description provided for @savedIdNotFound.
  ///
  /// In ja, this message translates to:
  /// **'保存IDが見つかりませんでした'**
  String get savedIdNotFound;

  /// No description provided for @syncableSavedIdNotFound.
  ///
  /// In ja, this message translates to:
  /// **'同期できる保存IDが見つかりませんでした。'**
  String get syncableSavedIdNotFound;

  /// No description provided for @savedInformationNotFound.
  ///
  /// In ja, this message translates to:
  /// **'保存情報が見つかりません'**
  String get savedInformationNotFound;

  /// No description provided for @favoriteSake.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りのお酒'**
  String get favoriteSake;

  /// No description provided for @favoriteEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだお気に入りはありません。\n日本酒を検索して♡マークを押してみましょう！'**
  String get favoriteEmpty;

  /// No description provided for @removedFromFavorites.
  ///
  /// In ja, this message translates to:
  /// **'{name} をお気に入りから削除しました'**
  String removedFromFavorites(String name);

  /// No description provided for @favoriteDiagnosis.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りからお酒診断'**
  String get favoriteDiagnosis;

  /// No description provided for @diagnosisDailyLimit.
  ///
  /// In ja, this message translates to:
  /// **'診断は1日に3回までです。時間をおいてお試しください。'**
  String get diagnosisDailyLimit;

  /// No description provided for @needMoreFavorites.
  ///
  /// In ja, this message translates to:
  /// **'もう少しお気に入りのお酒を登録してください。'**
  String get needMoreFavorites;

  /// No description provided for @tastePreferences.
  ///
  /// In ja, this message translates to:
  /// **'好きなお酒の傾向'**
  String get tastePreferences;

  /// No description provided for @tastePreferencesDescription.
  ///
  /// In ja, this message translates to:
  /// **'好みのお酒の特徴を入力すると、おすすめの日本酒を探しやすくなります。'**
  String get tastePreferencesDescription;

  /// No description provided for @tastePreferencesHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 甘口でフルーティな香りが好きです。辛すぎるのは苦手です。'**
  String get tastePreferencesHint;

  /// No description provided for @preferencesSaved.
  ///
  /// In ja, this message translates to:
  /// **'好みを保存しました'**
  String get preferencesSaved;

  /// No description provided for @menuPhotoDescription.
  ///
  /// In ja, this message translates to:
  /// **'メニューの写真をアップロードして日本酒を検索'**
  String get menuPhotoDescription;

  /// No description provided for @searchSakeFromMenu.
  ///
  /// In ja, this message translates to:
  /// **'日本酒を検索'**
  String get searchSakeFromMenu;

  /// No description provided for @detectedSake.
  ///
  /// In ja, this message translates to:
  /// **'検出された日本酒'**
  String get detectedSake;

  /// No description provided for @menuHistory.
  ///
  /// In ja, this message translates to:
  /// **'解析履歴'**
  String get menuHistory;

  /// No description provided for @noMenuHistory.
  ///
  /// In ja, this message translates to:
  /// **'解析履歴はありません'**
  String get noMenuHistory;

  /// No description provided for @pastMenuAnalysis.
  ///
  /// In ja, this message translates to:
  /// **'過去のメニュー解析'**
  String get pastMenuAnalysis;

  /// No description provided for @deleteConfirmation.
  ///
  /// In ja, this message translates to:
  /// **'削除の確認'**
  String get deleteConfirmation;

  /// No description provided for @deleteMenuHistoryConfirmation.
  ///
  /// In ja, this message translates to:
  /// **'この解析履歴を削除してもよろしいですか？'**
  String get deleteMenuHistoryConfirmation;

  /// No description provided for @delete.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get delete;

  /// No description provided for @menuPrintedName.
  ///
  /// In ja, this message translates to:
  /// **'メニュー表記：{name}'**
  String menuPrintedName(String name);

  /// No description provided for @analyzeNextMenuBatch.
  ///
  /// In ja, this message translates to:
  /// **'次の{count}件を解析'**
  String analyzeNextMenuBatch(int count);

  /// No description provided for @sakeCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件の日本酒'**
  String sakeCount(int count);

  /// No description provided for @enterStoreName.
  ///
  /// In ja, this message translates to:
  /// **'店舗名を入力'**
  String get enterStoreName;

  /// No description provided for @enterStoreNameHint.
  ///
  /// In ja, this message translates to:
  /// **'店舗名を入力してください'**
  String get enterStoreNameHint;

  /// No description provided for @preferenceSearchDescription.
  ///
  /// In ja, this message translates to:
  /// **'産地や味わいから好きな日本酒を見つけよう！'**
  String get preferenceSearchDescription;

  /// No description provided for @searchByRegion.
  ///
  /// In ja, this message translates to:
  /// **'産地で検索'**
  String get searchByRegion;

  /// No description provided for @continueInquiry.
  ///
  /// In ja, this message translates to:
  /// **'続けて問い合わせる'**
  String get continueInquiry;

  /// No description provided for @flavorGroupOne.
  ///
  /// In ja, this message translates to:
  /// **'味わい 1'**
  String get flavorGroupOne;

  /// No description provided for @flavorGroupTwo.
  ///
  /// In ja, this message translates to:
  /// **'味わい 2'**
  String get flavorGroupTwo;

  /// No description provided for @specificDesignation.
  ///
  /// In ja, this message translates to:
  /// **'特定名称ほか'**
  String get specificDesignation;

  /// No description provided for @selectRegion.
  ///
  /// In ja, this message translates to:
  /// **'産地を選択'**
  String get selectRegion;

  /// No description provided for @region.
  ///
  /// In ja, this message translates to:
  /// **'産地'**
  String get region;

  /// No description provided for @flavor.
  ///
  /// In ja, this message translates to:
  /// **'香り・印象'**
  String get flavor;

  /// No description provided for @taste.
  ///
  /// In ja, this message translates to:
  /// **'味わい'**
  String get taste;

  /// No description provided for @type.
  ///
  /// In ja, this message translates to:
  /// **'種類'**
  String get type;

  /// No description provided for @askAi.
  ///
  /// In ja, this message translates to:
  /// **'AIに質問'**
  String get askAi;

  /// No description provided for @savedLimitTitle.
  ///
  /// In ja, this message translates to:
  /// **'保存枠が上限に達しました'**
  String get savedLimitTitle;

  /// No description provided for @savedLimitMessage.
  ///
  /// In ja, this message translates to:
  /// **'無料会員登録で保存枠が増えます。\n現在の保存上限は{count}件です。\n解析前に会員登録すると無料で保存がもっとできます！'**
  String savedLimitMessage(int count);

  /// No description provided for @favoriteLimitTitle.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り枠が上限に達しました'**
  String get favoriteLimitTitle;

  /// No description provided for @favoriteLimitMessage.
  ///
  /// In ja, this message translates to:
  /// **'無料会員登録でお気に入り枠が増えます。\n現在の上限は{count}件です。\n会員登録するとお気に入りを無制限に登録できます！'**
  String favoriteLimitMessage(int count);

  /// No description provided for @goToLoginOrRegister.
  ///
  /// In ja, this message translates to:
  /// **'ログイン・登録へ'**
  String get goToLoginOrRegister;

  /// No description provided for @adConfirmation.
  ///
  /// In ja, this message translates to:
  /// **'広告視聴の確認'**
  String get adConfirmation;

  /// No description provided for @adFeatureDescription.
  ///
  /// In ja, this message translates to:
  /// **'広告を視聴すると、特別な機能が利用できます。'**
  String get adFeatureDescription;

  /// No description provided for @searchAdDescription.
  ///
  /// In ja, this message translates to:
  /// **'広告を視聴すると、日本酒情報を検索できます。広告の視聴にご協力ください。'**
  String get searchAdDescription;

  /// No description provided for @bottleAdDescription.
  ///
  /// In ja, this message translates to:
  /// **'広告を視聴すると、酒瓶を解析できます。続行しますか？'**
  String get bottleAdDescription;

  /// No description provided for @menuAdDescription.
  ///
  /// In ja, this message translates to:
  /// **'メニューから日本酒情報を解析するには広告の視聴が必要です。'**
  String get menuAdDescription;

  /// No description provided for @searchCancelled.
  ///
  /// In ja, this message translates to:
  /// **'検索をキャンセルしました。次回は広告視聴へのご協力をお願いします。'**
  String get searchCancelled;

  /// No description provided for @analysisCancelled.
  ///
  /// In ja, this message translates to:
  /// **'解析をキャンセルしました。次回は広告視聴へのご協力をお願いします。'**
  String get analysisCancelled;

  /// No description provided for @imageSaveFailed.
  ///
  /// In ja, this message translates to:
  /// **'画像の保存に失敗しました'**
  String get imageSaveFailed;

  /// No description provided for @agree.
  ///
  /// In ja, this message translates to:
  /// **'同意する'**
  String get agree;

  /// No description provided for @errorEnterEmail.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスを入力してください。'**
  String get errorEnterEmail;

  /// No description provided for @errorEnterPassword.
  ///
  /// In ja, this message translates to:
  /// **'パスワードを入力してください。'**
  String get errorEnterPassword;

  /// No description provided for @errorPasswordLength.
  ///
  /// In ja, this message translates to:
  /// **'パスワードは6文字以上で入力してください。'**
  String get errorPasswordLength;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスの形式が正しくありません。'**
  String get errorInvalidEmail;

  /// No description provided for @errorInvalidCredential.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスまたはパスワードが正しくありません。'**
  String get errorInvalidCredential;

  /// No description provided for @errorUserNotFound.
  ///
  /// In ja, this message translates to:
  /// **'該当するユーザーが見つかりません。登録済みかご確認ください。'**
  String get errorUserNotFound;

  /// No description provided for @errorEmailInUse.
  ///
  /// In ja, this message translates to:
  /// **'このメールアドレスは既に使用されています。'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In ja, this message translates to:
  /// **'より複雑なパスワードを設定してください。'**
  String get errorWeakPassword;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In ja, this message translates to:
  /// **'リクエストが集中しています。少し時間をおいてから再度お試しください。'**
  String get errorTooManyRequests;

  /// No description provided for @errorSignInFailed.
  ///
  /// In ja, this message translates to:
  /// **'ログインに失敗しました。通信環境をご確認のうえ再度お試しください。'**
  String get errorSignInFailed;

  /// No description provided for @errorSignUpFailed.
  ///
  /// In ja, this message translates to:
  /// **'登録に失敗しました。時間をおいて再度お試しください。'**
  String get errorSignUpFailed;

  /// No description provided for @errorVerificationEmailFailed.
  ///
  /// In ja, this message translates to:
  /// **'確認メールの送信に失敗しました。時間をおいて再度お試しください。'**
  String get errorVerificationEmailFailed;

  /// No description provided for @errorEmailSendFailed.
  ///
  /// In ja, this message translates to:
  /// **'メールの送信に失敗しました。通信環境をご確認のうえ再度お試しください。'**
  String get errorEmailSendFailed;

  /// No description provided for @errorSignOutFailed.
  ///
  /// In ja, this message translates to:
  /// **'ログアウトに失敗しました。時間をおいて再度お試しください。'**
  String get errorSignOutFailed;

  /// No description provided for @errorUserDisabled.
  ///
  /// In ja, this message translates to:
  /// **'このメールアドレスは利用できません。別のメールアドレスでお試しください。'**
  String get errorUserDisabled;

  /// No description provided for @errorRecentLoginRequired.
  ///
  /// In ja, this message translates to:
  /// **'安全のため再ログインが必要です。ログアウト後に再度ログインしてお試しください。'**
  String get errorRecentLoginRequired;

  /// No description provided for @errorLoginStateUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'ログイン状態を確認できませんでした。再度ログインしてお試しください。'**
  String get errorLoginStateUnavailable;

  /// No description provided for @errorAuthenticationFailed.
  ///
  /// In ja, this message translates to:
  /// **'認証に失敗しました。通信環境をご確認のうえ再度お試しください。'**
  String get errorAuthenticationFailed;

  /// No description provided for @errorAccountDeletion.
  ///
  /// In ja, this message translates to:
  /// **'アカウント削除に失敗しました。時間をおいて再度お試しください。'**
  String get errorAccountDeletion;

  /// No description provided for @errorGeneric.
  ///
  /// In ja, this message translates to:
  /// **'エラーが発生しました。お手数ですが再度お試しください。'**
  String get errorGeneric;

  /// No description provided for @errorEnterSakeName.
  ///
  /// In ja, this message translates to:
  /// **'日本酒名を入力してください'**
  String get errorEnterSakeName;

  /// No description provided for @manualSakeSearchTitle.
  ///
  /// In ja, this message translates to:
  /// **'酒名を十分に特定できませんでした'**
  String get manualSakeSearchTitle;

  /// No description provided for @manualSakeSearchDescription.
  ///
  /// In ja, this message translates to:
  /// **'「{query}」で検索し、候補から選んでください。'**
  String manualSakeSearchDescription(String query);

  /// No description provided for @manualSakeSearchAction.
  ///
  /// In ja, this message translates to:
  /// **'「{query}」で検索する'**
  String manualSakeSearchAction(String query);

  /// No description provided for @errorSakeNotFound.
  ///
  /// In ja, this message translates to:
  /// **'日本酒情報が見つかりませんでした'**
  String get errorSakeNotFound;

  /// No description provided for @errorSakeFetch.
  ///
  /// In ja, this message translates to:
  /// **'日本酒情報の取得に失敗しました'**
  String get errorSakeFetch;

  /// No description provided for @errorImageNotFound.
  ///
  /// In ja, this message translates to:
  /// **'解析に使用する画像が見つかりませんでした'**
  String get errorImageNotFound;

  /// No description provided for @errorMenuExtraction.
  ///
  /// In ja, this message translates to:
  /// **'日本酒情報の抽出に失敗しました'**
  String get errorMenuExtraction;

  /// No description provided for @errorNoSakeExtracted.
  ///
  /// In ja, this message translates to:
  /// **'日本酒情報を抽出できませんでした'**
  String get errorNoSakeExtracted;

  /// No description provided for @errorSakeDetailFetch.
  ///
  /// In ja, this message translates to:
  /// **'日本酒の詳細情報の取得に失敗しました'**
  String get errorSakeDetailFetch;

  /// No description provided for @noPreferenceConfigured.
  ///
  /// In ja, this message translates to:
  /// **'好みの設定が完了していません。好みを登録してからお試しください。'**
  String get noPreferenceConfigured;

  /// No description provided for @fastLabelScan.
  ///
  /// In ja, this message translates to:
  /// **'ラベルを撮る'**
  String get fastLabelScan;

  /// No description provided for @frontLabelScanTitle.
  ///
  /// In ja, this message translates to:
  /// **'正面ラベルを撮影'**
  String get frontLabelScanTitle;

  /// No description provided for @frontLabelScanDescription.
  ///
  /// In ja, this message translates to:
  /// **'瓶を枠に合わせ、ラベルが大きく写る距離で撮影してください。'**
  String get frontLabelScanDescription;

  /// No description provided for @backLabelScanTitle.
  ///
  /// In ja, this message translates to:
  /// **'裏ラベルを撮影'**
  String get backLabelScanTitle;

  /// No description provided for @backLabelScanDescription.
  ///
  /// In ja, this message translates to:
  /// **'商品名・製造者・容量などが読めるように裏ラベルを撮影してください。'**
  String get backLabelScanDescription;

  /// No description provided for @scanBackPromptTitle.
  ///
  /// In ja, this message translates to:
  /// **'裏ラベルを撮影しましょう'**
  String get scanBackPromptTitle;

  /// No description provided for @scanBackPromptOcrUnreadable.
  ///
  /// In ja, this message translates to:
  /// **'正面ラベルの文字を認識できませんでした。商品名や製造者が読めるように、裏ラベルを撮影してください。'**
  String get scanBackPromptOcrUnreadable;

  /// No description provided for @scanBackPromptNoCatalogMatch.
  ///
  /// In ja, this message translates to:
  /// **'正面ラベルだけでは商品を特定できませんでした。商品名や製造者が書かれた裏ラベルを撮影してください。'**
  String get scanBackPromptNoCatalogMatch;

  /// No description provided for @scanBackPromptLowConfidence.
  ///
  /// In ja, this message translates to:
  /// **'正面ラベルの情報だけでは候補を絞り切れませんでした。確認のため裏ラベルを撮影してください。'**
  String get scanBackPromptLowConfidence;

  /// No description provided for @scanBackPromptAction.
  ///
  /// In ja, this message translates to:
  /// **'裏ラベルを撮影する'**
  String get scanBackPromptAction;

  /// No description provided for @scanRetakeFrontAction.
  ///
  /// In ja, this message translates to:
  /// **'表ラベルをもう一度撮影する'**
  String get scanRetakeFrontAction;

  /// No description provided for @captureLabel.
  ///
  /// In ja, this message translates to:
  /// **'ラベルを撮影'**
  String get captureLabel;

  /// No description provided for @closeUpMode.
  ///
  /// In ja, this message translates to:
  /// **'近接'**
  String get closeUpMode;

  /// No description provided for @selectFromGallery.
  ///
  /// In ja, this message translates to:
  /// **'ギャラリーから選ぶ'**
  String get selectFromGallery;

  /// No description provided for @searchingLabel.
  ///
  /// In ja, this message translates to:
  /// **'日本酒を照合しています…'**
  String get searchingLabel;

  /// No description provided for @isThisSake.
  ///
  /// In ja, this message translates to:
  /// **'この日本酒ですか？'**
  String get isThisSake;

  /// No description provided for @whichSakeCandidate.
  ///
  /// In ja, this message translates to:
  /// **'この中のどれかですか？'**
  String get whichSakeCandidate;

  /// No description provided for @officiallyVerified.
  ///
  /// In ja, this message translates to:
  /// **'公式確認済み'**
  String get officiallyVerified;

  /// No description provided for @yesThisSake.
  ///
  /// In ja, this message translates to:
  /// **'はい、この日本酒です'**
  String get yesThisSake;

  /// No description provided for @showOtherCandidate.
  ///
  /// In ja, this message translates to:
  /// **'ほかの候補'**
  String get showOtherCandidate;

  /// No description provided for @wrongTakeBackLabel.
  ///
  /// In ja, this message translates to:
  /// **'違います・裏ラベルを撮る'**
  String get wrongTakeBackLabel;

  /// No description provided for @wrongRetakeBackLabel.
  ///
  /// In ja, this message translates to:
  /// **'違います・もう一度撮る'**
  String get wrongRetakeBackLabel;

  /// No description provided for @searchCandidatesWithAi.
  ///
  /// In ja, this message translates to:
  /// **'AIに候補を探してもらう'**
  String get searchCandidatesWithAi;

  /// No description provided for @searchCandidatesWithAiDescription.
  ///
  /// In ja, this message translates to:
  /// **'撮影した表・裏ラベルをもとに追加で解析します'**
  String get searchCandidatesWithAiDescription;

  /// No description provided for @loadingSakeOverview.
  ///
  /// In ja, this message translates to:
  /// **'日本酒の情報を読み込んでいます…'**
  String get loadingSakeOverview;

  /// No description provided for @scanCompleted.
  ///
  /// In ja, this message translates to:
  /// **'日本酒を特定しました'**
  String get scanCompleted;

  /// No description provided for @finishScan.
  ///
  /// In ja, this message translates to:
  /// **'詳しく見る'**
  String get finishScan;

  /// No description provided for @scanNextBottle.
  ///
  /// In ja, this message translates to:
  /// **'次の一本'**
  String get scanNextBottle;

  /// No description provided for @scanCameraPermissionDenied.
  ///
  /// In ja, this message translates to:
  /// **'カメラの使用が許可されていません。端末の設定でカメラを許可するか、ギャラリーから画像を選択してください。'**
  String get scanCameraPermissionDenied;

  /// No description provided for @scanCameraUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'カメラを利用できません。ギャラリーから画像を選択してください。'**
  String get scanCameraUnavailable;

  /// No description provided for @retryScan.
  ///
  /// In ja, this message translates to:
  /// **'最初からやり直す'**
  String get retryScan;

  /// No description provided for @scanErrorCompression.
  ///
  /// In ja, this message translates to:
  /// **'画像を準備できませんでした。別の画像でもう一度お試しください。'**
  String get scanErrorCompression;

  /// No description provided for @scanErrorTimeout.
  ///
  /// In ja, this message translates to:
  /// **'通信がタイムアウトしました。通信環境を確認してください。'**
  String get scanErrorTimeout;

  /// No description provided for @scanErrorNoCandidates.
  ///
  /// In ja, this message translates to:
  /// **'候補の日本酒が見つかりませんでした。'**
  String get scanErrorNoCandidates;

  /// No description provided for @scanErrorSessionExpired.
  ///
  /// In ja, this message translates to:
  /// **'スキャンの有効期限が切れました。最初からお試しください。'**
  String get scanErrorSessionExpired;

  /// No description provided for @scanErrorRateLimited.
  ///
  /// In ja, this message translates to:
  /// **'リクエストが集中しています。少し待ってからお試しください。'**
  String get scanErrorRateLimited;

  /// No description provided for @scanErrorServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーで問題が発生しました。時間をおいてお試しください。'**
  String get scanErrorServer;

  /// No description provided for @scanErrorAi.
  ///
  /// In ja, this message translates to:
  /// **'AI解析に失敗しました。時間をおいてお試しください。'**
  String get scanErrorAi;

  /// No description provided for @scanErrorGeneric.
  ///
  /// In ja, this message translates to:
  /// **'ラベルのスキャンに失敗しました。もう一度お試しください。'**
  String get scanErrorGeneric;

  /// No description provided for @shareScannedSakeToTimeline.
  ///
  /// In ja, this message translates to:
  /// **'保存後にタイムラインへ公開する'**
  String get shareScannedSakeToTimeline;

  /// No description provided for @communityImpressions.
  ///
  /// In ja, this message translates to:
  /// **'この日本酒を飲んだ人の感想'**
  String get communityImpressions;

  /// No description provided for @communityImpressionCount.
  ///
  /// In ja, this message translates to:
  /// **'感想 {count}件'**
  String communityImpressionCount(int count);

  /// No description provided for @recentPublicPosts.
  ///
  /// In ja, this message translates to:
  /// **'最近の公開投稿'**
  String get recentPublicPosts;

  /// No description provided for @sameBrandSakes.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄の日本酒'**
  String get sameBrandSakes;

  /// No description provided for @menuHistorySaveFailed.
  ///
  /// In ja, this message translates to:
  /// **'解析結果を履歴へ保存できませんでした。結果を残したまま再試行できます。'**
  String get menuHistorySaveFailed;

  /// No description provided for @menuRemovePlace.
  ///
  /// In ja, this message translates to:
  /// **'飲んだ場所を解除'**
  String get menuRemovePlace;

  /// No description provided for @retryLoad.
  ///
  /// In ja, this message translates to:
  /// **'再読み込み'**
  String get retryLoad;

  /// No description provided for @menuHistoryLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'解析履歴を読み込めませんでした。'**
  String get menuHistoryLoadFailed;

  /// No description provided for @retryHistorySave.
  ///
  /// In ja, this message translates to:
  /// **'履歴保存を再試行'**
  String get retryHistorySave;

  /// No description provided for @menuHistoryPartial.
  ///
  /// In ja, this message translates to:
  /// **'一部未解決'**
  String get menuHistoryPartial;

  /// No description provided for @menuHistoryPending.
  ///
  /// In ja, this message translates to:
  /// **'詳細未取得'**
  String get menuHistoryPending;

  /// No description provided for @scanMethodProgressiveLens.
  ///
  /// In ja, this message translates to:
  /// **'段階Google Lens'**
  String get scanMethodProgressiveLens;

  /// No description provided for @scanLensPreviewNotice.
  ///
  /// In ja, this message translates to:
  /// **'検索で見つかった情報・照合中'**
  String get scanLensPreviewNotice;

  /// No description provided for @hideCaptureGuide.
  ///
  /// In ja, this message translates to:
  /// **'補助枠を消す'**
  String get hideCaptureGuide;

  /// No description provided for @showCaptureGuide.
  ///
  /// In ja, this message translates to:
  /// **'補助枠を表示'**
  String get showCaptureGuide;

  /// No description provided for @labelSearchMode.
  ///
  /// In ja, this message translates to:
  /// **'ラベル検索'**
  String get labelSearchMode;

  /// No description provided for @menuCaptureTitle.
  ///
  /// In ja, this message translates to:
  /// **'メニューを撮影'**
  String get menuCaptureTitle;

  /// No description provided for @menuCaptureDescription.
  ///
  /// In ja, this message translates to:
  /// **'日本酒の名前が読めるように、メニュー全体を撮影してください。'**
  String get menuCaptureDescription;

  /// No description provided for @menuCaptureTagline.
  ///
  /// In ja, this message translates to:
  /// **'メニューから、\n好みのお酒が見つかる'**
  String get menuCaptureTagline;

  /// No description provided for @menuPhotoCaptureFailed.
  ///
  /// In ja, this message translates to:
  /// **'撮影できませんでした。もう一度撮影してください。'**
  String get menuPhotoCaptureFailed;

  /// No description provided for @menuCameraFlash.
  ///
  /// In ja, this message translates to:
  /// **'ライトの切り替え'**
  String get menuCameraFlash;

  /// No description provided for @menuCapturePhoto.
  ///
  /// In ja, this message translates to:
  /// **'メニューを撮影'**
  String get menuCapturePhoto;

  /// No description provided for @menuChoosePhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真から選ぶ'**
  String get menuChoosePhoto;

  /// No description provided for @menuResumePhoto.
  ///
  /// In ja, this message translates to:
  /// **'選択した写真を確認'**
  String get menuResumePhoto;

  /// No description provided for @menuRecentAnalyses.
  ///
  /// In ja, this message translates to:
  /// **'過去の解析'**
  String get menuRecentAnalyses;

  /// No description provided for @menuViewMore.
  ///
  /// In ja, this message translates to:
  /// **'もっと見る'**
  String get menuViewMore;

  /// No description provided for @menuDatedHistory.
  ///
  /// In ja, this message translates to:
  /// **'{date}のメニュー'**
  String menuDatedHistory(String date);

  /// No description provided for @menuConfirmPhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真を確認'**
  String get menuConfirmPhoto;

  /// No description provided for @menuZoomPhoto.
  ///
  /// In ja, this message translates to:
  /// **'タップで拡大'**
  String get menuZoomPhoto;

  /// No description provided for @menuRetakePhoto.
  ///
  /// In ja, this message translates to:
  /// **'撮り直す'**
  String get menuRetakePhoto;

  /// No description provided for @menuCropPhoto.
  ///
  /// In ja, this message translates to:
  /// **'切り抜き'**
  String get menuCropPhoto;

  /// No description provided for @menuAnalyzePhoto.
  ///
  /// In ja, this message translates to:
  /// **'この写真で解析する'**
  String get menuAnalyzePhoto;

  /// No description provided for @menuPhotoCropped.
  ///
  /// In ja, this message translates to:
  /// **'切り抜き済み'**
  String get menuPhotoCropped;

  /// No description provided for @menuRestorePhoto.
  ///
  /// In ja, this message translates to:
  /// **'元に戻す'**
  String get menuRestorePhoto;

  /// No description provided for @menuCropHeading.
  ///
  /// In ja, this message translates to:
  /// **'読み取りたい範囲に合わせる'**
  String get menuCropHeading;

  /// No description provided for @menuCropHint.
  ///
  /// In ja, this message translates to:
  /// **'角や辺をドラッグして調整・枠の内側で移動'**
  String get menuCropHint;

  /// No description provided for @menuConfirmCrop.
  ///
  /// In ja, this message translates to:
  /// **'この範囲で決定'**
  String get menuConfirmCrop;

  /// No description provided for @menuOriginalPreserved.
  ///
  /// In ja, this message translates to:
  /// **'元の写真は残ります'**
  String get menuOriginalPreserved;

  /// No description provided for @menuAnalyzingTitle.
  ///
  /// In ja, this message translates to:
  /// **'解析中'**
  String get menuAnalyzingTitle;

  /// No description provided for @menuAnalyzingHeading.
  ///
  /// In ja, this message translates to:
  /// **'メニューを読み取っています'**
  String get menuAnalyzingHeading;

  /// No description provided for @menuAnalyzingDescription.
  ///
  /// In ja, this message translates to:
  /// **'見つかったお酒の情報を確認しています'**
  String get menuAnalyzingDescription;

  /// No description provided for @menuStopAnalysis.
  ///
  /// In ja, this message translates to:
  /// **'解析を中止'**
  String get menuStopAnalysis;

  /// No description provided for @menuPhotoPreserved.
  ///
  /// In ja, this message translates to:
  /// **'写真は消えません'**
  String get menuPhotoPreserved;

  /// No description provided for @menuCropFailed.
  ///
  /// In ja, this message translates to:
  /// **'切り抜きできませんでした。写真を残したまま、もう一度お試しください。'**
  String get menuCropFailed;

  /// No description provided for @menuPhotoLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'写真を読み込めませんでした。写真を選び直してください。'**
  String get menuPhotoLoadFailed;

  /// No description provided for @sakeDetailAnalysisComplete.
  ///
  /// In ja, this message translates to:
  /// **'解析完了'**
  String get sakeDetailAnalysisComplete;

  /// No description provided for @sakeDetailRetry.
  ///
  /// In ja, this message translates to:
  /// **'再試行'**
  String get sakeDetailRetry;

  /// No description provided for @sakeDetailCouldNotLoadDetailsForTheSuggested.
  ///
  /// In ja, this message translates to:
  /// **'AI候補の詳細情報を取得できませんでした'**
  String get sakeDetailCouldNotLoadDetailsForTheSuggested;

  /// No description provided for @sakeDetailASakeIDIsRequiredToLoad.
  ///
  /// In ja, this message translates to:
  /// **'詳細取得に必要な日本酒IDがありません'**
  String get sakeDetailASakeIDIsRequiredToLoad;

  /// No description provided for @sakeDetailSakeActions.
  ///
  /// In ja, this message translates to:
  /// **'この日本酒の操作'**
  String get sakeDetailSakeActions;

  /// No description provided for @sakeDetailSearchForThisNameInYourBrowser.
  ///
  /// In ja, this message translates to:
  /// **'この名前でブラウザで検索'**
  String get sakeDetailSearchForThisNameInYourBrowser;

  /// No description provided for @sakeDetailEditTimelinePost.
  ///
  /// In ja, this message translates to:
  /// **'タイムライン投稿を編集'**
  String get sakeDetailEditTimelinePost;

  /// No description provided for @sakeDetailShareToTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインで共有'**
  String get sakeDetailShareToTimeline;

  /// No description provided for @sakeDetailChooseAnotherProductFromThisBrand.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄から選び直す'**
  String get sakeDetailChooseAnotherProductFromThisBrand;

  /// No description provided for @sakeDetailChangeTheProductLinkedToYourSaved.
  ///
  /// In ja, this message translates to:
  /// **'自分の保存記録の商品を選び直します'**
  String get sakeDetailChangeTheProductLinkedToYourSaved;

  /// No description provided for @sakeDetailWrongSakeAnalyzeAgain.
  ///
  /// In ja, this message translates to:
  /// **'全く違うので再解析'**
  String get sakeDetailWrongSakeAnalyzeAgain;

  /// No description provided for @sakeDetailAnalyzeTheSavedLabelImageAgain.
  ///
  /// In ja, this message translates to:
  /// **'登録済みのラベル画像でもう一度解析します'**
  String get sakeDetailAnalyzeTheSavedLabelImageAgain;

  /// No description provided for @sakeDetailCouldNotOpenTheBrowser.
  ///
  /// In ja, this message translates to:
  /// **'ブラウザを開けませんでした'**
  String get sakeDetailCouldNotOpenTheBrowser;

  /// No description provided for @sakeDetailCouldNotLoadProductsFromThisBrand.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄の商品を取得できませんでした。もう一度お試しください。'**
  String get sakeDetailCouldNotLoadProductsFromThisBrand;

  /// No description provided for @sakeDetailThereAreNoOtherRegisteredProductsFrom.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄に選び直せる登録商品がありません。'**
  String get sakeDetailThereAreNoOtherRegisteredProductsFrom;

  /// No description provided for @sakeDetailChooseAProductFromTheSameBrand.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄の商品から再選択'**
  String get sakeDetailChooseAProductFromTheSameBrand;

  /// No description provided for @sakeDetailYourPhotosPlacesRatingAndNotesWill.
  ///
  /// In ja, this message translates to:
  /// **'選択後、写真・場所・評価・メモはその商品へ移管されます。'**
  String get sakeDetailYourPhotosPlacesRatingAndNotesWill;

  /// No description provided for @sakeDetailCouldNotLoadMoreProductsFromThis.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄の商品の続きが取得できませんでした'**
  String get sakeDetailCouldNotLoadMoreProductsFromThis;

  /// No description provided for @sakeDetailCouldNotMoveYourRecordToThe.
  ///
  /// In ja, this message translates to:
  /// **'保存記録を選択した商品へ移管できませんでした。'**
  String get sakeDetailCouldNotMoveYourRecordToThe;

  /// No description provided for @sakeDetailYourPhotosPlacesRatingAndNotesWere.
  ///
  /// In ja, this message translates to:
  /// **'写真・場所・評価・メモを選択した商品へ移管しました。'**
  String get sakeDetailYourPhotosPlacesRatingAndNotesWere;

  /// No description provided for @sakeDetailCouldNotChangeTheSelectedProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品の再選択を完了できませんでした。'**
  String get sakeDetailCouldNotChangeTheSelectedProduct;

  /// No description provided for @sakeDetailThereIsNoSavedImageToAnalyze.
  ///
  /// In ja, this message translates to:
  /// **'再解析に使える登録画像がありません。'**
  String get sakeDetailThereIsNoSavedImageToAnalyze;

  /// No description provided for @sakeDetailYourPhotosPlacesRatingAndNotesWere2.
  ///
  /// In ja, this message translates to:
  /// **'再解析結果へ写真・場所・評価・メモを移管しました。'**
  String get sakeDetailYourPhotosPlacesRatingAndNotesWere2;

  /// No description provided for @sakeDetailCouldNotStartAnalysisWithTheSaved.
  ///
  /// In ja, this message translates to:
  /// **'登録画像を使った再解析を開始できませんでした。'**
  String get sakeDetailCouldNotStartAnalysisWithTheSaved;

  /// No description provided for @sakeDetailSavedImageNotFound.
  ///
  /// In ja, this message translates to:
  /// **'登録画像が見つかりません'**
  String get sakeDetailSavedImageNotFound;

  /// No description provided for @sakeDetailCouldNotLoadTheImage.
  ///
  /// In ja, this message translates to:
  /// **'画像の取得に失敗しました'**
  String get sakeDetailCouldNotLoadTheImage;

  /// No description provided for @sakeDetailCouldNotLoadProductDetails.
  ///
  /// In ja, this message translates to:
  /// **'詳細情報を取得できませんでした。'**
  String get sakeDetailCouldNotLoadProductDetails;

  /// No description provided for @sakeDetailSignInToReport.
  ///
  /// In ja, this message translates to:
  /// **'報告にはログインが必要です'**
  String get sakeDetailSignInToReport;

  /// No description provided for @sakeDetailPleaseSignInToPreventDuplicateReports.
  ///
  /// In ja, this message translates to:
  /// **'同じ画像への重複報告を防ぐため、ログインしてください。'**
  String get sakeDetailPleaseSignInToPreventDuplicateReports;

  /// No description provided for @sakeDetailDeleteThisImage.
  ///
  /// In ja, this message translates to:
  /// **'この画像を削除'**
  String get sakeDetailDeleteThisImage;

  /// No description provided for @sakeDetailReportThisImage.
  ///
  /// In ja, this message translates to:
  /// **'この画像を報告'**
  String get sakeDetailReportThisImage;

  /// No description provided for @sakeDetailReportThisImage2.
  ///
  /// In ja, this message translates to:
  /// **'画像を報告しますか？'**
  String get sakeDetailReportThisImage2;

  /// No description provided for @sakeDetailItWillBeRemovedFromProductDetails.
  ///
  /// In ja, this message translates to:
  /// **'詳細画面とラベル照合用の参照画像から削除されます。'**
  String get sakeDetailItWillBeRemovedFromProductDetails;

  /// No description provided for @sakeDetailThisImageWillBeReportedToThe.
  ///
  /// In ja, this message translates to:
  /// **'不適切な画像として運営に報告します。'**
  String get sakeDetailThisImageWillBeReportedToThe;

  /// No description provided for @sakeDetailReport.
  ///
  /// In ja, this message translates to:
  /// **'報告'**
  String get sakeDetailReport;

  /// No description provided for @sakeDetailImageDeleted.
  ///
  /// In ja, this message translates to:
  /// **'画像を削除しました。'**
  String get sakeDetailImageDeleted;

  /// No description provided for @sakeDetailImageReported.
  ///
  /// In ja, this message translates to:
  /// **'画像を報告しました。'**
  String get sakeDetailImageReported;

  /// No description provided for @sakeDetailCouldNotCompleteThisAction.
  ///
  /// In ja, this message translates to:
  /// **'操作を完了できませんでした。'**
  String get sakeDetailCouldNotCompleteThisAction;

  /// No description provided for @sakeDetailSignInToRate.
  ///
  /// In ja, this message translates to:
  /// **'評価にはログインが必要です'**
  String get sakeDetailSignInToRate;

  /// No description provided for @sakeDetailYourReviewWillBePublicWithYour.
  ///
  /// In ja, this message translates to:
  /// **'表示名とアイコン付きで、みんなの評価に投稿されます。'**
  String get sakeDetailYourReviewWillBePublicWithYour;

  /// No description provided for @sakeDetailPublicReviewDeleted.
  ///
  /// In ja, this message translates to:
  /// **'公開評価を削除しました。'**
  String get sakeDetailPublicReviewDeleted;

  /// No description provided for @sakeDetailYourReviewHasBeenPublished.
  ///
  /// In ja, this message translates to:
  /// **'みんなの評価に投稿しました。'**
  String get sakeDetailYourReviewHasBeenPublished;

  /// No description provided for @sakeDetailCouldNotSaveYourReview.
  ///
  /// In ja, this message translates to:
  /// **'評価を保存できませんでした。'**
  String get sakeDetailCouldNotSaveYourReview;

  /// No description provided for @sakeDetailPleaseSignInToPreventDuplicateReports2.
  ///
  /// In ja, this message translates to:
  /// **'同じ評価への重複報告を防ぐため、ログインしてください。'**
  String get sakeDetailPleaseSignInToPreventDuplicateReports2;

  /// No description provided for @sakeDetailReportThisReview.
  ///
  /// In ja, this message translates to:
  /// **'この評価を報告しますか？'**
  String get sakeDetailReportThisReview;

  /// No description provided for @sakeDetailThisPostWillBeReportedToThe.
  ///
  /// In ja, this message translates to:
  /// **'不適切な投稿として運営に報告します。'**
  String get sakeDetailThisPostWillBeReportedToThe;

  /// No description provided for @sakeDetailReviewReported.
  ///
  /// In ja, this message translates to:
  /// **'評価を報告しました。'**
  String get sakeDetailReviewReported;

  /// No description provided for @sakeDetailCouldNotReportTheReview.
  ///
  /// In ja, this message translates to:
  /// **'評価を報告できませんでした。'**
  String get sakeDetailCouldNotReportTheReview;

  /// No description provided for @sakeDetailSaveThisSakeToRecordWhereYou.
  ///
  /// In ja, this message translates to:
  /// **'このお酒を保存すると、飲んだ場所・買った場所を登録できます。'**
  String get sakeDetailSaveThisSakeToRecordWhereYou;

  /// No description provided for @sakeDetailCouldNotAddThePlaceToThe.
  ///
  /// In ja, this message translates to:
  /// **'場所を地図へ登録できませんでした。'**
  String get sakeDetailCouldNotAddThePlaceToThe;

  /// No description provided for @sakeDetailPlaceAddedToTheMap.
  ///
  /// In ja, this message translates to:
  /// **'場所を地図へ登録しました。'**
  String get sakeDetailPlaceAddedToTheMap;

  /// No description provided for @sakeDetailSignInToShare.
  ///
  /// In ja, this message translates to:
  /// **'共有にはログインが必要です'**
  String get sakeDetailSignInToShare;

  /// No description provided for @sakeDetailSignInToPreviewYourPublicPost.
  ///
  /// In ja, this message translates to:
  /// **'ログインすると、公開内容を確認してタイムラインへ投稿できます。'**
  String get sakeDetailSignInToPreviewYourPublicPost;

  /// No description provided for @sakeDetailCouldNotSyncTheSavedRecordNeeded.
  ///
  /// In ja, this message translates to:
  /// **'共有に必要な保存データを同期できませんでした。'**
  String get sakeDetailCouldNotSyncTheSavedRecordNeeded;

  /// No description provided for @sakeDetailCouldNotUpdateTheTimelineVisibility.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインの公開設定を更新できませんでした。'**
  String get sakeDetailCouldNotUpdateTheTimelineVisibility;

  /// No description provided for @sakeDetailYourTimelinePostIsNoLongerPublic.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインでの公開を停止しました。'**
  String get sakeDetailYourTimelinePostIsNoLongerPublic;

  /// No description provided for @sakeDetailTimelinePostUpdated.
  ///
  /// In ja, this message translates to:
  /// **'タイムライン投稿を更新しました。'**
  String get sakeDetailTimelinePostUpdated;

  /// No description provided for @sakeDetailPostedToTheTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインへ投稿しました。'**
  String get sakeDetailPostedToTheTimeline;

  /// No description provided for @sakeDetailChooseWhereYouDrankOrBoughtIt.
  ///
  /// In ja, this message translates to:
  /// **'飲んだ場所・買った場所を選ぶ'**
  String get sakeDetailChooseWhereYouDrankOrBoughtIt;

  /// No description provided for @sakeDetailReviewAnswersAndSave.
  ///
  /// In ja, this message translates to:
  /// **'回答を確認して記録する'**
  String get sakeDetailReviewAnswersAndSave;

  /// No description provided for @sakeDetailLater.
  ///
  /// In ja, this message translates to:
  /// **'あとで'**
  String get sakeDetailLater;

  /// No description provided for @sakeDetailChooseAnotherCandidate.
  ///
  /// In ja, this message translates to:
  /// **'候補を選び直す'**
  String get sakeDetailChooseAnotherCandidate;

  /// No description provided for @sakeDetailRateThisSake.
  ///
  /// In ja, this message translates to:
  /// **'このお酒を評価しよう！'**
  String get sakeDetailRateThisSake;

  /// No description provided for @sakeDetailReportImage.
  ///
  /// In ja, this message translates to:
  /// **'画像を報告'**
  String get sakeDetailReportImage;

  /// No description provided for @sakeDetailLoadingProductDetails.
  ///
  /// In ja, this message translates to:
  /// **'詳細情報を取得中'**
  String get sakeDetailLoadingProductDetails;

  /// No description provided for @sakeDetailAnalyzingTheTasteProfile.
  ///
  /// In ja, this message translates to:
  /// **'味わいプロフィールを解析中'**
  String get sakeDetailAnalyzingTheTasteProfile;

  /// No description provided for @sakeDetailRiceVariety.
  ///
  /// In ja, this message translates to:
  /// **'原料米'**
  String get sakeDetailRiceVariety;

  /// No description provided for @sakeDetailRicePolishingRatio.
  ///
  /// In ja, this message translates to:
  /// **'精米歩合'**
  String get sakeDetailRicePolishingRatio;

  /// No description provided for @sakeDetailAlcoholContent.
  ///
  /// In ja, this message translates to:
  /// **'アルコール度数'**
  String get sakeDetailAlcoholContent;

  /// No description provided for @sakeDetailAcidity.
  ///
  /// In ja, this message translates to:
  /// **'酸度'**
  String get sakeDetailAcidity;

  /// No description provided for @sakeDetailAminoAcidLevel.
  ///
  /// In ja, this message translates to:
  /// **'アミノ酸度'**
  String get sakeDetailAminoAcidLevel;

  /// No description provided for @sakeDetailPasteurization.
  ///
  /// In ja, this message translates to:
  /// **'火入れ'**
  String get sakeDetailPasteurization;

  /// No description provided for @sakeDetailAvailability.
  ///
  /// In ja, this message translates to:
  /// **'流通区分'**
  String get sakeDetailAvailability;

  /// No description provided for @sakeDetailReleaseSeason.
  ///
  /// In ja, this message translates to:
  /// **'販売時期'**
  String get sakeDetailReleaseSeason;

  /// No description provided for @sakeDetailSweetness.
  ///
  /// In ja, this message translates to:
  /// **'甘み'**
  String get sakeDetailSweetness;

  /// No description provided for @sakeDetailBody.
  ///
  /// In ja, this message translates to:
  /// **'コク'**
  String get sakeDetailBody;

  /// No description provided for @sakeDetailCorrectSakeInformation.
  ///
  /// In ja, this message translates to:
  /// **'お酒の情報を修正'**
  String get sakeDetailCorrectSakeInformation;

  /// No description provided for @sakeDetailYourTasteMatch.
  ///
  /// In ja, this message translates to:
  /// **'あなたの好みマッチ度'**
  String get sakeDetailYourTasteMatch;

  /// No description provided for @sakeDetailTasteProfile.
  ///
  /// In ja, this message translates to:
  /// **'味わいプロフィール'**
  String get sakeDetailTasteProfile;

  /// No description provided for @sakeDetailAIEstimate.
  ///
  /// In ja, this message translates to:
  /// **'AI推定'**
  String get sakeDetailAIEstimate;

  /// No description provided for @sakeDetailOfficialInformation.
  ///
  /// In ja, this message translates to:
  /// **'公式情報'**
  String get sakeDetailOfficialInformation;

  /// No description provided for @sakeDetailReferenceInformation.
  ///
  /// In ja, this message translates to:
  /// **'参考情報'**
  String get sakeDetailReferenceInformation;

  /// No description provided for @sakeDetailAboutThisSake.
  ///
  /// In ja, this message translates to:
  /// **'このお酒について'**
  String get sakeDetailAboutThisSake;

  /// No description provided for @sakeDetailCommunityReviews.
  ///
  /// In ja, this message translates to:
  /// **'みんなの評価'**
  String get sakeDetailCommunityReviews;

  /// No description provided for @sakeDetailTryTheseFoodPairings.
  ///
  /// In ja, this message translates to:
  /// **'この食事に合うかも！'**
  String get sakeDetailTryTheseFoodPairings;

  /// No description provided for @sakeDetailAFewDishesSelectedForThisTaste.
  ///
  /// In ja, this message translates to:
  /// **'味わいプロフィールから選んだ、今日のひと皿です。'**
  String get sakeDetailAFewDishesSelectedForThisTaste;

  /// No description provided for @sakeDetailSpecifications.
  ///
  /// In ja, this message translates to:
  /// **'基本スペック'**
  String get sakeDetailSpecifications;

  /// No description provided for @sakeDetailRecommendedServingTemperature.
  ///
  /// In ja, this message translates to:
  /// **'おすすめの温度'**
  String get sakeDetailRecommendedServingTemperature;

  /// No description provided for @sakeDetailBottleSizesAndReferencePrices.
  ///
  /// In ja, this message translates to:
  /// **'容量と参考価格'**
  String get sakeDetailBottleSizesAndReferencePrices;

  /// No description provided for @sakeDetailBottleSizeUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'容量未登録'**
  String get sakeDetailBottleSizeUnavailable;

  /// No description provided for @sakeDetailPricesAreForReferenceAndReflectThe.
  ///
  /// In ja, this message translates to:
  /// **'価格は登録時点の参考情報です。'**
  String get sakeDetailPricesAreForReferenceAndReflectThe;

  /// No description provided for @sakeDetailBrandAndBrewery.
  ///
  /// In ja, this message translates to:
  /// **'銘柄・蔵元'**
  String get sakeDetailBrandAndBrewery;

  /// No description provided for @sakeDetailOfficialBreweryWebsite.
  ///
  /// In ja, this message translates to:
  /// **'蔵元の公式サイト'**
  String get sakeDetailOfficialBreweryWebsite;

  /// No description provided for @sakeDetailViewTheSourceOfThisProductInformation.
  ///
  /// In ja, this message translates to:
  /// **'商品情報の出典を見る'**
  String get sakeDetailViewTheSourceOfThisProductInformation;

  /// No description provided for @sakeDetailViewThisProductOnYahooShopping.
  ///
  /// In ja, this message translates to:
  /// **'画像の商品をYahoo!ショッピングで見る'**
  String get sakeDetailViewThisProductOnYahooShopping;

  /// No description provided for @sakeDetailWebServicesByYahooJAPAN.
  ///
  /// In ja, this message translates to:
  /// **'Webサービス by Yahoo! JAPAN'**
  String get sakeDetailWebServicesByYahooJAPAN;

  /// No description provided for @sakeDetailAsAnAmazonAssociateSAKEPEDIAEarnsFrom.
  ///
  /// In ja, this message translates to:
  /// **'Amazonのアソシエイトとして、SAKE MIKKEは適格販売により収入を得ています。'**
  String get sakeDetailAsAnAmazonAssociateSAKEPEDIAEarnsFrom;

  /// No description provided for @sakeDetailFindNearbyPlacesServingThisSake.
  ///
  /// In ja, this message translates to:
  /// **'近くで飲める場所を探す'**
  String get sakeDetailFindNearbyPlacesServingThisSake;

  /// No description provided for @sakeDetailCouldNotUpdateYourSavedStatusPlease.
  ///
  /// In ja, this message translates to:
  /// **'保存状態を変更できませんでした。もう一度お試しください。'**
  String get sakeDetailCouldNotUpdateYourSavedStatusPlease;

  /// No description provided for @sakeDetailPreviewYourPublicPost.
  ///
  /// In ja, this message translates to:
  /// **'公開内容を確認'**
  String get sakeDetailPreviewYourPublicPost;

  /// No description provided for @sakeDetailNameNotSet.
  ///
  /// In ja, this message translates to:
  /// **'名前未設定'**
  String get sakeDetailNameNotSet;

  /// No description provided for @sakeDetailYourFrontLabelImageWillBePublic.
  ///
  /// In ja, this message translates to:
  /// **'正面画像を公開します'**
  String get sakeDetailYourFrontLabelImageWillBePublic;

  /// No description provided for @sakeDetailPublicCommentOptional.
  ///
  /// In ja, this message translates to:
  /// **'公開コメント（任意）'**
  String get sakeDetailPublicCommentOptional;

  /// No description provided for @sakeDetailWhatWouldYouLikeToShare.
  ///
  /// In ja, this message translates to:
  /// **'みんなに伝えたいことを書く'**
  String get sakeDetailWhatWouldYouLikeToShare;

  /// No description provided for @sakeDetailYourTastingNotesPersonalTagsDrinkingOr.
  ///
  /// In ja, this message translates to:
  /// **'感想メモ、個人タグ、飲んだ／買った場所、裏ラベル画像は公開されません。\\n「このお酒を評価」は別の公開機能です。'**
  String get sakeDetailYourTastingNotesPersonalTagsDrinkingOr;

  /// No description provided for @sakeDetailUpdatePost.
  ///
  /// In ja, this message translates to:
  /// **'投稿を更新'**
  String get sakeDetailUpdatePost;

  /// No description provided for @sakeDetailPostToTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインへ投稿'**
  String get sakeDetailPostToTimeline;

  /// No description provided for @sakeDetailMakePrivate.
  ///
  /// In ja, this message translates to:
  /// **'公開を停止'**
  String get sakeDetailMakePrivate;

  /// No description provided for @sakeDetailSaveThisSake.
  ///
  /// In ja, this message translates to:
  /// **'このお酒を保存する'**
  String get sakeDetailSaveThisSake;

  /// No description provided for @sakeDetailYourRecord.
  ///
  /// In ja, this message translates to:
  /// **'あなたの記録'**
  String get sakeDetailYourRecord;

  /// No description provided for @sakeDetailEdit.
  ///
  /// In ja, this message translates to:
  /// **'編集'**
  String get sakeDetailEdit;

  /// No description provided for @sakeDetailNoDrinkingOrPurchasePlaceRecorded.
  ///
  /// In ja, this message translates to:
  /// **'飲んだ場所・買った場所は未記録'**
  String get sakeDetailNoDrinkingOrPurchasePlaceRecorded;

  /// No description provided for @sakeDetailEditYourRecord.
  ///
  /// In ja, this message translates to:
  /// **'あなたの記録を編集'**
  String get sakeDetailEditYourRecord;

  /// No description provided for @sakeDetailRecordSaved.
  ///
  /// In ja, this message translates to:
  /// **'記録を保存しました。'**
  String get sakeDetailRecordSaved;

  /// No description provided for @sakeDetailSignInToSeeHowWellThis.
  ///
  /// In ja, this message translates to:
  /// **'ログインすると、あなたにおすすめかどうかが分かります！'**
  String get sakeDetailSignInToSeeHowWellThis;

  /// No description provided for @sakeDetailCompareYourPreferencesWithThisSakeTo.
  ///
  /// In ja, this message translates to:
  /// **'好みの傾向とこのお酒を比べて、ぴったり度を表示します。'**
  String get sakeDetailCompareYourPreferencesWithThisSakeTo;

  /// No description provided for @sakeDetailRecordNotFound.
  ///
  /// In ja, this message translates to:
  /// **'記録が見つかりません。'**
  String get sakeDetailRecordNotFound;

  /// No description provided for @sakeDetailCouldNotSyncYourSavedSakeTo.
  ///
  /// In ja, this message translates to:
  /// **'保存酒をサーバーへ同期できませんでした。'**
  String get sakeDetailCouldNotSyncYourSavedSakeTo;

  /// No description provided for @sakeDetailCouldNotSaveCheckYourConnectionAnd.
  ///
  /// In ja, this message translates to:
  /// **'保存に失敗しました。通信状態を確認してもう一度お試しください。'**
  String get sakeDetailCouldNotSaveCheckYourConnectionAnd;

  /// No description provided for @sakeDetailYouCanAddUpToThreePhotos.
  ///
  /// In ja, this message translates to:
  /// **'写真は3枚まで追加できます。'**
  String get sakeDetailYouCanAddUpToThreePhotos;

  /// No description provided for @sakeDetailTakeAPhoto.
  ///
  /// In ja, this message translates to:
  /// **'カメラで撮る'**
  String get sakeDetailTakeAPhoto;

  /// No description provided for @sakeDetailChooseFromPhotoLibrary.
  ///
  /// In ja, this message translates to:
  /// **'写真ライブラリから選ぶ'**
  String get sakeDetailChooseFromPhotoLibrary;

  /// No description provided for @sakeDetailCouldNotDeleteThePhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真を削除できませんでした。'**
  String get sakeDetailCouldNotDeleteThePhoto;

  /// No description provided for @sakeDetailPhotoDeleted.
  ///
  /// In ja, this message translates to:
  /// **'写真を削除しました。'**
  String get sakeDetailPhotoDeleted;

  /// No description provided for @sakeDetailCouldNotDeleteThePhotoPleaseTry.
  ///
  /// In ja, this message translates to:
  /// **'写真を削除できませんでした。もう一度お試しください。'**
  String get sakeDetailCouldNotDeleteThePhotoPleaseTry;

  /// No description provided for @sakeDetailSaveThisSakeFirst.
  ///
  /// In ja, this message translates to:
  /// **'先にこのお酒を記録してください。'**
  String get sakeDetailSaveThisSakeFirst;

  /// No description provided for @sakeDetailCouldNotAddThePhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真を追加できませんでした。'**
  String get sakeDetailCouldNotAddThePhoto;

  /// No description provided for @sakeDetailPhotoAdded.
  ///
  /// In ja, this message translates to:
  /// **'写真を追加しました。'**
  String get sakeDetailPhotoAdded;

  /// No description provided for @sakeDetailCouldNotAddThePhotoPleaseTry.
  ///
  /// In ja, this message translates to:
  /// **'写真を追加できませんでした。もう一度お試しください。'**
  String get sakeDetailCouldNotAddThePhotoPleaseTry;

  /// No description provided for @sakeDetailChooseByCurrentLocationOrPlaceName.
  ///
  /// In ja, this message translates to:
  /// **'現在地・店舗名から選ぶ'**
  String get sakeDetailChooseByCurrentLocationOrPlaceName;

  /// No description provided for @sakeDetailTags.
  ///
  /// In ja, this message translates to:
  /// **'タグ'**
  String get sakeDetailTags;

  /// No description provided for @sakeDetailKeepAMemory.
  ///
  /// In ja, this message translates to:
  /// **'思い出をのこそう'**
  String get sakeDetailKeepAMemory;

  /// No description provided for @sakeDetailTastingNotes.
  ///
  /// In ja, this message translates to:
  /// **'感想メモ'**
  String get sakeDetailTastingNotes;

  /// No description provided for @sakeDetailRecordTheAromaFlavorAndFoodPairings.
  ///
  /// In ja, this message translates to:
  /// **'香りや味、食事との相性を残す'**
  String get sakeDetailRecordTheAromaFlavorAndFoodPairings;

  /// No description provided for @sakeDetailSaving.
  ///
  /// In ja, this message translates to:
  /// **'保存中…'**
  String get sakeDetailSaving;

  /// No description provided for @sakeDetailSaveRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録を保存'**
  String get sakeDetailSaveRecord;

  /// No description provided for @sakeDetailDeleteThisPhoto.
  ///
  /// In ja, this message translates to:
  /// **'この写真を削除しますか？'**
  String get sakeDetailDeleteThisPhoto;

  /// No description provided for @sakeDetailThisActionCannotBeUndone.
  ///
  /// In ja, this message translates to:
  /// **'この操作は取り消せません。'**
  String get sakeDetailThisActionCannotBeUndone;

  /// No description provided for @sakeDetailNoReviewsYet.
  ///
  /// In ja, this message translates to:
  /// **'まだ評価はありません'**
  String get sakeDetailNoReviewsYet;

  /// No description provided for @sakeDetailRateThisSake2.
  ///
  /// In ja, this message translates to:
  /// **'このお酒を評価'**
  String get sakeDetailRateThisSake2;

  /// No description provided for @sakeDetailEditYourReview.
  ///
  /// In ja, this message translates to:
  /// **'自分の評価を編集'**
  String get sakeDetailEditYourReview;

  /// No description provided for @sakeDetailReportThisReview2.
  ///
  /// In ja, this message translates to:
  /// **'この評価を報告'**
  String get sakeDetailReportThisReview2;

  /// No description provided for @sakeDetailYourRatingTasteScoresAndCommentWill.
  ///
  /// In ja, this message translates to:
  /// **'評価・味わい・コメントは表示名とアイコン付きで公開されます。'**
  String get sakeDetailYourRatingTasteScoresAndCommentWill;

  /// No description provided for @sakeDetailPublicTastingCommentOptional.
  ///
  /// In ja, this message translates to:
  /// **'みんなに公開する感想（任意）'**
  String get sakeDetailPublicTastingCommentOptional;

  /// No description provided for @sakeDetailSaveAndPublish.
  ///
  /// In ja, this message translates to:
  /// **'公開して保存'**
  String get sakeDetailSaveAndPublish;

  /// No description provided for @sakeDetailDeletePublicReview.
  ///
  /// In ja, this message translates to:
  /// **'公開評価を削除'**
  String get sakeDetailDeletePublicReview;

  /// No description provided for @sakeDetailBuyThisSake.
  ///
  /// In ja, this message translates to:
  /// **'このお酒を買う'**
  String get sakeDetailBuyThisSake;

  /// No description provided for @sakeDetailAdsAndReferencePrices.
  ///
  /// In ja, this message translates to:
  /// **'広告・参考価格'**
  String get sakeDetailAdsAndReferencePrices;

  /// No description provided for @sakeDetailRakuten.
  ///
  /// In ja, this message translates to:
  /// **'楽天市場'**
  String get sakeDetailRakuten;

  /// No description provided for @sakeDetailCouldNotOpenTheLink.
  ///
  /// In ja, this message translates to:
  /// **'リンクを開けませんでした。'**
  String get sakeDetailCouldNotOpenTheLink;

  /// No description provided for @sakeDetailSashimiAndGrilledWhiteFish.
  ///
  /// In ja, this message translates to:
  /// **'お刺身・白身魚の塩焼き'**
  String get sakeDetailSashimiAndGrilledWhiteFish;

  /// No description provided for @sakeDetailACleanFinishComplementsTheDelicateFlavor.
  ///
  /// In ja, this message translates to:
  /// **'すっきりしたキレが、魚の繊細な旨みを引き立てます。'**
  String get sakeDetailACleanFinishComplementsTheDelicateFlavor;

  /// No description provided for @sakeDetailSaltGrilledChickenSkewers.
  ///
  /// In ja, this message translates to:
  /// **'焼き鳥（塩）'**
  String get sakeDetailSaltGrilledChickenSkewers;

  /// No description provided for @sakeDetailTheSavoryGrilledFlavorPairsWithA.
  ///
  /// In ja, this message translates to:
  /// **'香ばしさを受け止めながら、後味を軽やかに整えます。'**
  String get sakeDetailTheSavoryGrilledFlavorPairsWithA;

  /// No description provided for @sakeDetailSimmeredFishAndDaikon.
  ///
  /// In ja, this message translates to:
  /// **'ぶり大根・魚の煮付け'**
  String get sakeDetailSimmeredFishAndDaikon;

  /// No description provided for @sakeDetailRichUmamiComplementsTheDashiBasedSeasoning.
  ///
  /// In ja, this message translates to:
  /// **'ふくらみのある旨みが、だしの効いた味付けによく合います。'**
  String get sakeDetailRichUmamiComplementsTheDashiBasedSeasoning;

  /// No description provided for @sakeDetailMushroomRice.
  ///
  /// In ja, this message translates to:
  /// **'きのこの炊き込みご飯'**
  String get sakeDetailMushroomRice;

  /// No description provided for @sakeDetailEnjoyRiceDerivedBodyAlongsideEarthyMushroom.
  ///
  /// In ja, this message translates to:
  /// **'米由来のコクを、きのこの香りと一緒に楽しめます。'**
  String get sakeDetailEnjoyRiceDerivedBodyAlongsideEarthyMushroom;

  /// No description provided for @sakeDetailProsciuttoAndCreamCheese.
  ///
  /// In ja, this message translates to:
  /// **'生ハムとクリームチーズ'**
  String get sakeDetailProsciuttoAndCreamCheese;

  /// No description provided for @sakeDetailAromaticSakePairsWithGentleSaltinessAnd.
  ///
  /// In ja, this message translates to:
  /// **'華やかな香りに、ほどよい塩味とミルキーなコクが寄り添います。'**
  String get sakeDetailAromaticSakePairsWithGentleSaltinessAnd;

  /// No description provided for @sakeDetailTeriyakiChicken.
  ///
  /// In ja, this message translates to:
  /// **'鶏の照り焼き'**
  String get sakeDetailTeriyakiChicken;

  /// No description provided for @sakeDetailTheSweetSavorySauceComplementsASoft.
  ///
  /// In ja, this message translates to:
  /// **'甘辛いタレと重なり、やわらかな余韻を楽しめます。'**
  String get sakeDetailTheSweetSavorySauceComplementsASoft;

  /// No description provided for @sakeDetailUnpasteurized.
  ///
  /// In ja, this message translates to:
  /// **'生'**
  String get sakeDetailUnpasteurized;

  /// No description provided for @sakeDetailTempura.
  ///
  /// In ja, this message translates to:
  /// **'天ぷら'**
  String get sakeDetailTempura;

  /// No description provided for @sakeDetailRefreshingAcidityBalancesTheRichnessOfFried.
  ///
  /// In ja, this message translates to:
  /// **'爽やかな酸味が、揚げ物の香ばしさを軽快にまとめます。'**
  String get sakeDetailRefreshingAcidityBalancesTheRichnessOfFried;

  /// No description provided for @sakeDetailGrilledFishAndSeasonalSideDishes.
  ///
  /// In ja, this message translates to:
  /// **'焼き魚と季節の小鉢'**
  String get sakeDetailGrilledFishAndSeasonalSideDishes;

  /// No description provided for @sakeDetailGentleFlavorsPairWellWithGrilledFish.
  ///
  /// In ja, this message translates to:
  /// **'穏やかな味わいなので、だしを生かした小鉢や焼き魚と合わせやすいです。'**
  String get sakeDetailGentleFlavorsPairWellWithGrilledFish;

  /// No description provided for @sakeDetailPriceUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'価格未登録'**
  String get sakeDetailPriceUnavailable;

  /// No description provided for @sakeDetailTaxIncluded.
  ///
  /// In ja, this message translates to:
  /// **'（税込）'**
  String get sakeDetailTaxIncluded;

  /// No description provided for @sakeDetailExcludingTax.
  ///
  /// In ja, this message translates to:
  /// **'（税別）'**
  String get sakeDetailExcludingTax;

  /// No description provided for @sakeDetailSakeNameCopied.
  ///
  /// In ja, this message translates to:
  /// **'日本酒名をコピーしました'**
  String get sakeDetailSakeNameCopied;

  /// No description provided for @sakeDetailTranslatingProductInformationIntoEnglish.
  ///
  /// In ja, this message translates to:
  /// **'商品情報を英語に翻訳中'**
  String get sakeDetailTranslatingProductInformationIntoEnglish;

  /// No description provided for @sakeDetailEnglishTranslationIsUnavailablePleaseReloadTo.
  ///
  /// In ja, this message translates to:
  /// **'英語の翻訳を取得できませんでした。再読み込みしてお試しください。'**
  String get sakeDetailEnglishTranslationIsUnavailablePleaseReloadTo;

  /// No description provided for @sakeDetailNotesAdded.
  ///
  /// In ja, this message translates to:
  /// **'感想あり'**
  String get sakeDetailNotesAdded;

  /// No description provided for @sakeDetailNoNotes.
  ///
  /// In ja, this message translates to:
  /// **'感想なし'**
  String get sakeDetailNoNotes;

  /// No description provided for @sakeDetailRich.
  ///
  /// In ja, this message translates to:
  /// **'芳醇'**
  String get sakeDetailRich;

  /// No description provided for @sakeDetailJunmai.
  ///
  /// In ja, this message translates to:
  /// **'純米酒'**
  String get sakeDetailJunmai;

  /// No description provided for @sakeDetailJunmaiGinjo.
  ///
  /// In ja, this message translates to:
  /// **'純米吟醸酒'**
  String get sakeDetailJunmaiGinjo;

  /// No description provided for @sakeDetailJunmaiDaiginjo.
  ///
  /// In ja, this message translates to:
  /// **'純米大吟醸酒'**
  String get sakeDetailJunmaiDaiginjo;

  /// No description provided for @sakeDetailTokubetsuJunmai.
  ///
  /// In ja, this message translates to:
  /// **'特別純米酒'**
  String get sakeDetailTokubetsuJunmai;

  /// No description provided for @sakeDetailDaiginjo.
  ///
  /// In ja, this message translates to:
  /// **'大吟醸酒'**
  String get sakeDetailDaiginjo;

  /// No description provided for @sakeDetailGinjo.
  ///
  /// In ja, this message translates to:
  /// **'吟醸酒'**
  String get sakeDetailGinjo;

  /// No description provided for @sakeDetailHonjozo.
  ///
  /// In ja, this message translates to:
  /// **'本醸造酒'**
  String get sakeDetailHonjozo;

  /// No description provided for @sakeDetailTokubetsuHonjozo.
  ///
  /// In ja, this message translates to:
  /// **'特別本醸造酒'**
  String get sakeDetailTokubetsuHonjozo;

  /// No description provided for @sakeDetailFutsushu.
  ///
  /// In ja, this message translates to:
  /// **'普通酒'**
  String get sakeDetailFutsushu;

  /// No description provided for @sakeDetailJunmaiGinjo2.
  ///
  /// In ja, this message translates to:
  /// **'純米吟醸'**
  String get sakeDetailJunmaiGinjo2;

  /// No description provided for @sakeDetailJunmaiDaiginjo2.
  ///
  /// In ja, this message translates to:
  /// **'純米大吟醸'**
  String get sakeDetailJunmaiDaiginjo2;

  /// No description provided for @sakeDetailTokubetsuJunmai2.
  ///
  /// In ja, this message translates to:
  /// **'特別純米'**
  String get sakeDetailTokubetsuJunmai2;

  /// No description provided for @sakeDetailDaiginjo2.
  ///
  /// In ja, this message translates to:
  /// **'大吟醸'**
  String get sakeDetailDaiginjo2;

  /// No description provided for @sakeDetailGinjo2.
  ///
  /// In ja, this message translates to:
  /// **'吟醸'**
  String get sakeDetailGinjo2;

  /// No description provided for @sakeDetailHonjozo2.
  ///
  /// In ja, this message translates to:
  /// **'本醸造'**
  String get sakeDetailHonjozo2;

  /// No description provided for @sakeDetailTokubetsuHonjozo2.
  ///
  /// In ja, this message translates to:
  /// **'特別本醸造'**
  String get sakeDetailTokubetsuHonjozo2;

  /// No description provided for @sakeDetailUnpasteurized2.
  ///
  /// In ja, this message translates to:
  /// **'生酒'**
  String get sakeDetailUnpasteurized2;

  /// No description provided for @sakeDetailUnpasteurizedUndiluted.
  ///
  /// In ja, this message translates to:
  /// **'生原酒'**
  String get sakeDetailUnpasteurizedUndiluted;

  /// No description provided for @sakeDetailUndiluted.
  ///
  /// In ja, this message translates to:
  /// **'原酒'**
  String get sakeDetailUndiluted;

  /// No description provided for @sakeDetailUnfiltered.
  ///
  /// In ja, this message translates to:
  /// **'無濾過'**
  String get sakeDetailUnfiltered;

  /// No description provided for @sakeDetailStoredUnpasteurized.
  ///
  /// In ja, this message translates to:
  /// **'生貯蔵'**
  String get sakeDetailStoredUnpasteurized;

  /// No description provided for @sakeDetailPasteurizedBeforeStorage.
  ///
  /// In ja, this message translates to:
  /// **'生詰'**
  String get sakeDetailPasteurizedBeforeStorage;

  /// No description provided for @sakeDetailHiyaoroshi.
  ///
  /// In ja, this message translates to:
  /// **'ひやおろし'**
  String get sakeDetailHiyaoroshi;

  /// No description provided for @sakeDetailAkiagari.
  ///
  /// In ja, this message translates to:
  /// **'秋あがり'**
  String get sakeDetailAkiagari;

  /// No description provided for @sakeDetailSparkling.
  ///
  /// In ja, this message translates to:
  /// **'スパークリング'**
  String get sakeDetailSparkling;

  /// No description provided for @sakeDetailChilled.
  ///
  /// In ja, this message translates to:
  /// **'冷酒'**
  String get sakeDetailChilled;

  /// No description provided for @sakeDetailRoomTemperature.
  ///
  /// In ja, this message translates to:
  /// **'常温'**
  String get sakeDetailRoomTemperature;

  /// No description provided for @sakeDetailWarm.
  ///
  /// In ja, this message translates to:
  /// **'ぬる燗'**
  String get sakeDetailWarm;

  /// No description provided for @sakeDetailHot.
  ///
  /// In ja, this message translates to:
  /// **'熱燗'**
  String get sakeDetailHot;

  /// No description provided for @sakeDetailYearRound.
  ///
  /// In ja, this message translates to:
  /// **'通年'**
  String get sakeDetailYearRound;

  /// No description provided for @sakeDetailSeasonal.
  ///
  /// In ja, this message translates to:
  /// **'季節限定'**
  String get sakeDetailSeasonal;

  /// No description provided for @sakeDetailSpring.
  ///
  /// In ja, this message translates to:
  /// **'春'**
  String get sakeDetailSpring;

  /// No description provided for @sakeDetailSummer.
  ///
  /// In ja, this message translates to:
  /// **'夏'**
  String get sakeDetailSummer;

  /// No description provided for @sakeDetailAutumn.
  ///
  /// In ja, this message translates to:
  /// **'秋'**
  String get sakeDetailAutumn;

  /// No description provided for @sakeDetailWinter.
  ///
  /// In ja, this message translates to:
  /// **'冬'**
  String get sakeDetailWinter;

  /// No description provided for @sakeDetailPublicName.
  ///
  /// In ja, this message translates to:
  /// **'公開名: {name}'**
  String sakeDetailPublicName(String name);

  /// No description provided for @sakeDetailPhotoSummary.
  ///
  /// In ja, this message translates to:
  /// **'写真 {count}枚 ・ {notes}'**
  String sakeDetailPhotoSummary(int count, String notes);

  /// No description provided for @sakeDetailRatingSummary.
  ///
  /// In ja, this message translates to:
  /// **'みんなの評価 {rating}、{count}件'**
  String sakeDetailRatingSummary(String rating, int count);

  /// No description provided for @sakeDetailReviewCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件'**
  String sakeDetailReviewCount(int count);

  /// No description provided for @sakeDetailVerifiedDate.
  ///
  /// In ja, this message translates to:
  /// **'{date}確認'**
  String sakeDetailVerifiedDate(String date);

  /// No description provided for @sakeDetailOrangePurpleThisSake.
  ///
  /// In ja, this message translates to:
  /// **'橙・紫：このお酒'**
  String get sakeDetailOrangePurpleThisSake;

  /// No description provided for @sakeDetailBlueYourPreferences.
  ///
  /// In ja, this message translates to:
  /// **'青：あなたの好きな傾向'**
  String get sakeDetailBlueYourPreferences;

  /// No description provided for @sakeDetailMoreFromThisBrand.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄の商品'**
  String get sakeDetailMoreFromThisBrand;

  /// No description provided for @sakeDetailCouldNotLoadProductsRetry.
  ///
  /// In ja, this message translates to:
  /// **'商品を取得できませんでした。再試行'**
  String get sakeDetailCouldNotLoadProductsRetry;

  /// No description provided for @sakeDetailThereAreNoOtherProductsFromThis.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄のほかの商品はまだありません'**
  String get sakeDetailThereAreNoOtherProductsFromThis;

  /// No description provided for @sakeDetailNewestFirst.
  ///
  /// In ja, this message translates to:
  /// **'新着順'**
  String get sakeDetailNewestFirst;

  /// No description provided for @sakeDetailOldestFirst.
  ///
  /// In ja, this message translates to:
  /// **'古い順'**
  String get sakeDetailOldestFirst;

  /// No description provided for @sakeDetailBestMatch.
  ///
  /// In ja, this message translates to:
  /// **'マッチ度順'**
  String get sakeDetailBestMatch;

  /// No description provided for @sakeDetailCouldNotLoadTasteMatchesRetry.
  ///
  /// In ja, this message translates to:
  /// **'マッチ度を取得できませんでした。再試行'**
  String get sakeDetailCouldNotLoadTasteMatchesRetry;

  /// No description provided for @sakeDetailViewDetails.
  ///
  /// In ja, this message translates to:
  /// **'詳細を見る'**
  String get sakeDetailViewDetails;

  /// No description provided for @sakeDetailYouCanChooseAnotherCandidate.
  ///
  /// In ja, this message translates to:
  /// **'候補から変更できます'**
  String get sakeDetailYouCanChooseAnotherCandidate;

  /// No description provided for @sakeDetailSelected.
  ///
  /// In ja, this message translates to:
  /// **'選択中'**
  String get sakeDetailSelected;

  /// No description provided for @sakeDetailChooseThisProduct.
  ///
  /// In ja, this message translates to:
  /// **'この商品に変更'**
  String get sakeDetailChooseThisProduct;

  /// No description provided for @sakeDetailSearchAndSelectByName.
  ///
  /// In ja, this message translates to:
  /// **'名前で探して選ぶ'**
  String get sakeDetailSearchAndSelectByName;

  /// No description provided for @sakeDetailAiFoundMoreCandidates.
  ///
  /// In ja, this message translates to:
  /// **'AIが追加候補を見つけました'**
  String get sakeDetailAiFoundMoreCandidates;

  /// No description provided for @sakeDetailThisInformationIsNotEnoughToIdentify.
  ///
  /// In ja, this message translates to:
  /// **'この情報だけでは商品を特定できませんでした'**
  String get sakeDetailThisInformationIsNotEnoughToIdentify;

  /// No description provided for @sakeDetailReviewTheNewlyFoundSake.
  ///
  /// In ja, this message translates to:
  /// **'新発見のお酒を確認'**
  String get sakeDetailReviewTheNewlyFoundSake;

  /// No description provided for @sakeDetailTakeALabelPhotoToConfirm.
  ///
  /// In ja, this message translates to:
  /// **'ラベルを撮影して確認'**
  String get sakeDetailTakeALabelPhotoToConfirm;

  /// No description provided for @sakeDetailSakeSummary.
  ///
  /// In ja, this message translates to:
  /// **'お酒の簡易情報'**
  String get sakeDetailSakeSummary;

  /// No description provided for @sakeDetailSampleFictionalProduct.
  ///
  /// In ja, this message translates to:
  /// **'サンプル（架空の商品）'**
  String get sakeDetailSampleFictionalProduct;

  /// No description provided for @sakeDetailAiEstimateForReference.
  ///
  /// In ja, this message translates to:
  /// **'AI推定・参考情報'**
  String get sakeDetailAiEstimateForReference;

  /// No description provided for @sakeDetailSetYourPreferencesToSeeYourTaste.
  ///
  /// In ja, this message translates to:
  /// **'好みを設定するとマッチ度を表示できます。'**
  String get sakeDetailSetYourPreferencesToSeeYourTaste;

  /// No description provided for @sakeDetailSakeCharacteristics.
  ///
  /// In ja, this message translates to:
  /// **'お酒の特徴'**
  String get sakeDetailSakeCharacteristics;

  /// No description provided for @sakeDetailCouldNotLoadMoreInformationReferTo.
  ///
  /// In ja, this message translates to:
  /// **'情報を取得できませんでした。読み取った説明を参考にしてください。'**
  String get sakeDetailCouldNotLoadMoreInformationReferTo;

  /// No description provided for @sakeDetailScannedDescription.
  ///
  /// In ja, this message translates to:
  /// **'読み取った説明'**
  String get sakeDetailScannedDescription;

  /// No description provided for @sakeDetailSortBy.
  ///
  /// In ja, this message translates to:
  /// **'並び替え：{order}'**
  String sakeDetailSortBy(String order);

  /// No description provided for @sakeDetailAroma.
  ///
  /// In ja, this message translates to:
  /// **'香り'**
  String get sakeDetailAroma;

  /// No description provided for @sakeDetailUmamiAndBody.
  ///
  /// In ja, this message translates to:
  /// **'旨味・コク'**
  String get sakeDetailUmamiAndBody;

  /// No description provided for @sakeDetailLight.
  ///
  /// In ja, this message translates to:
  /// **'軽快'**
  String get sakeDetailLight;

  /// No description provided for @sakeDetailBalanced.
  ///
  /// In ja, this message translates to:
  /// **'バランス'**
  String get sakeDetailBalanced;

  /// No description provided for @fixedUseTheSelectedSakeForThisMenuItem.
  ///
  /// In ja, this message translates to:
  /// **'選んだお酒を、このメニューの結果に反映します。'**
  String get fixedUseTheSelectedSakeForThisMenuItem;

  /// No description provided for @fixedSearchByBrandOrProductName.
  ///
  /// In ja, this message translates to:
  /// **'銘柄・商品名で検索'**
  String get fixedSearchByBrandOrProductName;

  /// No description provided for @fixedSearchFailedPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'検索できませんでした。もう一度お試しください。'**
  String get fixedSearchFailedPleaseTryAgain;

  /// No description provided for @fixedSelect.
  ///
  /// In ja, this message translates to:
  /// **'選択'**
  String get fixedSelect;

  /// No description provided for @fixedOtherOptionsFromThisBrand.
  ///
  /// In ja, this message translates to:
  /// **'この銘柄の他の候補'**
  String get fixedOtherOptionsFromThisBrand;

  /// No description provided for @fixedCouldNotLoadRetry.
  ///
  /// In ja, this message translates to:
  /// **'取得できませんでした。再試行'**
  String get fixedCouldNotLoadRetry;

  /// No description provided for @fixedDiscoverSakeByRegionAndFlavor.
  ///
  /// In ja, this message translates to:
  /// **'産地と味わいから、気になる日本酒を探せます。'**
  String get fixedDiscoverSakeByRegionAndFlavor;

  /// No description provided for @fixedNoSakeMatchedYourFiltersTryBroadeningYourSearch.
  ///
  /// In ja, this message translates to:
  /// **'条件に合う日本酒が見つかりませんでした。条件を少しゆるめてお試しください。'**
  String get fixedNoSakeMatchedYourFiltersTryBroadeningYourSearch;

  /// No description provided for @fixedYourTasteBasedOnYourPicks.
  ///
  /// In ja, this message translates to:
  /// **'推しから見たあなたの好み'**
  String get fixedYourTasteBasedOnYourPicks;

  /// No description provided for @fixedYourSignInStatusHasChanged.
  ///
  /// In ja, this message translates to:
  /// **'ログイン状態が変わりました。'**
  String get fixedYourSignInStatusHasChanged;

  /// No description provided for @fixedDiscardYourChanges.
  ///
  /// In ja, this message translates to:
  /// **'編集内容を破棄しますか？'**
  String get fixedDiscardYourChanges;

  /// No description provided for @fixedKeepEditing.
  ///
  /// In ja, this message translates to:
  /// **'編集を続ける'**
  String get fixedKeepEditing;

  /// No description provided for @fixedDiscard.
  ///
  /// In ja, this message translates to:
  /// **'破棄する'**
  String get fixedDiscard;

  /// No description provided for @fixedEditPicks.
  ///
  /// In ja, this message translates to:
  /// **'推しを編集'**
  String get fixedEditPicks;

  /// No description provided for @fixedMySevenPicks.
  ///
  /// In ja, this message translates to:
  /// **'わたしの推し7本'**
  String get fixedMySevenPicks;

  /// No description provided for @fixedReloadPicks.
  ///
  /// In ja, this message translates to:
  /// **'推しを読み込み直す'**
  String get fixedReloadPicks;

  /// No description provided for @fixedAnalyzeTasteFromPicks.
  ///
  /// In ja, this message translates to:
  /// **'推しから好みを解析'**
  String get fixedAnalyzeTasteFromPicks;

  /// No description provided for @fixedYourPublicComment.
  ///
  /// In ja, this message translates to:
  /// **'公開するひとこと'**
  String get fixedYourPublicComment;

  /// No description provided for @fixedConfirm.
  ///
  /// In ja, this message translates to:
  /// **'決定'**
  String get fixedConfirm;

  /// No description provided for @fixedChooseFromSavedSake.
  ///
  /// In ja, this message translates to:
  /// **'保存酒から選ぶ'**
  String get fixedChooseFromSavedSake;

  /// No description provided for @fixedFilterSavedSake.
  ///
  /// In ja, this message translates to:
  /// **'保存酒を絞り込む'**
  String get fixedFilterSavedSake;

  /// No description provided for @fixedSearchAndChooseAProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品を検索して選択'**
  String get fixedSearchAndChooseAProduct;

  /// No description provided for @fixedSelected.
  ///
  /// In ja, this message translates to:
  /// **'選択済み'**
  String get fixedSelected;

  /// No description provided for @fixedSearchAllSake.
  ///
  /// In ja, this message translates to:
  /// **'すべてのお酒から探す'**
  String get fixedSearchAllSake;

  /// No description provided for @fixedReload.
  ///
  /// In ja, this message translates to:
  /// **'読み込み直す'**
  String get fixedReload;

  /// No description provided for @fixedEveryoneSSevenPicks.
  ///
  /// In ja, this message translates to:
  /// **'みんなの推し7本'**
  String get fixedEveryoneSSevenPicks;

  /// No description provided for @fixedAddYourPicks.
  ///
  /// In ja, this message translates to:
  /// **'推しを登録'**
  String get fixedAddYourPicks;

  /// No description provided for @fixedLoadMore.
  ///
  /// In ja, this message translates to:
  /// **'続きを見る'**
  String get fixedLoadMore;

  /// No description provided for @fixedCommunityPicks.
  ///
  /// In ja, this message translates to:
  /// **'みんなの推し'**
  String get fixedCommunityPicks;

  /// No description provided for @fixedSevenFavorites.
  ///
  /// In ja, this message translates to:
  /// **'至高の7本'**
  String get fixedSevenFavorites;

  /// No description provided for @fixedTastePreferences.
  ///
  /// In ja, this message translates to:
  /// **'好みの傾向'**
  String get fixedTastePreferences;

  /// No description provided for @fixedThisSakeIsCurrentlyPrivate.
  ///
  /// In ja, this message translates to:
  /// **'現在は非公開のお酒です'**
  String get fixedThisSakeIsCurrentlyPrivate;

  /// No description provided for @fixedFavoritePlaces.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りのお店一覧'**
  String get fixedFavoritePlaces;

  /// No description provided for @fixedSuggestionDismissedYourRecordIsStillSaved.
  ///
  /// In ja, this message translates to:
  /// **'この案内を外しました。記録は残っています。'**
  String get fixedSuggestionDismissedYourRecordIsStillSaved;

  /// No description provided for @fixedAddAPlace.
  ///
  /// In ja, this message translates to:
  /// **'場所を登録する'**
  String get fixedAddAPlace;

  /// No description provided for @fixedPinTheSakeYouEnjoyedOrMenusYouFound.
  ///
  /// In ja, this message translates to:
  /// **'飲んだお酒や見つけたメニューを、地図に残してみませんか。'**
  String get fixedPinTheSakeYouEnjoyedOrMenusYouFound;

  /// No description provided for @fixedEnlargePhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真を拡大'**
  String get fixedEnlargePhoto;

  /// No description provided for @fixedAddAPlaceLabel.
  ///
  /// In ja, this message translates to:
  /// **'場所を登録'**
  String get fixedAddAPlaceLabel;

  /// No description provided for @fixedIDonTRemember.
  ///
  /// In ja, this message translates to:
  /// **'覚えていない'**
  String get fixedIDonTRemember;

  /// No description provided for @fixedViewMapWithoutLocationAccess.
  ///
  /// In ja, this message translates to:
  /// **'現在地を使わずに地図を見る'**
  String get fixedViewMapWithoutLocationAccess;

  /// No description provided for @fixedSakeMap.
  ///
  /// In ja, this message translates to:
  /// **'日本酒マップ'**
  String get fixedSakeMap;

  /// No description provided for @fixedFilterPlacesBySakeName.
  ///
  /// In ja, this message translates to:
  /// **'日本酒名で店舗を絞り込む'**
  String get fixedFilterPlacesBySakeName;

  /// No description provided for @fixedGoToMyLocation.
  ///
  /// In ja, this message translates to:
  /// **'現在地へ移動'**
  String get fixedGoToMyLocation;

  /// No description provided for @fixedOpenInMaps.
  ///
  /// In ja, this message translates to:
  /// **'マップで開く'**
  String get fixedOpenInMaps;

  /// No description provided for @fixedViewOnTheSakeMap.
  ///
  /// In ja, this message translates to:
  /// **'日本酒マップで見る'**
  String get fixedViewOnTheSakeMap;

  /// No description provided for @fixedGoogleMaps.
  ///
  /// In ja, this message translates to:
  /// **'Googleマップ'**
  String get fixedGoogleMaps;

  /// No description provided for @fixedSkip.
  ///
  /// In ja, this message translates to:
  /// **'スキップ'**
  String get fixedSkip;

  /// No description provided for @fixedRemovePlace.
  ///
  /// In ja, this message translates to:
  /// **'店舗登録を削除'**
  String get fixedRemovePlace;

  /// No description provided for @fixedWhichSakeIsIt.
  ///
  /// In ja, this message translates to:
  /// **'どの日本酒ですか？'**
  String get fixedWhichSakeIsIt;

  /// No description provided for @fixedNoneOfThese.
  ///
  /// In ja, this message translates to:
  /// **'該当する日本酒がありません'**
  String get fixedNoneOfThese;

  /// No description provided for @fixedViewSakeDetails.
  ///
  /// In ja, this message translates to:
  /// **'お酒の詳細を確認'**
  String get fixedViewSakeDetails;

  /// No description provided for @fixedPrivacyPolicy.
  ///
  /// In ja, this message translates to:
  /// **'プライバシーポリシー'**
  String get fixedPrivacyPolicy;

  /// No description provided for @fixedContactUs.
  ///
  /// In ja, this message translates to:
  /// **'お問い合わせ'**
  String get fixedContactUs;

  /// No description provided for @fixedDeleteThisRecord.
  ///
  /// In ja, this message translates to:
  /// **'この記録を削除しますか？'**
  String get fixedDeleteThisRecord;

  /// No description provided for @fixedThisDeletesTheSavedSakeAndItsPhotosPlaces.
  ///
  /// In ja, this message translates to:
  /// **'保存したお酒と、写真・場所・感想などの記録を削除します。この操作は取り消せません。'**
  String get fixedThisDeletesTheSavedSakeAndItsPhotosPlaces;

  /// No description provided for @fixedReloadPhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真を読み込み直す'**
  String get fixedReloadPhoto;

  /// No description provided for @fixedTo.
  ///
  /// In ja, this message translates to:
  /// **'まで'**
  String get fixedTo;

  /// No description provided for @fixedMySevenPicksLabel.
  ///
  /// In ja, this message translates to:
  /// **'私の推し7本'**
  String get fixedMySevenPicksLabel;

  /// No description provided for @fixedShareYourSevenFavoriteSakeWithEveryone.
  ///
  /// In ja, this message translates to:
  /// **'あなたの好きな日本酒top7をみんなに教えてあげよう！'**
  String get fixedShareYourSevenFavoriteSakeWithEveryone;

  /// No description provided for @fixedAddYourPicksLabel.
  ///
  /// In ja, this message translates to:
  /// **'推しを登録する'**
  String get fixedAddYourPicksLabel;

  /// No description provided for @fixedBlockedUsers.
  ///
  /// In ja, this message translates to:
  /// **'ブロックしたユーザー'**
  String get fixedBlockedUsers;

  /// No description provided for @fixedYouHavenTBlockedAnyone.
  ///
  /// In ja, this message translates to:
  /// **'ブロックしたユーザーはいません。'**
  String get fixedYouHavenTBlockedAnyone;

  /// No description provided for @fixedCouldNotLoadTheMapRetry.
  ///
  /// In ja, this message translates to:
  /// **'地図を取得できませんでした。再試行'**
  String get fixedCouldNotLoadTheMapRetry;

  /// No description provided for @fixedOpenYourFullMap.
  ///
  /// In ja, this message translates to:
  /// **'あなたの地図を大きいマップで見る'**
  String get fixedOpenYourFullMap;

  /// No description provided for @fixedOpenFullMap.
  ///
  /// In ja, this message translates to:
  /// **'大きいマップで見る'**
  String get fixedOpenFullMap;

  /// No description provided for @fixedYourPreferencesArenTSetYet.
  ///
  /// In ja, this message translates to:
  /// **'好みはまだ設定されていません'**
  String get fixedYourPreferencesArenTSetYet;

  /// No description provided for @fixedChooseSweetDryOrOtherTastesToSeeYour.
  ///
  /// In ja, this message translates to:
  /// **'甘口・辛口などを選ぶと、あなたの好みマッチ度を表示できます。'**
  String get fixedChooseSweetDryOrOtherTastesToSeeYour;

  /// No description provided for @fixedSetPreferences.
  ///
  /// In ja, this message translates to:
  /// **'好みを選ぶ'**
  String get fixedSetPreferences;

  /// No description provided for @fixedCouldNotLoadMatchScoresPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'マッチ度を取得できませんでした。もう一度お試しください。'**
  String get fixedCouldNotLoadMatchScoresPleaseTryAgain;

  /// No description provided for @fixedContactAndReporting.
  ///
  /// In ja, this message translates to:
  /// **'お問い合わせ・通報について'**
  String get fixedContactAndReporting;

  /// No description provided for @fixedNoneOfTheseAddAsRead.
  ///
  /// In ja, this message translates to:
  /// **'この中にない・そのまま追加'**
  String get fixedNoneOfTheseAddAsRead;

  /// No description provided for @fixedChooseYourSake.
  ///
  /// In ja, this message translates to:
  /// **'お酒えらび'**
  String get fixedChooseYourSake;

  /// No description provided for @fixedHowItWorks.
  ///
  /// In ja, this message translates to:
  /// **'使い方'**
  String get fixedHowItWorks;

  /// No description provided for @fixedComparisonCart.
  ///
  /// In ja, this message translates to:
  /// **'比較カート'**
  String get fixedComparisonCart;

  /// No description provided for @fixedTapForDetails.
  ///
  /// In ja, this message translates to:
  /// **'タップで詳しく'**
  String get fixedTapForDetails;

  /// No description provided for @fixedRemove.
  ///
  /// In ja, this message translates to:
  /// **'解除'**
  String get fixedRemove;

  /// No description provided for @fixedSakeActions.
  ///
  /// In ja, this message translates to:
  /// **'お酒の操作'**
  String get fixedSakeActions;

  /// No description provided for @fixedRemoveFromCart.
  ///
  /// In ja, this message translates to:
  /// **'カートから外す'**
  String get fixedRemoveFromCart;

  /// No description provided for @fixedTasteProfileUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'味わい未取得'**
  String get fixedTasteProfileUnavailable;

  /// No description provided for @fixedChooseAMoodToSeeMatchScores.
  ///
  /// In ja, this message translates to:
  /// **'気分を選ぶとマッチ度を表示'**
  String get fixedChooseAMoodToSeeMatchScores;

  /// No description provided for @fixedScanToAdd.
  ///
  /// In ja, this message translates to:
  /// **'撮影して追加'**
  String get fixedScanToAdd;

  /// No description provided for @fixedAddFromPhotos.
  ///
  /// In ja, this message translates to:
  /// **'写真から追加'**
  String get fixedAddFromPhotos;

  /// No description provided for @fixedWhatKindOfSakeAreYouLookingFor.
  ///
  /// In ja, this message translates to:
  /// **'どんなお酒を選びたい？'**
  String get fixedWhatKindOfSakeAreYouLookingFor;

  /// No description provided for @fixedChooseOneFewer.
  ///
  /// In ja, this message translates to:
  /// **'1本減らす'**
  String get fixedChooseOneFewer;

  /// No description provided for @fixedChooseOneMore.
  ///
  /// In ja, this message translates to:
  /// **'1本増やす'**
  String get fixedChooseOneMore;

  /// No description provided for @fixedIncludeLimitedEditions.
  ///
  /// In ja, this message translates to:
  /// **'限定ものも気になる'**
  String get fixedIncludeLimitedEditions;

  /// No description provided for @fixedSeeRecommendations.
  ///
  /// In ja, this message translates to:
  /// **'この条件でおすすめを見る'**
  String get fixedSeeRecommendations;

  /// No description provided for @fixedForMoreResultsUseAIAnalysisInTheTop.
  ///
  /// In ja, this message translates to:
  /// **'さらに右上のAI解析から追加検索が可能です'**
  String get fixedForMoreResultsUseAIAnalysisInTheTop;

  /// No description provided for @fixedThatSNotSake.
  ///
  /// In ja, this message translates to:
  /// **'日本酒じゃないじゃーん！'**
  String get fixedThatSNotSake;

  /// No description provided for @fixedPleasePhotographASakeLabel.
  ///
  /// In ja, this message translates to:
  /// **'日本酒のラベルを撮影してね。'**
  String get fixedPleasePhotographASakeLabel;

  /// No description provided for @fixedAFaceWasDetected.
  ///
  /// In ja, this message translates to:
  /// **'人の顔が検出されました'**
  String get fixedAFaceWasDetected;

  /// No description provided for @fixedPleaseRetakeThePhotoWithoutAnyFaces.
  ///
  /// In ja, this message translates to:
  /// **'顔が写らないように撮影してください。'**
  String get fixedPleaseRetakeThePhotoWithoutAnyFaces;

  /// No description provided for @fixedSearchAgainWithThisPhoto.
  ///
  /// In ja, this message translates to:
  /// **'この写真でもう一度探す'**
  String get fixedSearchAgainWithThisPhoto;

  /// No description provided for @fixedSearchByName.
  ///
  /// In ja, this message translates to:
  /// **'名前から検索する'**
  String get fixedSearchByName;

  /// No description provided for @fixedYouCanAddOrEditPlacesNotesAndTaste.
  ///
  /// In ja, this message translates to:
  /// **'場所や感想、味わいは後からでも追加・変更できます。'**
  String get fixedYouCanAddOrEditPlacesNotesAndTaste;

  /// No description provided for @fixedNotes.
  ///
  /// In ja, this message translates to:
  /// **'ひとこと・感想'**
  String get fixedNotes;

  /// No description provided for @fixedSignInToScanLabels.
  ///
  /// In ja, this message translates to:
  /// **'ラベル撮影にはログインが必要です'**
  String get fixedSignInToScanLabels;

  /// No description provided for @fixedPleaseSignInToConsentToImageUseAnd.
  ///
  /// In ja, this message translates to:
  /// **'撮影画像の利用同意と、画像・評価の管理のためログインしてください。'**
  String get fixedPleaseSignInToConsentToImageUseAnd;

  /// No description provided for @fixedHowYourPhotosAreUsed.
  ///
  /// In ja, this message translates to:
  /// **'撮影画像の利用について'**
  String get fixedHowYourPhotosAreUsed;

  /// No description provided for @fixedLabelPhotosCapturedWithThisFeatureWillBeUsed.
  ///
  /// In ja, this message translates to:
  /// **'この機能で撮影した酒瓶のラベル画像は、次の用途で必ず利用されます。'**
  String get fixedLabelPhotosCapturedWithThisFeatureWillBeUsed;

  /// No description provided for @fixedDisplayToOtherUsersOnThisSakeSDetail.
  ///
  /// In ja, this message translates to:
  /// **'・このお酒の詳細画面で、他のユーザーにも表示'**
  String get fixedDisplayToOtherUsersOnThisSakeSDetail;

  /// No description provided for @fixedTrainingAndImprovingAILabelMatching.
  ///
  /// In ja, this message translates to:
  /// **'・AIラベル照合機能の学習・精度向上'**
  String get fixedTrainingAndImprovingAILabelMatching;

  /// No description provided for @fixedPhotographOnlyTheBottleLabelAvoidFacesNamesAddresses.
  ///
  /// In ja, this message translates to:
  /// **'人物の顔、氏名、住所、伝票などの個人情報が写らないよう、酒瓶のラベルだけを撮影してください。投稿後は、お酒の詳細画面から自分の画像を削除できます。ただし、削除前にAIの学習・精度向上に利用された結果を取り消すことはできません。'**
  String get fixedPhotographOnlyTheBottleLabelAvoidFacesNamesAddresses;

  /// No description provided for @fixedAgreeAndScanALabel.
  ///
  /// In ja, this message translates to:
  /// **'上記に同意してラベルを撮影する'**
  String get fixedAgreeAndScanALabel;

  /// No description provided for @fixedAgreeAndContinue.
  ///
  /// In ja, this message translates to:
  /// **'同意して進む'**
  String get fixedAgreeAndContinue;

  /// No description provided for @fixedOurAppHasANewName.
  ///
  /// In ja, this message translates to:
  /// **'アプリ名変更のお知らせ！'**
  String get fixedOurAppHasANewName;

  /// No description provided for @fixedRemoveFromTheTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインから削除しますか？'**
  String get fixedRemoveFromTheTimeline;

  /// No description provided for @fixedYourSavedSakePhotosAndNotesWillRemainPosts.
  ///
  /// In ja, this message translates to:
  /// **'保存したお酒・写真・感想などの記録は残ります。Xに投稿済みの内容は削除されません。'**
  String get fixedYourSavedSakePhotosAndNotesWillRemainPosts;

  /// No description provided for @fixedRemovedFromTheTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインから削除しました。'**
  String get fixedRemovedFromTheTimeline;

  /// No description provided for @fixedCouldNotDeletePleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'削除できませんでした。もう一度お試しください。'**
  String get fixedCouldNotDeletePleaseTryAgain;

  /// No description provided for @fixedBlockThisUser.
  ///
  /// In ja, this message translates to:
  /// **'このユーザーをブロックしますか？'**
  String get fixedBlockThisUser;

  /// No description provided for @fixedYouWonTSeeThisUserSPostsYou.
  ///
  /// In ja, this message translates to:
  /// **'このユーザーの投稿が表示されなくなります。マイページの設定から解除できます。'**
  String get fixedYouWonTSeeThisUserSPostsYou;

  /// No description provided for @fixedBlock.
  ///
  /// In ja, this message translates to:
  /// **'ブロックする'**
  String get fixedBlock;

  /// No description provided for @fixedUserBlocked.
  ///
  /// In ja, this message translates to:
  /// **'ブロックしました。'**
  String get fixedUserBlocked;

  /// No description provided for @fixedCouldNotBlockThisUserPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'ブロックできませんでした。もう一度お試しください。'**
  String get fixedCouldNotBlockThisUserPleaseTryAgain;

  /// No description provided for @fixedRemoveFromTimeline.
  ///
  /// In ja, this message translates to:
  /// **'タイムラインから削除'**
  String get fixedRemoveFromTimeline;

  /// No description provided for @fixedReportPost.
  ///
  /// In ja, this message translates to:
  /// **'投稿を通報する'**
  String get fixedReportPost;

  /// No description provided for @fixedBlockUser.
  ///
  /// In ja, this message translates to:
  /// **'ユーザーをブロックする'**
  String get fixedBlockUser;

  /// No description provided for @fixedUnderMaintenance.
  ///
  /// In ja, this message translates to:
  /// **'現在メンテナンス中です'**
  String get fixedUnderMaintenance;

  /// No description provided for @fixedNoPlacesOrNotesRecordedYet.
  ///
  /// In ja, this message translates to:
  /// **'場所や感想はまだ記録されていません。'**
  String get fixedNoPlacesOrNotesRecordedYet;

  /// No description provided for @fixedYouVeRefreshedThisMonthSRecommendationsTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'今月の再選定は済んでいます。次回は来月お試しください。'**
  String get fixedYouVeRefreshedThisMonthSRecommendationsTryAgain;

  /// No description provided for @fixedSetYourTastePreferencesFirst.
  ///
  /// In ja, this message translates to:
  /// **'先に「好きなお酒の傾向」を登録してください。'**
  String get fixedSetYourTastePreferencesFirst;

  /// No description provided for @fixedCouldNotRefreshRecommendations.
  ///
  /// In ja, this message translates to:
  /// **'おすすめの再選定に失敗しました。'**
  String get fixedCouldNotRefreshRecommendations;

  /// No description provided for @fixedSakeYouMightLike.
  ///
  /// In ja, this message translates to:
  /// **'あなたが好きそうな日本酒'**
  String get fixedSakeYouMightLike;

  /// No description provided for @fixedHelp.
  ///
  /// In ja, this message translates to:
  /// **'ヘルプ'**
  String get fixedHelp;

  /// No description provided for @fixedReplayTutorial.
  ///
  /// In ja, this message translates to:
  /// **'もう一度チュートリアルを見る'**
  String get fixedReplayTutorial;

  /// No description provided for @fixedCouldNotSavePreferencesPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'好みを保存できませんでした。もう一度お試しください。'**
  String get fixedCouldNotSavePreferencesPleaseTryAgain;

  /// No description provided for @fixedCouldNotRemoveSavedSakePleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'保存解除できませんでした。もう一度お試しください。'**
  String get fixedCouldNotRemoveSavedSakePleaseTryAgain;

  /// No description provided for @fixedSortSavedSake.
  ///
  /// In ja, this message translates to:
  /// **'保存酒の並び替え'**
  String get fixedSortSavedSake;

  /// No description provided for @fixedNewestFirst.
  ///
  /// In ja, this message translates to:
  /// **'新しい順'**
  String get fixedNewestFirst;

  /// No description provided for @fixedSetYourTastePreferencesToSeeRecommendationsYouCan.
  ///
  /// In ja, this message translates to:
  /// **'「好きなお酒の傾向」を登録すると表示されます。おすすめは月1回入れ替えられます。'**
  String get fixedSetYourTastePreferencesToSeeRecommendationsYouCan;

  /// No description provided for @fixedAnalyzingYourTasteFromYourPicks.
  ///
  /// In ja, this message translates to:
  /// **'推しのお酒から好みを解析しています…'**
  String get fixedAnalyzingYourTasteFromYourPicks;

  /// No description provided for @fixedSaveAsMyPreferences.
  ///
  /// In ja, this message translates to:
  /// **'好みに登録する'**
  String get fixedSaveAsMyPreferences;

  /// No description provided for @fixedSaving.
  ///
  /// In ja, this message translates to:
  /// **'登録中…'**
  String get fixedSaving;

  /// No description provided for @fixedNoRecordsYet.
  ///
  /// In ja, this message translates to:
  /// **'まだ記録がありません'**
  String get fixedNoRecordsYet;

  /// No description provided for @fixedAddNotesPlacesOrTasteDetailsToRevisitThem.
  ///
  /// In ja, this message translates to:
  /// **'感想や場所、味わいを記録すると、ここで振り返れます。'**
  String get fixedAddNotesPlacesOrTasteDetailsToRevisitThem;

  /// No description provided for @fixedFavoritePlacesLabel.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りのお店'**
  String get fixedFavoritePlacesLabel;

  /// No description provided for @fixedNoFavoritePlacesYet.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りのお店はまだありません。'**
  String get fixedNoFavoritePlacesYet;

  /// No description provided for @fixedSelectAPlaceOnTheMapAndTapThe.
  ///
  /// In ja, this message translates to:
  /// **'地図でお店を選び、星を押すとここに保存できます。'**
  String get fixedSelectAPlaceOnTheMapAndTapThe;

  /// No description provided for @fixedAddAPlaceToASakeRecordToSee.
  ///
  /// In ja, this message translates to:
  /// **'お酒に場所を登録すると\nここにピンが表示されます。'**
  String get fixedAddAPlaceToASakeRecordToSee;

  /// No description provided for @fixedSevenPicksFromPeopleWithSimilarTastes.
  ///
  /// In ja, this message translates to:
  /// **'この人と好みが近い人の推し7本'**
  String get fixedSevenPicksFromPeopleWithSimilarTastes;

  /// No description provided for @fixedClosestTaste.
  ///
  /// In ja, this message translates to:
  /// **'好みが近い順'**
  String get fixedClosestTaste;

  /// No description provided for @fixedSignatureThree.
  ///
  /// In ja, this message translates to:
  /// **'不動の3本'**
  String get fixedSignatureThree;

  /// No description provided for @fixedFourFavorites.
  ///
  /// In ja, this message translates to:
  /// **'推し4本'**
  String get fixedFourFavorites;

  /// No description provided for @fixedFromFourFavorites.
  ///
  /// In ja, this message translates to:
  /// **'推し4本から'**
  String get fixedFromFourFavorites;

  /// No description provided for @fixedPublish.
  ///
  /// In ja, this message translates to:
  /// **'公開する'**
  String get fixedPublish;

  /// No description provided for @fixedMakePrivate.
  ///
  /// In ja, this message translates to:
  /// **'非公開にする'**
  String get fixedMakePrivate;

  /// No description provided for @fixedEditComment.
  ///
  /// In ja, this message translates to:
  /// **'ひとことを編集'**
  String get fixedEditComment;

  /// No description provided for @fixedReorderOrSwapSlots.
  ///
  /// In ja, this message translates to:
  /// **'順番・枠を入れ替える'**
  String get fixedReorderOrSwapSlots;

  /// No description provided for @fixedChooseAnotherSake.
  ///
  /// In ja, this message translates to:
  /// **'別のお酒を選ぶ'**
  String get fixedChooseAnotherSake;

  /// No description provided for @fixedRemoveFromThisSlot.
  ///
  /// In ja, this message translates to:
  /// **'この枠から外す'**
  String get fixedRemoveFromThisSlot;

  /// No description provided for @fixedChooseASlotToSwap.
  ///
  /// In ja, this message translates to:
  /// **'入れ替え先を選ぶ'**
  String get fixedChooseASlotToSwap;

  /// No description provided for @fixedChooseYourFavoriteSake.
  ///
  /// In ja, this message translates to:
  /// **'推しのお酒を選ぶ'**
  String get fixedChooseYourFavoriteSake;

  /// No description provided for @fixedNoPublicPicksYet.
  ///
  /// In ja, this message translates to:
  /// **'公開されている推しはまだありません。'**
  String get fixedNoPublicPicksYet;

  /// No description provided for @fixedNoPicksAvailableForTasteComparisonYet.
  ///
  /// In ja, this message translates to:
  /// **'好みを比較できる推しはまだありません。'**
  String get fixedNoPicksAvailableForTasteComparisonYet;

  /// No description provided for @fixedUnnamedSake.
  ///
  /// In ja, this message translates to:
  /// **'名称未登録'**
  String get fixedUnnamedSake;

  /// No description provided for @fixedNoSavedSakeYet.
  ///
  /// In ja, this message translates to:
  /// **'保存酒はまだありません。'**
  String get fixedNoSavedSakeYet;

  /// No description provided for @fixedNoMatchingSavedSake.
  ///
  /// In ja, this message translates to:
  /// **'一致する保存酒がありません。'**
  String get fixedNoMatchingSavedSake;

  /// No description provided for @fixedYourSelectedSakeCommentAndTastePreferencesYourMy.
  ///
  /// In ja, this message translates to:
  /// **'選んだお酒とひとこと、あなたの好みの傾向（マイページのチャート）が公開されます。'**
  String get fixedYourSelectedSakeCommentAndTastePreferencesYourMy;

  /// No description provided for @fixedAddYourPicksLabelLabel.
  ///
  /// In ja, this message translates to:
  /// **'推しを登録してね'**
  String get fixedAddYourPicksLabelLabel;

  /// No description provided for @fixedSAKEPEDIAIsNowSAKEMIKKEAllYourRecordsAre.
  ///
  /// In ja, this message translates to:
  /// **'SAKEPEDIAは、SAKE MIKKEに名前が変わりました。これまでの記録はそのまま使えます。これからもよろしくお願いします。'**
  String get fixedSAKEPEDIAIsNowSAKEMIKKEAllYourRecordsAre;

  /// No description provided for @fixedNoOtherProductsFromThisBrandYet.
  ///
  /// In ja, this message translates to:
  /// **'同じ銘柄の他の商品はまだありません'**
  String get fixedNoOtherProductsFromThisBrandYet;

  /// No description provided for @fixedPleaseSignInAgain.
  ///
  /// In ja, this message translates to:
  /// **'ログインし直してください。'**
  String get fixedPleaseSignInAgain;

  /// No description provided for @fixedCouldNotLoadYourRecordsPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'記録を読み込めませんでした。もう一度お試しください。'**
  String get fixedCouldNotLoadYourRecordsPleaseTryAgain;

  /// No description provided for @fixedCouldNotSavePleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'保存できませんでした。もう一度お試しください。'**
  String get fixedCouldNotSavePleaseTryAgain;

  /// No description provided for @fixedChooseAPlaceThatCanBeShownOnThe.
  ///
  /// In ja, this message translates to:
  /// **'地図に表示できるお店を選んでください。'**
  String get fixedChooseAPlaceThatCanBeShownOnThe;

  /// No description provided for @fixedSavedOnThisDeviceYouCanRetrySyncingFrom.
  ///
  /// In ja, this message translates to:
  /// **'端末に保存しました。同期は記録画面から再試行できます。'**
  String get fixedSavedOnThisDeviceYouCanRetrySyncingFrom;

  /// No description provided for @fixedNoRecordsAvailableToAddAPlaceTo.
  ///
  /// In ja, this message translates to:
  /// **'場所を登録できる記録はありません'**
  String get fixedNoRecordsAvailableToAddAPlaceTo;

  /// No description provided for @fixedCouldNotLoadThePhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真を読み込めませんでした'**
  String get fixedCouldNotLoadThePhoto;

  /// No description provided for @fixedAllPlaces.
  ///
  /// In ja, this message translates to:
  /// **'すべての店舗'**
  String get fixedAllPlaces;

  /// No description provided for @fixedMyPlaces.
  ///
  /// In ja, this message translates to:
  /// **'自分の登録'**
  String get fixedMyPlaces;

  /// No description provided for @fixedCouldNotOpenTheMapPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'地図を開けませんでした。もう一度お試しください。'**
  String get fixedCouldNotOpenTheMapPleaseTryAgain;

  /// No description provided for @fixedCouldNotLoadTheImage.
  ///
  /// In ja, this message translates to:
  /// **'画像を読み込めませんでした。'**
  String get fixedCouldNotLoadTheImage;

  /// No description provided for @fixedMenu.
  ///
  /// In ja, this message translates to:
  /// **'メニュー'**
  String get fixedMenu;

  /// No description provided for @fixedLoadingTasteProfile.
  ///
  /// In ja, this message translates to:
  /// **'味わいプロフィールを取得中'**
  String get fixedLoadingTasteProfile;

  /// No description provided for @fixedCouldNotLoadSakeDetailsPleaseTryAgainLater.
  ///
  /// In ja, this message translates to:
  /// **'お酒の詳細を確認できませんでした。時間をおいて、もう一度お試しください。'**
  String get fixedCouldNotLoadSakeDetailsPleaseTryAgainLater;

  /// No description provided for @fixedCouldNotRemoveThisItemPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'解除できませんでした。もう一度お試しください。'**
  String get fixedCouldNotRemoveThisItemPleaseTryAgain;

  /// No description provided for @fixedYourMap.
  ///
  /// In ja, this message translates to:
  /// **'あなたの地図'**
  String get fixedYourMap;

  /// No description provided for @fixedWhichSakeWouldYouLikeToAdd.
  ///
  /// In ja, this message translates to:
  /// **'どのお酒を追加する？'**
  String get fixedWhichSakeWouldYouLikeToAdd;

  /// No description provided for @fixedWhichSakeIsItLabel.
  ///
  /// In ja, this message translates to:
  /// **'どのお酒ですか？'**
  String get fixedWhichSakeIsItLabel;

  /// No description provided for @fixedChooseYourSakeDemo.
  ///
  /// In ja, this message translates to:
  /// **'お酒えらび・デモ'**
  String get fixedChooseYourSakeDemo;

  /// No description provided for @fixedScanShelfCardsOrMenusOneAtATime.
  ///
  /// In ja, this message translates to:
  /// **'説明カードやメニューを1件ずつ撮影'**
  String get fixedScanShelfCardsOrMenusOneAtATime;

  /// No description provided for @fixedCollectAndCompareSakeYouLike.
  ///
  /// In ja, this message translates to:
  /// **'気になるお酒を集めて比較'**
  String get fixedCollectAndCompareSakeYouLike;

  /// No description provided for @fixedChooseYourMoodAndQuantityForRecommendations.
  ///
  /// In ja, this message translates to:
  /// **'気分と本数を選んで、おすすめを確認'**
  String get fixedChooseYourMoodAndQuantityForRecommendations;

  /// No description provided for @fixedScansCountTowardYourMenuAnalysisAllowanceTheCart.
  ///
  /// In ja, this message translates to:
  /// **'読み取りはメニュー解析の利用回数に含まれます。カートは20本まで。写真はカートに保存しません。'**
  String get fixedScansCountTowardYourMenuAnalysisAllowanceTheCart;

  /// No description provided for @fixedAIDescriptionsTasteProfilesAndMatchScoresAreEstimates.
  ///
  /// In ja, this message translates to:
  /// **'AI推定の説明・味わい・マッチ度は参考情報です。限定品は説明の記載を参考にし、希少性を保証するものではありません。サンプルは架空の商品です。'**
  String get fixedAIDescriptionsTasteProfilesAndMatchScoresAreEstimates;

  /// No description provided for @fixedYourAccountHasChangedPleaseReopenThisScreen.
  ///
  /// In ja, this message translates to:
  /// **'アカウントが変わりました。画面を開き直してください。'**
  String get fixedYourAccountHasChangedPleaseReopenThisScreen;

  /// No description provided for @fixedSakeToTry.
  ///
  /// In ja, this message translates to:
  /// **'気になるお酒'**
  String get fixedSakeToTry;

  /// No description provided for @fixedRecommendationsForNow.
  ///
  /// In ja, this message translates to:
  /// **'今のおすすめ'**
  String get fixedRecommendationsForNow;

  /// No description provided for @fixedHowManyWouldYouLike.
  ///
  /// In ja, this message translates to:
  /// **'何本選ぶ？'**
  String get fixedHowManyWouldYouLike;

  /// No description provided for @fixedChooseTheMoodYouReIn.
  ///
  /// In ja, this message translates to:
  /// **'飲みたい気分をひとつ選んでね'**
  String get fixedChooseTheMoodYouReIn;

  /// No description provided for @fixedRecentlyViewedSake.
  ///
  /// In ja, this message translates to:
  /// **'最近見た日本酒'**
  String get fixedRecentlyViewedSake;

  /// No description provided for @fixedSakeSuggestions.
  ///
  /// In ja, this message translates to:
  /// **'候補の日本酒'**
  String get fixedSakeSuggestions;

  /// No description provided for @fixedCanTFindItTryAIAnalysisInThe.
  ///
  /// In ja, this message translates to:
  /// **'候補になければ右上のAI解析！'**
  String get fixedCanTFindItTryAIAnalysisInThe;

  /// No description provided for @fixedCouldNotSaveToPhotosAllowPhotoAdditionsIn.
  ///
  /// In ja, this message translates to:
  /// **'写真ライブラリに保存できませんでした。端末の設定で写真への追加を許可してください。解析は続けます。'**
  String get fixedCouldNotSaveToPhotosAllowPhotoAdditionsIn;

  /// No description provided for @fixedNoProductImage.
  ///
  /// In ja, this message translates to:
  /// **'商品画像なし'**
  String get fixedNoProductImage;

  /// No description provided for @fixedNoImage.
  ///
  /// In ja, this message translates to:
  /// **'画像なし'**
  String get fixedNoImage;

  /// No description provided for @fixedYouCanNoteThePlaceWhileYouWait.
  ///
  /// In ja, this message translates to:
  /// **'場所だけ、先にメモできます。'**
  String get fixedYouCanNoteThePlaceWhileYouWait;

  /// No description provided for @fixedCouldNotLoadThePhotoUsageTerms.
  ///
  /// In ja, this message translates to:
  /// **'撮影画像の利用条件を確認できませんでした。'**
  String get fixedCouldNotLoadThePhotoUsageTerms;

  /// No description provided for @fixedCouldNotSaveYourConsentPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'同意を保存できませんでした。もう一度お試しください。'**
  String get fixedCouldNotSaveYourConsentPleaseTryAgain;

  /// No description provided for @fixedYourAccountHasChangedPleaseReopenTheScanner.
  ///
  /// In ja, this message translates to:
  /// **'アカウントが変わりました。もう一度スキャンを開いてください。'**
  String get fixedYourAccountHasChangedPleaseReopenTheScanner;

  /// No description provided for @fixedCheckingYourSavedSake.
  ///
  /// In ja, this message translates to:
  /// **'保存件数を確認しています…'**
  String get fixedCheckingYourSavedSake;

  /// No description provided for @fixedNoScannedSakeYet.
  ///
  /// In ja, this message translates to:
  /// **'調べたお酒はまだありません'**
  String get fixedNoScannedSakeYet;

  /// No description provided for @fixedYourRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録した内容'**
  String get fixedYourRecord;

  /// No description provided for @fixedUnpublish.
  ///
  /// In ja, this message translates to:
  /// **'公開を取り下げる'**
  String get fixedUnpublish;

  /// No description provided for @fixedEmptySlot.
  ///
  /// In ja, this message translates to:
  /// **'空き枠'**
  String get fixedEmptySlot;

  /// No description provided for @fixedCurrentlyPrivate.
  ///
  /// In ja, this message translates to:
  /// **'現在は非公開'**
  String get fixedCurrentlyPrivate;

  /// No description provided for @fixedYouVeAlreadySelectedThisSake.
  ///
  /// In ja, this message translates to:
  /// **'このお酒はすでに選んでいます。'**
  String get fixedYouVeAlreadySelectedThisSake;

  /// No description provided for @fixedYourPicksAreNowPrivate.
  ///
  /// In ja, this message translates to:
  /// **'公開を取り下げました。'**
  String get fixedYourPicksAreNowPrivate;

  /// No description provided for @fixedYourPicksHaveBeenSaved.
  ///
  /// In ja, this message translates to:
  /// **'推しを保存しました。'**
  String get fixedYourPicksHaveBeenSaved;

  /// No description provided for @fixedYourTastePreferencesHaveBeenSaved.
  ///
  /// In ja, this message translates to:
  /// **'好みに登録しました。'**
  String get fixedYourTastePreferencesHaveBeenSaved;

  /// No description provided for @fixedCouldNotSavePleaseTryAgainLabel.
  ///
  /// In ja, this message translates to:
  /// **'登録できませんでした。もう一度お試しください。'**
  String get fixedCouldNotSavePleaseTryAgainLabel;

  /// No description provided for @fixedCouldNotAnalyzeYourTastePleaseTryAgainLater.
  ///
  /// In ja, this message translates to:
  /// **'好みを解析できませんでした。時間をおいてお試しください。'**
  String get fixedCouldNotAnalyzeYourTastePleaseTryAgainLater;

  /// No description provided for @fixedRefreshing.
  ///
  /// In ja, this message translates to:
  /// **'更新中…'**
  String get fixedRefreshing;

  /// No description provided for @fixedRefreshPicks.
  ///
  /// In ja, this message translates to:
  /// **'再選定'**
  String get fixedRefreshPicks;

  /// No description provided for @fixedSeeMore.
  ///
  /// In ja, this message translates to:
  /// **'もっとみる'**
  String get fixedSeeMore;

  /// No description provided for @fixedSorryForTheInterruptionPleaseTryAgainLater.
  ///
  /// In ja, this message translates to:
  /// **'ご不便をおかけしています。しばらくしてからもう一度お試しください。'**
  String get fixedSorryForTheInterruptionPleaseTryAgainLater;

  /// No description provided for @fixedStartWithAnalyze.
  ///
  /// In ja, this message translates to:
  /// **'まずは「解析」から'**
  String get fixedStartWithAnalyze;

  /// No description provided for @fixedSearchByNameOrFilters.
  ///
  /// In ja, this message translates to:
  /// **'名前や条件で探す'**
  String get fixedSearchByNameOrFilters;

  /// No description provided for @fixedCollectStampsForSakeYouDiscover.
  ///
  /// In ja, this message translates to:
  /// **'出会った銘柄を酒印に'**
  String get fixedCollectStampsForSakeYouDiscover;

  /// No description provided for @fixedTheCommunityMap.
  ///
  /// In ja, this message translates to:
  /// **'みんなのマップ'**
  String get fixedTheCommunityMap;

  /// No description provided for @fixedFindSakeToSuitYourTaste.
  ///
  /// In ja, this message translates to:
  /// **'好みに合う一本を見つける'**
  String get fixedFindSakeToSuitYourTaste;

  /// No description provided for @fixedAJourneyThroughSake.
  ///
  /// In ja, this message translates to:
  /// **'日本酒を旅する'**
  String get fixedAJourneyThroughSake;

  /// No description provided for @fixedUseScanALabelForBottlesOrScanA.
  ///
  /// In ja, this message translates to:
  /// **'「ラベルを撮る」はボトル、「メニューを撮る」はメニューへ。「一括解析」は同じ場所のラベル写真を最大10枚まとめて解析・投稿できます。今は案内用の表示です。'**
  String get fixedUseScanALabelForBottlesOrScanA;

  /// No description provided for @fixedUseTheHomeSearchBarToFindSakeBy.
  ///
  /// In ja, this message translates to:
  /// **'ホームの検索欄から、お酒の名前や条件で探せます。気になる一本の詳細を見てみましょう。'**
  String get fixedUseTheHomeSearchBarToFindSakeBy;

  /// No description provided for @fixedCollectStampsFromSakeYouScanOrRecordBrowse.
  ///
  /// In ja, this message translates to:
  /// **'自分で解析したお酒の詳細や、飲んだ記録から酒印を集められます。全国・県別で見返せます。'**
  String get fixedCollectStampsFromSakeYouScanOrRecordBrowse;

  /// No description provided for @fixedFindPlacesWithRecordedSakeOnTheMapSwitch.
  ///
  /// In ja, this message translates to:
  /// **'お酒が登録されたお店を地図で探せます。「すべての店舗」と「自分の登録」を切り替え、お酒の名前でも絞り込めます。'**
  String get fixedFindPlacesWithRecordedSakeOnTheMapSwitch;

  /// No description provided for @fixedViewSavedSakeFavoritesAndMenuHistoryTogetherAdd.
  ///
  /// In ja, this message translates to:
  /// **'保存したお酒・お気に入り・メニュー解析履歴をまとめて確認。飲んだ感想や場所を残したり、好みの設定を変更したりできます。'**
  String get fixedViewSavedSakeFavoritesAndMenuHistoryTogetherAdd;

  /// No description provided for @fixedSetYourTastePreferencesInMyPageToPersonalize.
  ///
  /// In ja, this message translates to:
  /// **'マイページで好きなお酒の傾向を設定すると、おすすめや好みマッチ度の参考になります。新しい一本を探すきっかけに。'**
  String get fixedSetYourTastePreferencesInMyPageToPersonalize;

  /// No description provided for @fixedExploreTheSakeOthersHaveDiscoveredTapAPost.
  ///
  /// In ja, this message translates to:
  /// **'みんなのお酒との出会いを見てみましょう。気になる投稿はタップして詳細へ。「もっと見る」で一覧を開けます。'**
  String get fixedExploreTheSakeOthersHaveDiscoveredTapAPost;

  /// No description provided for @fixedPinchToZoomThenTapAPrefectureToBrowse.
  ///
  /// In ja, this message translates to:
  /// **'地図をピンチで拡大して県をタップ。銘柄・商品や県別の記録一覧を見られます。記録した商品数で県の色が変わり、10商品以上でオレンジになります。'**
  String get fixedPinchToZoomThenTapAPrefectureToBrowse;

  /// No description provided for @fixedMakeEverySakeAMemory.
  ///
  /// In ja, this message translates to:
  /// **'一杯の出会いを、日々の思い出に'**
  String get fixedMakeEverySakeAMemory;

  /// No description provided for @fixedScanExploreAndRememberDiscoverYourNextFavoriteNLet.
  ///
  /// In ja, this message translates to:
  /// **'撮って調べる。記録する。次の一本に出会う。\nSAKE MIKKEの使い方を、画面に沿ってご案内します。'**
  String get fixedScanExploreAndRememberDiscoverYourNextFavoriteNLet;

  /// No description provided for @fixedGetStarted.
  ///
  /// In ja, this message translates to:
  /// **'はじめる'**
  String get fixedGetStarted;

  /// No description provided for @fixedTakeATour.
  ///
  /// In ja, this message translates to:
  /// **'使い方を見る'**
  String get fixedTakeATour;

  /// No description provided for @fixedYourSavedSakeFavoriteFlavorsAndMemoriesAllIn.
  ///
  /// In ja, this message translates to:
  /// **'保存した一本も、好きな味も。\nあなたのお酒の記録を、ここにまとめます。'**
  String get fixedYourSavedSakeFavoriteFlavorsAndMemoriesAllIn;

  /// No description provided for @fixedProfileAndPoints.
  ///
  /// In ja, this message translates to:
  /// **'プロフィール・ポイント'**
  String get fixedProfileAndPoints;

  /// No description provided for @fixedSavedSake.
  ///
  /// In ja, this message translates to:
  /// **'保存したお酒'**
  String get fixedSavedSake;

  /// No description provided for @fixedMenuHistory.
  ///
  /// In ja, this message translates to:
  /// **'メニュー解析履歴'**
  String get fixedMenuHistory;

  /// No description provided for @fixedManageYourProfileOrSignInHereTapYour.
  ///
  /// In ja, this message translates to:
  /// **'プロフィールの設定やログインはこちらから。うらやま・マップ貢献ポイントやバッジは、タップすると詳しく確認できます。'**
  String get fixedManageYourProfileOrSignInHereTapYour;

  /// No description provided for @fixedRevisitSakeYouVeScannedAndSavedTapA.
  ///
  /// In ja, this message translates to:
  /// **'スキャンして保存したお酒を振り返れます。お酒をタップして、写真や飲んだ場所などの記録を確認しましょう。'**
  String get fixedRevisitSakeYouVeScannedAndSavedTapA;

  /// No description provided for @fixedRevisitMenusYouVeScannedOpenAHistoryEntry.
  ///
  /// In ja, this message translates to:
  /// **'撮影・解析したメニューを見返せます。履歴を開くと、お酒の詳細や好みマッチ度を確認できます。'**
  String get fixedRevisitMenusYouVeScannedOpenAHistoryEntry;

  /// No description provided for @fixedSeeSakeWithRecordedPlacesOnYourOwnMap.
  ///
  /// In ja, this message translates to:
  /// **'場所を登録したお酒を、自分の地図で振り返れます。地図をタップすると「自分の登録」に絞った大きなマップが開きます。'**
  String get fixedSeeSakeWithRecordedPlacesOnYourOwnMap;

  /// No description provided for @fixedTapTheHeartOnSakeYouLikeToKeep.
  ///
  /// In ja, this message translates to:
  /// **'気になるお酒はハートでお気に入りに。好きな一本をまとめて見返せます。'**
  String get fixedTapTheHeartOnSakeYouLikeToKeep;

  /// No description provided for @fixedAddAtLeastTwoFavoritesToAnalyzeYourTaste.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りを２つ以上登録すると「お気に入りからお酒診断」を使えます。好きな味を自分で入力することもでき、マッチ度やおすすめに反映されます。'**
  String get fixedAddAtLeastTwoFavoritesToAnalyzeYourTaste;

  /// No description provided for @fixedUpdatingCart.
  ///
  /// In ja, this message translates to:
  /// **'カートを更新中…'**
  String get fixedUpdatingCart;

  /// No description provided for @fixedFilter.
  ///
  /// In ja, this message translates to:
  /// **'絞り込む'**
  String get fixedFilter;

  /// No description provided for @fixedRefineYourChoices.
  ///
  /// In ja, this message translates to:
  /// **'こだわりで絞り込む'**
  String get fixedRefineYourChoices;

  /// No description provided for @fixedSurpriseMe.
  ///
  /// In ja, this message translates to:
  /// **'おまかせ'**
  String get fixedSurpriseMe;

  /// No description provided for @fixedCrispAndDry.
  ///
  /// In ja, this message translates to:
  /// **'すっきり辛口'**
  String get fixedCrispAndDry;

  /// No description provided for @fixedRichAndSavory.
  ///
  /// In ja, this message translates to:
  /// **'しっかり旨み'**
  String get fixedRichAndSavory;

  /// No description provided for @fixedGentleSweetness.
  ///
  /// In ja, this message translates to:
  /// **'やさしい甘み'**
  String get fixedGentleSweetness;

  /// No description provided for @fixedFreshAcidity.
  ///
  /// In ja, this message translates to:
  /// **'爽やかな酸味'**
  String get fixedFreshAcidity;

  /// No description provided for @fixedCouldNotLoad.
  ///
  /// In ja, this message translates to:
  /// **'取得できませんでした'**
  String get fixedCouldNotLoad;

  /// No description provided for @fixedReloadLabel.
  ///
  /// In ja, this message translates to:
  /// **'もう一度読み込む'**
  String get fixedReloadLabel;

  /// No description provided for @fixedYouVeReachedYourSavedSakeLimit.
  ///
  /// In ja, this message translates to:
  /// **'保存酒の上限に達しました'**
  String get fixedYouVeReachedYourSavedSakeLimit;

  /// No description provided for @fixedScanSakeYouDLikeToTry.
  ///
  /// In ja, this message translates to:
  /// **'気になるお酒を撮ろう'**
  String get fixedScanSakeYouDLikeToTry;

  /// No description provided for @fixedShelfCardsOrMenusBothWork.
  ///
  /// In ja, this message translates to:
  /// **'説明カードも、メニューも。'**
  String get fixedShelfCardsOrMenusBothWork;

  /// No description provided for @fixedScan.
  ///
  /// In ja, this message translates to:
  /// **'撮る'**
  String get fixedScan;

  /// No description provided for @fixedCollect.
  ///
  /// In ja, this message translates to:
  /// **'集める'**
  String get fixedCollect;

  /// No description provided for @fixedChoose.
  ///
  /// In ja, this message translates to:
  /// **'選ぶ'**
  String get fixedChoose;

  /// No description provided for @fixedTryASample.
  ///
  /// In ja, this message translates to:
  /// **'サンプルで試す'**
  String get fixedTryASample;

  /// No description provided for @fixedSignInToScanMenus.
  ///
  /// In ja, this message translates to:
  /// **'メニュー解析にはログインが必要です'**
  String get fixedSignInToScanMenus;

  /// No description provided for @fixedPleaseSignInToSaveAnalysisResultsAndTrack.
  ///
  /// In ja, this message translates to:
  /// **'解析結果の保存と利用回数の管理のため、ログインしてください。'**
  String get fixedPleaseSignInToSaveAnalysisResultsAndTrack;

  /// No description provided for @fixedLocationServicesAreOffTurnThemOnInSettings.
  ///
  /// In ja, this message translates to:
  /// **'端末の位置情報がオフになっています。設定からオンにすると、近くのお店を探せます。'**
  String get fixedLocationServicesAreOffTurnThemOnInSettings;

  /// No description provided for @fixedAllowLocationAccessToFindPlacesNearby.
  ///
  /// In ja, this message translates to:
  /// **'位置情報を許可すると、現在地の近くのお店を探せます。'**
  String get fixedAllowLocationAccessToFindPlacesNearby;

  /// No description provided for @fixedCouldNotGetYourLocationCheckYourConnectionAnd.
  ///
  /// In ja, this message translates to:
  /// **'現在地を取得できませんでした。通信状況や位置情報の設定をご確認ください。'**
  String get fixedCouldNotGetYourLocationCheckYourConnectionAnd;

  /// No description provided for @fixedAllowLocationAccess.
  ///
  /// In ja, this message translates to:
  /// **'位置情報を許可する'**
  String get fixedAllowLocationAccess;

  /// No description provided for @fixedTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度試す'**
  String get fixedTryAgain;

  /// No description provided for @fixedTasteMatch.
  ///
  /// In ja, this message translates to:
  /// **'好みマッチ度'**
  String get fixedTasteMatch;

  /// No description provided for @fixedTodaySMoodMatch.
  ///
  /// In ja, this message translates to:
  /// **'今日の気分マッチ度'**
  String get fixedTodaySMoodMatch;

  /// No description provided for @fixedYouVeAlreadyAnalyzedYourTasteThisMonthPlease.
  ///
  /// In ja, this message translates to:
  /// **'今月の好み再解析は済んでいます。次回は来月お試しください。'**
  String get fixedYouVeAlreadyAnalyzedYourTasteThisMonthPlease;

  /// No description provided for @fixedCouldNotAnalyzeYourTastePleaseTryAgainLaterLabel.
  ///
  /// In ja, this message translates to:
  /// **'好みの解析に失敗しました。時間をおいてもう一度お試しください。'**
  String get fixedCouldNotAnalyzeYourTastePleaseTryAgainLaterLabel;

  /// No description provided for @fixedYouVeAlreadyUsedThisMonthSTasteAnalysis.
  ///
  /// In ja, this message translates to:
  /// **'今月のAI好み解析は利用済みです。次回は来月お試しください。'**
  String get fixedYouVeAlreadyUsedThisMonthSTasteAnalysis;

  /// No description provided for @fixedCouldNotAnalyzeYourTastePleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'好みの解析に失敗しました。もう一度お試しください。'**
  String get fixedCouldNotAnalyzeYourTastePleaseTryAgain;

  /// No description provided for @fixedCouldNotTranslateYourTasteSummaryPleaseTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'好みの翻訳に失敗しました。もう一度お試しください。'**
  String get fixedCouldNotTranslateYourTasteSummaryPleaseTryAgain;

  /// No description provided for @fixedPleaseReopenTheLatestAnalysisResult.
  ///
  /// In ja, this message translates to:
  /// **'最新の解析結果を開き直してください。'**
  String get fixedPleaseReopenTheLatestAnalysisResult;

  /// No description provided for @fixedYourPicksDonTHaveEnoughTasteDataFor.
  ///
  /// In ja, this message translates to:
  /// **'推しのお酒に、解析に使える味わいデータがまだありません。'**
  String get fixedYourPicksDonTHaveEnoughTasteDataFor;

  /// No description provided for @auditListLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'一覧を取得できませんでした。'**
  String get auditListLoadFailed;

  /// No description provided for @auditUser.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー'**
  String get auditUser;

  /// No description provided for @auditUnblocking.
  ///
  /// In ja, this message translates to:
  /// **'解除中…'**
  String get auditUnblocking;

  /// No description provided for @auditIdentityUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー情報を確認できませんでした。画面を開き直してください。'**
  String get auditIdentityUnavailable;

  /// No description provided for @auditUnknownSake.
  ///
  /// In ja, this message translates to:
  /// **'名称不明の日本酒'**
  String get auditUnknownSake;

  /// No description provided for @auditSweetness.
  ///
  /// In ja, this message translates to:
  /// **'甘み'**
  String get auditSweetness;

  /// No description provided for @auditBody.
  ///
  /// In ja, this message translates to:
  /// **'コク'**
  String get auditBody;

  /// No description provided for @auditFinish.
  ///
  /// In ja, this message translates to:
  /// **'キレ'**
  String get auditFinish;

  /// No description provided for @auditDryness.
  ///
  /// In ja, this message translates to:
  /// **'辛さ'**
  String get auditDryness;

  /// No description provided for @auditSearching.
  ///
  /// In ja, this message translates to:
  /// **'検索中…'**
  String get auditSearching;

  /// No description provided for @auditSearchFilters.
  ///
  /// In ja, this message translates to:
  /// **'この条件で検索'**
  String get auditSearchFilters;

  /// No description provided for @auditSearchFailed.
  ///
  /// In ja, this message translates to:
  /// **'検索に失敗しました。通信状況を確認してもう一度お試しください。'**
  String get auditSearchFailed;

  /// No description provided for @auditNotice.
  ///
  /// In ja, this message translates to:
  /// **'お知らせ'**
  String get auditNotice;

  /// No description provided for @auditCartLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'比較カートを読み込めませんでした。'**
  String get auditCartLoadFailed;

  /// No description provided for @auditSelectTextArea.
  ///
  /// In ja, this message translates to:
  /// **'文字を読み取る範囲を選んでください'**
  String get auditSelectTextArea;

  /// No description provided for @auditReadingName.
  ///
  /// In ja, this message translates to:
  /// **'商品名と説明文を読み取り中…'**
  String get auditReadingName;

  /// No description provided for @auditCheckingTaste.
  ///
  /// In ja, this message translates to:
  /// **'味わいとマッチ度を確認中…'**
  String get auditCheckingTaste;

  /// No description provided for @auditReadSaveFailed.
  ///
  /// In ja, this message translates to:
  /// **'読み取りまたは保存ができませんでした。通信状況を確認して、もう一度お試しください。'**
  String get auditReadSaveFailed;

  /// No description provided for @auditCart20.
  ///
  /// In ja, this message translates to:
  /// **'比較カートは20件までです。'**
  String get auditCart20;

  /// No description provided for @auditCart20Remove.
  ///
  /// In ja, this message translates to:
  /// **'比較カートは20件までです。不要な候補を外してください。'**
  String get auditCart20Remove;

  /// No description provided for @auditPhotoLogin.
  ///
  /// In ja, this message translates to:
  /// **'写真の読み取りにはログインが必要です。マイページからログインしてください。'**
  String get auditPhotoLogin;

  /// No description provided for @auditReadNameFailed.
  ///
  /// In ja, this message translates to:
  /// **'商品名を読み取れませんでした。範囲を絞って撮り直してください。'**
  String get auditReadNameFailed;

  /// No description provided for @auditTasteUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'味わい情報を取得できなかったため、文字だけを追加します。マッチ度は未算出です。'**
  String get auditTasteUnavailable;

  /// No description provided for @auditAlreadyInCart.
  ///
  /// In ja, this message translates to:
  /// **'このお酒はすでにカートに入っています。'**
  String get auditAlreadyInCart;

  /// No description provided for @auditCartSaveFailed.
  ///
  /// In ja, this message translates to:
  /// **'カートを保存できませんでした。'**
  String get auditCartSaveFailed;

  /// No description provided for @auditMakeRoom.
  ///
  /// In ja, this message translates to:
  /// **'カートの空きを作ってください。'**
  String get auditMakeRoom;

  /// No description provided for @auditSampleFailed.
  ///
  /// In ja, this message translates to:
  /// **'サンプルを追加できませんでした。'**
  String get auditSampleFailed;

  /// No description provided for @auditChooseMood.
  ///
  /// In ja, this message translates to:
  /// **'今、飲みたい気分を選んでください。'**
  String get auditChooseMood;

  /// No description provided for @auditComparisonInfo.
  ///
  /// In ja, this message translates to:
  /// **'今の条件を比較できる情報が足りません。気分を選ぶか、説明のある候補を追加してください。'**
  String get auditComparisonInfo;

  /// No description provided for @auditNoPlaces.
  ///
  /// In ja, this message translates to:
  /// **'登録した場所はまだありません。'**
  String get auditNoPlaces;

  /// No description provided for @auditNoPlacesInArea.
  ///
  /// In ja, this message translates to:
  /// **'この範囲には店舗と日本酒の登録がありません。'**
  String get auditNoPlacesInArea;

  /// No description provided for @auditMapSearchFailed.
  ///
  /// In ja, this message translates to:
  /// **'日本酒を検索できませんでした。'**
  String get auditMapSearchFailed;

  /// No description provided for @auditMapLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'地図の店舗情報を取得できませんでした。'**
  String get auditMapLoadFailed;

  /// No description provided for @auditFavoritesLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りを読み込めませんでした。もう一度お試しください。'**
  String get auditFavoritesLoadFailed;

  /// No description provided for @auditFavoriteAdded.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りに追加しました'**
  String get auditFavoriteAdded;

  /// No description provided for @auditFavoriteRemoved.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りから外しました'**
  String get auditFavoriteRemoved;

  /// No description provided for @auditFavoriteFailed.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りを保存できませんでした。もう一度お試しください。'**
  String get auditFavoriteFailed;

  /// No description provided for @auditRemoveFavorite.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りから外す'**
  String get auditRemoveFavorite;

  /// No description provided for @auditAddFavorite.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りに登録'**
  String get auditAddFavorite;

  /// No description provided for @auditRecordDeleted.
  ///
  /// In ja, this message translates to:
  /// **'記録を削除しました。'**
  String get auditRecordDeleted;

  /// No description provided for @auditRecordDeleteFailed.
  ///
  /// In ja, this message translates to:
  /// **'削除できませんでした。通信状態を確認してもう一度お試しください。'**
  String get auditRecordDeleteFailed;

  /// No description provided for @auditPreviousAnalysis.
  ///
  /// In ja, this message translates to:
  /// **'前の解析が処理中です。完了してからもう一度お試しください。'**
  String get auditPreviousAnalysis;

  /// No description provided for @auditFaceDetected.
  ///
  /// In ja, this message translates to:
  /// **'人の顔が検出されました。顔が写らないように撮影してください。'**
  String get auditFaceDetected;

  /// No description provided for @auditSavedLimit.
  ///
  /// In ja, this message translates to:
  /// **'保存酒が上限に達しています。マイページで保存を解除してから、もう一度お試しください。'**
  String get auditSavedLimit;

  /// No description provided for @auditRetakeFront.
  ///
  /// In ja, this message translates to:
  /// **'表ラベルを撮り直す'**
  String get auditRetakeFront;

  /// No description provided for @auditDry.
  ///
  /// In ja, this message translates to:
  /// **'辛口'**
  String get auditDry;

  /// No description provided for @auditUmami.
  ///
  /// In ja, this message translates to:
  /// **'旨み'**
  String get auditUmami;

  /// No description provided for @mapAddedWithinWeek.
  ///
  /// In ja, this message translates to:
  /// **'登録から1週間以内'**
  String get mapAddedWithinWeek;

  /// No description provided for @mapAddedWithinFortnight.
  ///
  /// In ja, this message translates to:
  /// **'登録から2週間以内'**
  String get mapAddedWithinFortnight;

  /// No description provided for @mapAddedWithinMonth.
  ///
  /// In ja, this message translates to:
  /// **'登録から1か月以内'**
  String get mapAddedWithinMonth;

  /// No description provided for @mapAddedOverMonthAgo.
  ///
  /// In ja, this message translates to:
  /// **'登録から1か月以上前'**
  String get mapAddedOverMonthAgo;

  /// No description provided for @mapStockDisclaimer.
  ///
  /// In ja, this message translates to:
  /// **'登録情報は、現在の在庫を保証するものではありません。'**
  String get mapStockDisclaimer;

  /// No description provided for @scanReviewRecord.
  ///
  /// In ja, this message translates to:
  /// **'回答を確認して、記録できます'**
  String get scanReviewRecord;

  /// No description provided for @scanOneQuestion.
  ///
  /// In ja, this message translates to:
  /// **'解析を待つ間に、ひとつだけ'**
  String get scanOneQuestion;

  /// No description provided for @scanSaveAndDetails.
  ///
  /// In ja, this message translates to:
  /// **'記録を保存して詳細へ'**
  String get scanSaveAndDetails;

  /// No description provided for @scanRecordSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存済み'**
  String get scanRecordSaved;

  /// No description provided for @scanUpdateRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録を更新'**
  String get scanUpdateRecord;

  /// No description provided for @scanPreparingRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録を準備中…'**
  String get scanPreparingRecord;

  /// No description provided for @scanPostingX.
  ///
  /// In ja, this message translates to:
  /// **'解析結果を確認してXへ投稿中…'**
  String get scanPostingX;

  /// No description provided for @scanReviewAnswers.
  ///
  /// In ja, this message translates to:
  /// **'回答を確認する'**
  String get scanReviewAnswers;

  /// No description provided for @scanAiInProgress.
  ///
  /// In ja, this message translates to:
  /// **'AI解析中'**
  String get scanAiInProgress;

  /// No description provided for @scanOriginMaster.
  ///
  /// In ja, this message translates to:
  /// **'マスター'**
  String get scanOriginMaster;

  /// No description provided for @scanOriginNew.
  ///
  /// In ja, this message translates to:
  /// **'未登録・追加候補'**
  String get scanOriginNew;

  /// No description provided for @scanOriginCandidate.
  ///
  /// In ja, this message translates to:
  /// **'照合候補'**
  String get scanOriginCandidate;

  /// No description provided for @scanSourceProduct.
  ///
  /// In ja, this message translates to:
  /// **'照合元の商品名：'**
  String get scanSourceProduct;

  /// No description provided for @memoLove.
  ///
  /// In ja, this message translates to:
  /// **'大好き'**
  String get memoLove;

  /// No description provided for @memoWant.
  ///
  /// In ja, this message translates to:
  /// **'飲みたい'**
  String get memoWant;

  /// No description provided for @memoForLater.
  ///
  /// In ja, this message translates to:
  /// **'一旦記録'**
  String get memoForLater;

  /// No description provided for @memoRecommended.
  ///
  /// In ja, this message translates to:
  /// **'紹介された'**
  String get memoRecommended;

  /// No description provided for @memoDislike.
  ///
  /// In ja, this message translates to:
  /// **'苦手'**
  String get memoDislike;

  /// No description provided for @memoRefreshing.
  ///
  /// In ja, this message translates to:
  /// **'スッキリ'**
  String get memoRefreshing;

  /// No description provided for @memoDry.
  ///
  /// In ja, this message translates to:
  /// **'辛い'**
  String get memoDry;

  /// No description provided for @memoSweet.
  ///
  /// In ja, this message translates to:
  /// **'甘い'**
  String get memoSweet;

  /// No description provided for @memoCloudy.
  ///
  /// In ja, this message translates to:
  /// **'にごり'**
  String get memoCloudy;

  /// No description provided for @memoDistinctive.
  ///
  /// In ja, this message translates to:
  /// **'癖がすごい'**
  String get memoDistinctive;

  /// No description provided for @scanWhereEncountered.
  ///
  /// In ja, this message translates to:
  /// **'どこで出会ったお酒？'**
  String get scanWhereEncountered;

  /// No description provided for @scanPlaceSelected.
  ///
  /// In ja, this message translates to:
  /// **'場所を選びました'**
  String get scanPlaceSelected;

  /// No description provided for @scanChoosePlace.
  ///
  /// In ja, this message translates to:
  /// **'お店・場所を選ぶ'**
  String get scanChoosePlace;

  /// No description provided for @scanChoosingPlace.
  ///
  /// In ja, this message translates to:
  /// **'場所を選択中…'**
  String get scanChoosingPlace;

  /// No description provided for @scanContinuePlace.
  ///
  /// In ja, this message translates to:
  /// **'この場所で続ける'**
  String get scanContinuePlace;

  /// No description provided for @scanViewCandidates.
  ///
  /// In ja, this message translates to:
  /// **'候補を見る'**
  String get scanViewCandidates;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
