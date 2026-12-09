// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'SAKE MIKKE';

  @override
  String get navigationSearch => '検索';

  @override
  String get navigationHome => 'ホーム';

  @override
  String get navigationMap => 'マップ';

  @override
  String get newFeatureBadge => 'NEW&便利';

  @override
  String get convenientFeatureBadge => '便利';

  @override
  String get mapSearchShortcut => '地図検索';

  @override
  String get mapSearchShortcutDescription => 'お店から日本酒を探す';

  @override
  String get fastSearchShortcut => '高速ラベル検索';

  @override
  String get fastSearchShortcutDescription => 'ラベルを撮ってすぐ検索';

  @override
  String get scanMethodGoogleLens => 'Google Lens';

  @override
  String get scanMethodChatGpt => 'ChatGPT画像解析';

  @override
  String registeredVenueCount(int count) {
    return '登録店舗 $count件';
  }

  @override
  String get navigationMenuAnalysis => 'メニュー解析';

  @override
  String get navigationRecommendation => 'おすすめ';

  @override
  String get navigationScan => 'スキャン';

  @override
  String get navigationTimeline => 'タイムライン';

  @override
  String get navigationMyPage => 'マイページ';

  @override
  String get newHomeSearchHint => 'いろいろな条件で検索';

  @override
  String get newHomeRecentSakes => '最近調べたお酒';

  @override
  String get newHomeTimeline => 'タイムライン';

  @override
  String get searchPageTitle => '日本酒検索';

  @override
  String get menuSearchPageTitle => 'メニュー検索';

  @override
  String get preferenceSearchPageTitle => '好みで検索';

  @override
  String get helpGuide => '使い方ガイド';

  @override
  String get back => '戻る';

  @override
  String get next => '次へ';

  @override
  String get done => '完了';

  @override
  String get mainSearchHelpTitle => '日本酒検索の使い方';

  @override
  String get menuSearchHelpTitle => 'メニュー検索の使い方';

  @override
  String get myPageHelpTitle => 'マイページの使い方';

  @override
  String get helpBottleFlowTitle => '酒瓶検索の流れ';

  @override
  String get helpBottleFlowDescription =>
      '酒瓶検索タブではカメラボタンから写真を撮影・選択できます。AIがラベルを解析し、日本酒情報を自動で取得します。解析した日本酒は保存ボタンでマイページに追加できます。';

  @override
  String get helpAfterAnalysisTitle => '解析が終わったら';

  @override
  String get helpAfterAnalysisDescription =>
      '銘柄名を入力して「解析だけ」を押すと蔵元や味わいなどの詳細が表示されます。お気に入りや保存を活用して、自分だけのリストを作りましょう。';

  @override
  String get helpMenuCaptureTitle => 'メニューを撮影・アップロード';

  @override
  String get helpMenuCaptureDescription =>
      'メニュー検索タブでは飲食店のメニュー写真をアップロードすると、写っている日本酒を自動でリスト化します。解析が終わるまで画面はそのままお待ちください。';

  @override
  String get helpMenuResultTitle => '解析結果をチェック';

  @override
  String get helpMenuResultDescription =>
      '解析で取得した日本酒をタップすると蔵元や味わい、おすすめ度が表示されます。ハートでお気に入り登録、しおりでマイページに保存して飲み比べメモに活用しましょう。';

  @override
  String get helpSavedListTitle => '保存した日本酒を一覧で確認';

  @override
  String get helpSavedListDescription =>
      'マイページには保存した日本酒やお気に入りがまとまります。タイルをタップすると詳細やメモ、写真を編集できます。';

  @override
  String get helpPreferenceAnalysisTitle => 'お気に入りから好みを解析';

  @override
  String get helpPreferenceAnalysisDescription =>
      '「お気に入り」の日本酒を元にAIがあなたの好みを解析します。解析した傾向は自分で変更することもできます。';

  @override
  String get termsTitle => 'SAKE MIKKE利用規約';

  @override
  String get termsAiUsage =>
      'SAKE MIKKEはGoogle LLCおよびOpenAI社が提供するAIを利用した日本酒特化型のアプリです。以下の内容に抵触する場合サービスがご利用いただけなくなる場合があります。\n\n・不必要な回数のリクエストを送る\n・生成されたデータの商用利用\n・その他Google LLCやOpenAI社が定める規約の違反';

  @override
  String get termsAiDisclaimer =>
      'また、利用するAIの状況によっては応答しない、誤情報、信憑性が疑わしい情報が回答されるなどが発生する可能性がありますが、ユーザーの不都合について開発陣は一切の責任を負いません。ご了承ください。';

  @override
  String get termsAccount =>
      '本サービスではメールアドレスとパスワードによるログインを採用しており、不正利用が疑われる場合には機能の制限またはご利用を停止させていただくことがあります。';

  @override
  String get termsContentPolicy =>
      'ユーザーは以下のような不適切な写真や情報を投稿できません。\n\n・人物が写っている写真\n・暴力、脅迫、差別、ハラスメントなどの表現\n・性的内容（アルコール関連を除く）\n・著作権その他の知的財産権を侵害する内容\n・その他、当社が不適切と判断する内容\n\n本アプリではAIによって酒瓶以外の写真は投稿できない仕組みを採用していますが、不適切な投稿が確認された場合は投稿の非表示や削除を行うことがあります。';

  @override
  String get termsServiceAvailability =>
      '運営上の都合により予告なくサービスを停止・終了する場合があり、その際はサーバーに保存された解析画像や各種データが消去されることがあります。重要なデータは必ずご自身でも保管してください。';

  @override
  String get termsClosing => '以上をご承諾の上、SAKE MIKKEを楽しく使っていただけたらと思います。';

  @override
  String get sakeTrivia => 'SAKE豆知識';

  @override
  String get triviaLoadFailed => '豆知識の読み込みに失敗しました';

  @override
  String get triviaQuestionFallback => 'この豆知識って何？';

  @override
  String get triviaTailOne => '覚えておくと注文のときにちょっと通っぽく語れるんだ。';

  @override
  String get triviaTailTwo => '知っているとペアリングの幅がぐっと広がるんだよね。';

  @override
  String get triviaTailThree => '友だちに披露すると話のタネとして盛り上がるよ。';

  @override
  String get triviaTailFour => '蔵見学や試飲会で自信を持って語れる小ネタなんだ。';

  @override
  String get triviaTailFive => '頭の片隅に入れておくと日本酒選びがもっと楽しくなるんだ。';

  @override
  String get everyoneSake => 'みんなの日本酒';

  @override
  String get publicTimelineEmpty =>
      'まだタイムラインには保存酒がありません。\nほかのユーザーが保存するとここに表示されます。';

  @override
  String get myPosts => '自分のタイムライン投稿';

  @override
  String get myPostsEmpty => 'まだタイムラインに公開した投稿がありません。\nお気に入りのお酒をシェアしてみましょう。';

  @override
  String get understood => '了解';

  @override
  String get envyTutorialTitle => '「うらやま」を送ってみよう';

  @override
  String get envyTutorialDescription =>
      '気になった羨ましい日本酒に気軽Goodを送ろう！\n匿名だから気にせずどんどん押してね。';

  @override
  String get timelineLoginTitle => 'ログインでさらに楽しもう';

  @override
  String get timelineLoginMessage => 'タイムラインから保存・お気に入り・うらやま・報告するにはログインが必要です。';

  @override
  String get rankingLoginMessage => 'ランキングからうらやまを送るにはログインが必要です。';

  @override
  String get dataFetchFailed => 'データの取得に失敗しました。通信環境をご確認ください。';

  @override
  String get reload => '再読み込み';

  @override
  String get envySent => 'うらやまを送信しました！';

  @override
  String get envySendFailed => 'うらやまの送信に失敗しました。通信環境をご確認ください。';

  @override
  String get envyAlready => 'すでにうらやま済みです！';

  @override
  String get reportAccepted => 'ありがとうございました。報告を受け付けました。';

  @override
  String get reportAlready => 'この投稿は既に報告済みです。';

  @override
  String get reportFailed => '報告に失敗しました。通信環境をご確認ください。';

  @override
  String get refresh => '更新';

  @override
  String get envyRankingTitle => '羨ましい日本酒ランキング';

  @override
  String get envyRankingSubtitle => 'うらやまが多い投稿ベスト20をチェック';

  @override
  String tasteLabel(String taste) {
    return '味わい: $taste';
  }

  @override
  String get readMore => '続きを読む';

  @override
  String get anonymousUser => '名無しユーザー';

  @override
  String get reportPostTitle => '投稿を報告しますか？';

  @override
  String get reportPostDescription => '問題のある投稿として運営に報告します。よろしいですか？';

  @override
  String get no => 'いいえ';

  @override
  String get yes => 'はい';

  @override
  String get rankingEmpty => 'まだランキングを表示できる投稿がありません。';

  @override
  String get rankingFetchFailed => 'ランキングを取得できませんでした。時間をおいて再度お試しください。';

  @override
  String get ownPostsLoginRequired => '自分の投稿を表示するにはログインしてください。';

  @override
  String get sessionExpired => '認証の有効期限が切れました。再度ログインしてください。';

  @override
  String get timelineLoginRequired => 'タイムラインを表示するにはログインしてください。';

  @override
  String get preferenceSweet => '甘口';

  @override
  String get preferenceDry => '辛口';

  @override
  String get preferenceClean => 'スッキリ';

  @override
  String get preferenceFruity => 'フルーティ';

  @override
  String get preferenceNigori => 'にごり';

  @override
  String get preferenceSparkling => '微発泡';

  @override
  String get preferenceAcidic => '酸味';

  @override
  String get favoriteSakeQuestion => 'どんな日本酒が好き？';

  @override
  String get selectPreferenceFeatures => '好みの特徴を選んでください（複数選択可）';

  @override
  String get selectAtLeastOne => '少なくとも1つは選択してください';

  @override
  String get preferencesChangeAnytime => 'マイページからいつでも変更できます！';

  @override
  String betaVersion(String version) {
    return 'ベータ版 $version';
  }

  @override
  String get noBottleImages => '保存された酒瓶画像はありません';

  @override
  String get captureBottleHint => '酒瓶検索で画像を撮影してみましょう';

  @override
  String get errorOccurred => 'エラーが発生しました';

  @override
  String get unknownSake => '不明な酒';

  @override
  String capturedDate(String date) {
    return '撮影日: $date';
  }

  @override
  String get deleteBottleImageTitle => '画像を削除';

  @override
  String get deleteBottleImageDescription => 'この酒瓶画像を削除してもよろしいですか？';

  @override
  String get errorSelectImage => '画像の選択に失敗しました';

  @override
  String get unanalyzedBottle => '未分析の酒瓶';

  @override
  String get errorSaveBottleImage => '酒瓶画像の保存に失敗しました';

  @override
  String get errorLoadBottleImages => '酒瓶画像の読み込みに失敗しました';

  @override
  String get errorDeleteBottleImage => '酒瓶画像の削除に失敗しました';

  @override
  String get axisFruity => 'フルーティ';

  @override
  String get axisCalm => '穏やか';

  @override
  String get axisSweetness => '甘味';

  @override
  String get axisDry => '辛口';

  @override
  String get axisSweet => '甘口';

  @override
  String get axisAcidity => '酸味';

  @override
  String get axisLowAcid => '低酸';

  @override
  String get axisHighAcid => '高酸';

  @override
  String get axisUmami => '旨味';

  @override
  String get axisLight => '淡麗';

  @override
  String get axisRich => '濃醇';

  @override
  String get axisFinish => 'キレ';

  @override
  String get axisMellow => 'まろやか';

  @override
  String get axisSharp => 'シャープ';

  @override
  String get axisSpiciness => '辛さ';

  @override
  String get axisGentle => '穏やか';

  @override
  String get axisKick => 'ピリッ';

  @override
  String get tasteTrendSample => '好きなお酒の傾向（サンプル表示）';

  @override
  String get tasteTrend => '好きなお酒の傾向';

  @override
  String get tasteTrendSampleDescription =>
      'お気に入りデータがそろったら、あなた専用のチャートをここに表示します。';

  @override
  String get editTasteProfile => '自分で編集';

  @override
  String get editTasteProfileTitle => '好きなお酒の傾向を編集';

  @override
  String get tasteTrendDescription => 'あなたの好みの傾向です。自分で調整して、マッチ度に反映できます。';

  @override
  String get signedInUsersOnly => 'ログインユーザー限定';

  @override
  String get tasteChartLoginDescription =>
      'お気に入りの日本酒から傾向チャートを自動生成します。ログインして自分専用の分析を確認しましょう。';

  @override
  String get loginToViewChart => 'ログインしてチャートを見る';

  @override
  String get sakeDiagnosisTitle => 'お気に入りからお酒診断';

  @override
  String get tasteChartUpdated => '味覚チャートを更新しました！\nお気に入りを増やすとさらに精度が上がります。';

  @override
  String get sakeDiagnosisFailed => 'お気に入りのお酒から診断できませんでした。別のお酒を登録してみてください。';

  @override
  String get savePreferenceAndClose => '好きな傾向に保存して閉じる';

  @override
  String get badges => 'バッジ';

  @override
  String get achievementWelcomeTitle => 'ウェルカム乾杯';

  @override
  String get achievementWelcomeDescription => 'たくさん利用してバッジを集めましょう';

  @override
  String get achievementBottleTitle => 'ボトルマスター';

  @override
  String get achievementBottleDescription => '酒瓶解析で日本酒の知識を深めよう';

  @override
  String get achievementEnvyTitle => 'うらやまコレクター';

  @override
  String get achievementEnvyDescription => 'うらやまを集めて注目の的になろう';

  @override
  String get badgeComplete => 'コンプリート！バッジを獲得しました';

  @override
  String badgeRemaining(int count) {
    return 'あと$count回で次のバッジ';
  }

  @override
  String get badgeStart => 'まずは最初の挑戦から始めてみましょう';

  @override
  String get goldBadge => 'ゴールドバッジ';

  @override
  String get silverBadge => 'シルバーバッジ';

  @override
  String get bronzeBadge => 'ブロンズバッジ';

  @override
  String get badgeNotEarned => '未獲得';

  @override
  String get totalEnvyPoints => '累計うらやまポイント';

  @override
  String get mapContributionPoints => 'マップ貢献ポイント';

  @override
  String mapContributionPointCount(int count) {
    return '$count pt';
  }

  @override
  String get mapContributionHint => '店舗と日本酒の登録で10pt。同じ店舗・同じお酒は初回のみ加算されます。';

  @override
  String get collectEnvy => 'うらやまを集めよう';

  @override
  String envyEarnedCount(int count) {
    return 'これまでに $count 件のうらやまを獲得しています';
  }

  @override
  String get envyShareHint => 'タイムラインで共有すると仲間からうらやまが届きます';

  @override
  String get everyonePraises => 'みんなが賞賛！';

  @override
  String get tryCollecting => '集めてみよう';

  @override
  String get timelineIntroTitle => 'タイムラインへようこそ';

  @override
  String get timelineIntroDescription =>
      'みんなが飲んだお酒がここにずらり。\n気になる一杯は保存して、あなただけのリストに加えましょう！';

  @override
  String get timelineIntroEnvyHint => 'うらやましい日本酒は気軽に👍ボタンしてあげよう。';

  @override
  String get timelinePublishingTitle => 'タイムラインへの掲載について';

  @override
  String get timelinePublishingDescription =>
      'タイムラインで表示されるのは日本酒情報と1枚目の写真だけです。あなたの感想やメモなどは表示されません。ぜひみんなが日本酒を知る機会にご協力ください。';

  @override
  String get continueAnalysis => 'このまま解析';

  @override
  String get removeCheck => 'チェックを外す';

  @override
  String get loginToToggleAutoPost => 'ログインすると自動投稿を切り替えられます。';

  @override
  String get autoPostUpdateFailed => '自動投稿の更新に失敗しました。時間をおいて再試行してください。';

  @override
  String autoPostUpdated(String status) {
    return 'Xへの自動投稿を$statusにしました。';
  }

  @override
  String get statusOn => 'オン';

  @override
  String get statusOff => 'オフ';

  @override
  String get autoPostDialogTitle => 'Xへの自動投稿について';

  @override
  String get autoPostDialogDescription =>
      '写真1枚と解析結果をSAKEPEDIAのXアカウントに投稿します。ご自身のXアカウントとの連携は不要です。';

  @override
  String get continuePosting => 'このまま投稿する';

  @override
  String get disableAutoPost => '自動投稿をオフにする';

  @override
  String get settings => '設定';

  @override
  String get language => '言語';

  @override
  String get languageSystem => '端末の設定に従う';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageEnglish => 'English';

  @override
  String get termsOfUse => '利用規約';

  @override
  String get licenseInformation => 'ライセンス情報';

  @override
  String get developer => '開発会社';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get saveAction => '保存する';

  @override
  String get apply => '適用する';

  @override
  String get clearFilters => '絞り込みを解除';

  @override
  String get search => '検索';

  @override
  String get close => '閉じる';

  @override
  String get unknown => '不明';

  @override
  String get unknownName => '名称不明';

  @override
  String get updateRequiredMessage =>
      'ご利用ありがとうございます。現在のバージョンではご利用いただけないため、ストアからアプリをアップデートしてください。';

  @override
  String get openAppStore => 'App Storeを開く';

  @override
  String get openPlayStore => 'Google Playを開く';

  @override
  String get welcomeTitle => 'SAKE MIKKEにようこそ！';

  @override
  String get welcomeDescription =>
      'メールアドレスでログインしておくと、保存酒やお気に入りを端末間で同期できます。ログイン後に届く確認メールから認証を完了してください。';

  @override
  String get welcomeFree => 'もちろん無料で利用可能';

  @override
  String get welcomeBackup => '保存酒やお気に入りを自動バックアップ';

  @override
  String get welcomeMoreStorage => '保存できるお酒が増える！';

  @override
  String get loginOrRegisterWithEmail => 'メールアドレスでログイン・登録';

  @override
  String get continueAsGuest => '今はログインせずに使う';

  @override
  String get loginLaterHint => 'あとからマイページでもログインできます。';

  @override
  String get loginBenefitsTitle => 'ログインでさらに便利に';

  @override
  String get loginBenefitsDescription =>
      '登録なしでも利用できますが、ログインすると保存数が増え、保存酒リストのバックアップや端末間同期が利用できます。';

  @override
  String get userFallbackName => 'ユーザー';

  @override
  String get signedIn => 'ログイン中';

  @override
  String helloUser(String name) {
    return 'こんにちは$nameさん！';
  }

  @override
  String get authPageTitle => 'メールアドレスでログイン・登録';

  @override
  String get signIn => 'ログイン';

  @override
  String get signUp => '新規登録';

  @override
  String get signInAction => 'ログインする';

  @override
  String get signUpAction => '登録する';

  @override
  String get signInDescription =>
      '登録済みのメールアドレスとパスワードでログインします。パスワードを忘れた場合は再設定メールを送信できます。';

  @override
  String get signUpDescription =>
      'メールアドレスとパスワードを設定してアカウントを作成できます。登録後は同じ情報でログインできます。';

  @override
  String get emailAddress => 'メールアドレス';

  @override
  String get password => 'パスワード';

  @override
  String get confirmPassword => 'パスワード（確認用）';

  @override
  String get forgotPassword => 'パスワードをお忘れの方はこちら';

  @override
  String get guestUseAvailable => '登録しなくてもアプリをご利用いただけます。';

  @override
  String get passwordMismatch => '確認用パスワードが一致しません。';

  @override
  String get passwordResetSent => 'パスワード再設定メールを送信しました。迷惑メールフォルダもご確認ください。';

  @override
  String get verificationEmailSent =>
      '確認メールを送信しました。迷惑メールもご確認ください。メール内のリンクから認証を完了し、再度ログインしてください。';

  @override
  String get passwordResetEmailSent => 'パスワード再設定用のメールを送信しました。';

  @override
  String get loginCompleted => 'ログインしました。';

  @override
  String get logoutCompleted => 'ログアウトしました。';

  @override
  String get accountDeleted => 'アカウントを削除しました。';

  @override
  String get nicknameUpdated => 'ニックネームを更新しました。';

  @override
  String get accountSettings => 'アカウント設定';

  @override
  String get notSet => '未設定';

  @override
  String get nickname => 'ニックネーム';

  @override
  String get nicknameHint => '例）日本酒好き太郎';

  @override
  String get saveNickname => 'ニックネームを保存';

  @override
  String get errorEnterNickname => 'ニックネームを入力してください。';

  @override
  String get errorNicknameLength => 'ニックネームは10文字以内で入力してください。';

  @override
  String get errorNicknameUpdate => 'ニックネームの更新に失敗しました。時間をおいて再度お試しください。';

  @override
  String get updating => '更新中...';

  @override
  String get changeIcon => 'アイコンを変更';

  @override
  String get iconUpdated => 'アイコンを更新しました。';

  @override
  String get errorIconUpdate => 'アイコンの更新に失敗しました。時間をおいて再度お試しください。';

  @override
  String get selectFromPhotoLibrary => 'フォトライブラリから選択';

  @override
  String get emailChangeUnavailable => '※ 現在アプリ内でメールアドレスの変更はできません。';

  @override
  String get signingOut => 'ログアウト中...';

  @override
  String get signOut => 'ログアウト';

  @override
  String get accountDeletion => 'アカウント削除';

  @override
  String get accountDeletionConfirmation => 'アカウント削除の確認';

  @override
  String get accountDeletionWarning =>
      'アカウントを削除すると、保存酒・お気に入り・嗜好設定などのデータはすべて削除されます。削除後は元に戻せません。';

  @override
  String get accountDeletionWarningShort =>
      'アカウントを削除すると、保存酒・お気に入り・嗜好設定などのデータはすべて削除されます。';

  @override
  String get enterPasswordToConfirm => '確認のため、パスワードを入力してください。';

  @override
  String get deleteAction => '削除する';

  @override
  String get deleteAccountAction => 'アカウントを削除する';

  @override
  String get nameSearch => '名前で検索';

  @override
  String get bottleSearch => '酒瓶検索';

  @override
  String get sakeName => '日本酒名';

  @override
  String get enterSakeName => '日本酒名を入力';

  @override
  String get sakeType => '種類';

  @override
  String get enterOptionalSakeType => '種類を入力（任意）';

  @override
  String get selectBottleImage => '日本酒のラベルや瓶の画像を選択してください';

  @override
  String get tapToSelectImage => 'タップして画像を選択';

  @override
  String get takePhoto => 'カメラで撮影';

  @override
  String get shareToTimeline => 'タイムラインにも表示する';

  @override
  String get onlyFirstImageShared => '画像は1枚目だけ共有されます。';

  @override
  String get autoPostToX => 'Xに自動投稿';

  @override
  String get scanPostToX => 'Xにも投稿する';

  @override
  String get scanPostToXDescription =>
      '「詳細を見る」で写真1枚と解析結果をSAKEPEDIAのXに投稿します。このチェックでON／OFFできます。';

  @override
  String get autoPostToXDescription =>
      '写真と解析結果をSAKEPEDIAのXに投稿します。このチェックでON／OFFできます。';

  @override
  String get loginToChangeSetting => 'ログインすると設定を変更できます。';

  @override
  String get loadingAutoPostSetting => '自動投稿の設定を取得中です...';

  @override
  String get updatingSetting => '設定を更新中...';

  @override
  String get analyzeAndSave => '解析して保存';

  @override
  String get analyzeOnly => '解析だけ';

  @override
  String get analyzingWithAd => '解析中...広告の表示にご協力ください...';

  @override
  String get loadingSakeInfo => '日本酒情報を取得しています...';

  @override
  String get aiAnalysisResult => 'AIの解析結果';

  @override
  String get tryBackLabelHint => '裏のラベルなら解析できるかもしれません。';

  @override
  String get saveSake => '保存';

  @override
  String get removeSavedSake => '保存を解除';

  @override
  String get savedToMyPage => 'マイページに保存しました！';

  @override
  String get favorite => 'お気に入り';

  @override
  String get removeFavorite => 'お気に入り解除';

  @override
  String get unknownType => '種類不明';

  @override
  String get loadingDetails => '詳細情報を取得中...';

  @override
  String get detailsUnavailable => '詳細情報を取得できませんでした';

  @override
  String get expand => '展開';

  @override
  String get highlyRecommended => '超おすすめ！';

  @override
  String get recommended => 'おすすめ！';

  @override
  String get goodSake => '良い日本酒';

  @override
  String get characteristics => '特徴';

  @override
  String get brewery => '蔵元';

  @override
  String get sakeMeterValue => '日本酒度';

  @override
  String get searchByType => 'タイプ別検索';

  @override
  String get sweet => '甘口';

  @override
  String get dry => '辛口';

  @override
  String get savedSake => '保存酒';

  @override
  String get savedSakeEmpty => '保存した日本酒はまだありません。';

  @override
  String get savedSakeEmptyHint => 'まだ保存したお酒はありません。\nメニュー検索からブックマークしてみましょう！';

  @override
  String get sort => '並び替え';

  @override
  String get gridView => 'グリッド表示';

  @override
  String get listView => 'リスト表示';

  @override
  String get filterByTag => 'タグで絞り込む';

  @override
  String get noAvailableTags => '利用可能なタグがまだありません。';

  @override
  String savedSakeLimit(int count) {
    return '保存酒は$count件まで保存できます。不要な保存酒を削除してください。';
  }

  @override
  String removedFromSaved(String name) {
    return '$name を保存リストから削除しました';
  }

  @override
  String get sakeDetails => '日本酒詳細';

  @override
  String get price => '価格';

  @override
  String get recommendationScore => 'おすすめ度';

  @override
  String get tasteAndFeatures => 'テイスト・特徴';

  @override
  String get description => '説明';

  @override
  String get basicInformation => '基本情報';

  @override
  String get noDetailedInformation => '詳細情報が登録されていません。';

  @override
  String get processing => '処理中…';

  @override
  String savedDate(String date) {
    return '保存日 $date';
  }

  @override
  String get syncedToServer => 'サーバーに保存済み';

  @override
  String get localOnly => '未同期（この端末にのみ保存されています）';

  @override
  String get notSynced => '未同期';

  @override
  String consumedAt(String place) {
    return '飲んだ場所・買った場所: $place';
  }

  @override
  String get noMatchingTags => '選択中のタグに該当するお酒がありません。';

  @override
  String get syncToServer => 'サーバーへ同期';

  @override
  String get manualNameSearchHint => '名前を手動で検索可能です';

  @override
  String get reanalyze => '再解析';

  @override
  String get change => '変更';

  @override
  String get loginToReanalyze => 'ログインすると再解析できます';

  @override
  String get loginToReanalyzeAfterRename => 'ログインすると名前変更後に再解析できます';

  @override
  String get memo => 'メモ';

  @override
  String get memoFilterHint => '設定しておくと一覧でフィルタリングできます。';

  @override
  String get impressionLabel => '感想（200文字まで）';

  @override
  String get impressionHint => '味わいや香りの印象を記録しましょう';

  @override
  String get placeConsumed => '飲んだ場所・買った場所';

  @override
  String registeredShop(String shop) {
    return '登録店舗：$shop';
  }

  @override
  String get placeConsumedHint => 'タップで店舗の候補から登録！';

  @override
  String get addConsumedPlace => '店舗を登録';

  @override
  String get changeConsumedPlace => '登録店舗を変更';

  @override
  String get shopContributionNotice =>
      '店舗を選ぶと、この店舗と日本酒、撮影した写真が匿名でマップに登録されます。初回登録で10ptを獲得します。';

  @override
  String get findPlaceNearby => '近くで探す';

  @override
  String get findPlaceByName => '名前で探す';

  @override
  String get placeNameSearchHint => '店名・施設名を入力';

  @override
  String get searchingNearbyPlaces => '現在地付近を検索しています…';

  @override
  String get searchingPlaces => '場所を検索しています…';

  @override
  String get noNearbyPlaces => '近くに候補が見つかりませんでした';

  @override
  String get noPlaceResults => '一致する場所が見つかりませんでした';

  @override
  String useEnteredPlace(String place) {
    return '「$place」を入力する';
  }

  @override
  String get placeSearchFailed => '店舗を検索できませんでした。時間をおいて再度お試しください。';

  @override
  String get locationServicesDisabled => '端末の位置情報をオンにしてください';

  @override
  String get locationPermissionDenied => '近くのお店を探すには位置情報の許可が必要です';

  @override
  String get locationPermissionPermanentlyDenied => '設定画面から位置情報を許可してください';

  @override
  String get openSettings => '設定を開く';

  @override
  String get poweredByGoogle => 'Powered by Google';

  @override
  String get saveMemories => '思い出も残そう';

  @override
  String get recordPrompt => 'このお酒の記録を残しませんか？';

  @override
  String get add => '追加';

  @override
  String get maxThreeImages => '画像は最大3枚までです';

  @override
  String get syncToAddImages => 'サーバー同期をすると画像を追加できます';

  @override
  String get memoSaved => 'メモを保存しました';

  @override
  String get savingToServer => 'サーバーに保存中…';

  @override
  String get savedToServer => 'サーバーに保存しました';

  @override
  String get errorSaveToServer => 'サーバーへの保存に失敗しました。通信環境をご確認ください。';

  @override
  String get errorEnterSakeNameDetail => '日本酒の名前を入力してください';

  @override
  String get noChanges => '変更された内容がありません';

  @override
  String get nameSaved => '名前を保存しました';

  @override
  String get reanalyzing => '再解析中…';

  @override
  String get reanalyzeCompleted => '再解析が完了しました';

  @override
  String get errorReanalyze => '再解析に失敗しました。通信環境をご確認のうえ再度お試しください。';

  @override
  String get syncingWithServer => 'サーバーと同期中…';

  @override
  String get syncedWithServer => 'サーバーと同期しました！';

  @override
  String get errorSync => '同期に失敗しました。通信環境をご確認のうえ再度お試しください。';

  @override
  String get imageAdded => '画像を追加しました';

  @override
  String get deleteImageConfirmation => '画像を削除しますか？';

  @override
  String get deleteImageDescription => 'この画像をリストから削除します。';

  @override
  String get deleteImage => '画像を削除';

  @override
  String get imageDeleted => '画像を削除しました';

  @override
  String get errorImageAdd => '画像の追加に失敗しました';

  @override
  String get errorImageDelete => '画像の削除に失敗しました';

  @override
  String get addedToFavorites => 'お気に入りに追加しました';

  @override
  String get removedFromFavoritesToast => 'お気に入りから削除しました';

  @override
  String get missingSavedIdReanalyze => '保存IDが未設定のため再解析は利用できません';

  @override
  String get errorVisibilityUpdate => '公開設定の更新に失敗しました。通信環境をご確認ください。';

  @override
  String get missingSavedIdServerSave => '保存IDが未設定のためサーバー保存はできません';

  @override
  String get loginForServerReanalyze => 'ログインするとサーバー再解析を利用できます';

  @override
  String get savedIdNotFound => '保存IDが見つかりませんでした';

  @override
  String get syncableSavedIdNotFound => '同期できる保存IDが見つかりませんでした。';

  @override
  String get savedInformationNotFound => '保存情報が見つかりません';

  @override
  String get favoriteSake => 'お気に入りのお酒';

  @override
  String get favoriteEmpty => 'まだお気に入りはありません。\n日本酒を検索して♡マークを押してみましょう！';

  @override
  String removedFromFavorites(String name) {
    return '$name をお気に入りから削除しました';
  }

  @override
  String get favoriteDiagnosis => 'お気に入りからお酒診断';

  @override
  String get diagnosisDailyLimit => '診断は1日に3回までです。時間をおいてお試しください。';

  @override
  String get needMoreFavorites => 'もう少しお気に入りのお酒を登録してください。';

  @override
  String get tastePreferences => '好きなお酒の傾向';

  @override
  String get tastePreferencesDescription =>
      '好みのお酒の特徴を入力すると、おすすめの日本酒を探しやすくなります。';

  @override
  String get tastePreferencesHint => '例: 甘口でフルーティな香りが好きです。辛すぎるのは苦手です。';

  @override
  String get preferencesSaved => '好みを保存しました';

  @override
  String get menuPhotoDescription => 'メニューの写真をアップロードして日本酒を検索';

  @override
  String get searchSakeFromMenu => '日本酒を検索';

  @override
  String get detectedSake => '検出された日本酒';

  @override
  String get menuHistory => '解析履歴';

  @override
  String get noMenuHistory => '解析履歴はありません';

  @override
  String get pastMenuAnalysis => '過去のメニュー解析';

  @override
  String get deleteConfirmation => '削除の確認';

  @override
  String get deleteMenuHistoryConfirmation => 'この解析履歴を削除してもよろしいですか？';

  @override
  String get delete => '削除';

  @override
  String menuPrintedName(String name) {
    return 'メニュー表記：$name';
  }

  @override
  String analyzeNextMenuBatch(int count) {
    return '次の$count件を解析';
  }

  @override
  String sakeCount(int count) {
    return '$count件の日本酒';
  }

  @override
  String get enterStoreName => '店舗名を入力';

  @override
  String get enterStoreNameHint => '店舗名を入力してください';

  @override
  String get preferenceSearchDescription => '産地や味わいから好きな日本酒を見つけよう！';

  @override
  String get searchByRegion => '産地で検索';

  @override
  String get continueInquiry => '続けて問い合わせる';

  @override
  String get flavorGroupOne => '味わい 1';

  @override
  String get flavorGroupTwo => '味わい 2';

  @override
  String get specificDesignation => '特定名称ほか';

  @override
  String get selectRegion => '産地を選択';

  @override
  String get region => '産地';

  @override
  String get flavor => '香り・印象';

  @override
  String get taste => '味わい';

  @override
  String get type => '種類';

  @override
  String get askAi => 'AIに質問';

  @override
  String get savedLimitTitle => '保存枠が上限に達しました';

  @override
  String savedLimitMessage(int count) {
    return '無料会員登録で保存枠が増えます。\n現在の保存上限は$count件です。\n解析前に会員登録すると無料で保存がもっとできます！';
  }

  @override
  String get favoriteLimitTitle => 'お気に入り枠が上限に達しました';

  @override
  String favoriteLimitMessage(int count) {
    return '無料会員登録でお気に入り枠が増えます。\n現在の上限は$count件です。\n会員登録するとお気に入りを無制限に登録できます！';
  }

  @override
  String get goToLoginOrRegister => 'ログイン・登録へ';

  @override
  String get adConfirmation => '広告視聴の確認';

  @override
  String get adFeatureDescription => '広告を視聴すると、特別な機能が利用できます。';

  @override
  String get searchAdDescription => '広告を視聴すると、日本酒情報を検索できます。広告の視聴にご協力ください。';

  @override
  String get bottleAdDescription => '広告を視聴すると、酒瓶を解析できます。続行しますか？';

  @override
  String get menuAdDescription => 'メニューから日本酒情報を解析するには広告の視聴が必要です。';

  @override
  String get searchCancelled => '検索をキャンセルしました。次回は広告視聴へのご協力をお願いします。';

  @override
  String get analysisCancelled => '解析をキャンセルしました。次回は広告視聴へのご協力をお願いします。';

  @override
  String get imageSaveFailed => '画像の保存に失敗しました';

  @override
  String get agree => '同意する';

  @override
  String get errorEnterEmail => 'メールアドレスを入力してください。';

  @override
  String get errorEnterPassword => 'パスワードを入力してください。';

  @override
  String get errorPasswordLength => 'パスワードは6文字以上で入力してください。';

  @override
  String get errorInvalidEmail => 'メールアドレスの形式が正しくありません。';

  @override
  String get errorInvalidCredential => 'メールアドレスまたはパスワードが正しくありません。';

  @override
  String get errorUserNotFound => '該当するユーザーが見つかりません。登録済みかご確認ください。';

  @override
  String get errorEmailInUse => 'このメールアドレスは既に使用されています。';

  @override
  String get errorWeakPassword => 'より複雑なパスワードを設定してください。';

  @override
  String get errorTooManyRequests => 'リクエストが集中しています。少し時間をおいてから再度お試しください。';

  @override
  String get errorSignInFailed => 'ログインに失敗しました。通信環境をご確認のうえ再度お試しください。';

  @override
  String get errorSignUpFailed => '登録に失敗しました。時間をおいて再度お試しください。';

  @override
  String get errorVerificationEmailFailed => '確認メールの送信に失敗しました。時間をおいて再度お試しください。';

  @override
  String get errorEmailSendFailed => 'メールの送信に失敗しました。通信環境をご確認のうえ再度お試しください。';

  @override
  String get errorSignOutFailed => 'ログアウトに失敗しました。時間をおいて再度お試しください。';

  @override
  String get errorUserDisabled => 'このメールアドレスは利用できません。別のメールアドレスでお試しください。';

  @override
  String get errorRecentLoginRequired =>
      '安全のため再ログインが必要です。ログアウト後に再度ログインしてお試しください。';

  @override
  String get errorLoginStateUnavailable => 'ログイン状態を確認できませんでした。再度ログインしてお試しください。';

  @override
  String get errorAuthenticationFailed => '認証に失敗しました。通信環境をご確認のうえ再度お試しください。';

  @override
  String get errorAccountDeletion => 'アカウント削除に失敗しました。時間をおいて再度お試しください。';

  @override
  String get errorGeneric => 'エラーが発生しました。お手数ですが再度お試しください。';

  @override
  String get errorEnterSakeName => '日本酒名を入力してください';

  @override
  String get manualSakeSearchTitle => '酒名を十分に特定できませんでした';

  @override
  String manualSakeSearchDescription(String query) {
    return '「$query」で検索し、候補から選んでください。';
  }

  @override
  String manualSakeSearchAction(String query) {
    return '「$query」で検索する';
  }

  @override
  String get errorSakeNotFound => '日本酒情報が見つかりませんでした';

  @override
  String get errorSakeFetch => '日本酒情報の取得に失敗しました';

  @override
  String get errorImageNotFound => '解析に使用する画像が見つかりませんでした';

  @override
  String get errorMenuExtraction => '日本酒情報の抽出に失敗しました';

  @override
  String get errorNoSakeExtracted => '日本酒情報を抽出できませんでした';

  @override
  String get errorSakeDetailFetch => '日本酒の詳細情報の取得に失敗しました';

  @override
  String get noPreferenceConfigured => '好みの設定が完了していません。好みを登録してからお試しください。';

  @override
  String get fastLabelScan => 'ラベルを撮る';

  @override
  String get frontLabelScanTitle => '正面ラベルを撮影';

  @override
  String get frontLabelScanDescription => '瓶を枠に合わせ、ラベルが大きく写る距離で撮影してください。';

  @override
  String get backLabelScanTitle => '裏ラベルを撮影';

  @override
  String get backLabelScanDescription => '商品名・製造者・容量などが読めるように裏ラベルを撮影してください。';

  @override
  String get scanBackPromptTitle => '裏ラベルを撮影しましょう';

  @override
  String get scanBackPromptOcrUnreadable =>
      '正面ラベルの文字を認識できませんでした。商品名や製造者が読めるように、裏ラベルを撮影してください。';

  @override
  String get scanBackPromptNoCatalogMatch =>
      '正面ラベルだけでは商品を特定できませんでした。商品名や製造者が書かれた裏ラベルを撮影してください。';

  @override
  String get scanBackPromptLowConfidence =>
      '正面ラベルの情報だけでは候補を絞り切れませんでした。確認のため裏ラベルを撮影してください。';

  @override
  String get scanBackPromptAction => '裏ラベルを撮影する';

  @override
  String get scanRetakeFrontAction => '表ラベルをもう一度撮影する';

  @override
  String get captureLabel => 'ラベルを撮影';

  @override
  String get closeUpMode => '近接';

  @override
  String get selectFromGallery => 'ギャラリーから選ぶ';

  @override
  String get searchingLabel => '日本酒を照合しています…';

  @override
  String get isThisSake => 'この日本酒ですか？';

  @override
  String get whichSakeCandidate => 'この中のどれかですか？';

  @override
  String get officiallyVerified => '公式確認済み';

  @override
  String get yesThisSake => 'はい、この日本酒です';

  @override
  String get showOtherCandidate => 'ほかの候補';

  @override
  String get wrongTakeBackLabel => '違います・裏ラベルを撮る';

  @override
  String get wrongRetakeBackLabel => '違います・もう一度撮る';

  @override
  String get searchCandidatesWithAi => 'AIに候補を探してもらう';

  @override
  String get searchCandidatesWithAiDescription => '撮影した表・裏ラベルをもとに追加で解析します';

  @override
  String get loadingSakeOverview => '日本酒の情報を読み込んでいます…';

  @override
  String get scanCompleted => '日本酒を特定しました';

  @override
  String get finishScan => '詳しく見る';

  @override
  String get scanNextBottle => '次の一本';

  @override
  String get scanCameraPermissionDenied =>
      'カメラの使用が許可されていません。端末の設定でカメラを許可するか、ギャラリーから画像を選択してください。';

  @override
  String get scanCameraUnavailable => 'カメラを利用できません。ギャラリーから画像を選択してください。';

  @override
  String get retryScan => '最初からやり直す';

  @override
  String get scanErrorCompression => '画像を準備できませんでした。別の画像でもう一度お試しください。';

  @override
  String get scanErrorTimeout => '通信がタイムアウトしました。通信環境を確認してください。';

  @override
  String get scanErrorNoCandidates => '候補の日本酒が見つかりませんでした。';

  @override
  String get scanErrorSessionExpired => 'スキャンの有効期限が切れました。最初からお試しください。';

  @override
  String get scanErrorRateLimited => 'リクエストが集中しています。少し待ってからお試しください。';

  @override
  String get scanErrorServer => 'サーバーで問題が発生しました。時間をおいてお試しください。';

  @override
  String get scanErrorAi => 'AI解析に失敗しました。時間をおいてお試しください。';

  @override
  String get scanErrorGeneric => 'ラベルのスキャンに失敗しました。もう一度お試しください。';

  @override
  String get shareScannedSakeToTimeline => '保存後にタイムラインへ公開する';

  @override
  String get communityImpressions => 'この日本酒を飲んだ人の感想';

  @override
  String communityImpressionCount(int count) {
    return '感想 $count件';
  }

  @override
  String get recentPublicPosts => '最近の公開投稿';

  @override
  String get sameBrandSakes => '同じ銘柄の日本酒';

  @override
  String get menuHistorySaveFailed => '解析結果を履歴へ保存できませんでした。結果を残したまま再試行できます。';

  @override
  String get menuRemovePlace => '飲んだ場所を解除';

  @override
  String get retryLoad => '再読み込み';

  @override
  String get menuHistoryLoadFailed => '解析履歴を読み込めませんでした。';

  @override
  String get retryHistorySave => '履歴保存を再試行';

  @override
  String get menuHistoryPartial => '一部未解決';

  @override
  String get menuHistoryPending => '詳細未取得';

  @override
  String get scanMethodProgressiveLens => '段階Google Lens';

  @override
  String get scanLensPreviewNotice => '検索で見つかった情報・照合中';

  @override
  String get hideCaptureGuide => '補助枠を消す';

  @override
  String get showCaptureGuide => '補助枠を表示';

  @override
  String get labelSearchMode => 'ラベル検索';

  @override
  String get menuCaptureTitle => 'メニューを撮影';

  @override
  String get menuCaptureDescription => '日本酒の名前が読めるように、メニュー全体を撮影してください。';

  @override
  String get menuCaptureTagline => 'メニューから、\n好みのお酒が見つかる';

  @override
  String get menuPhotoCaptureFailed => '撮影できませんでした。もう一度撮影してください。';

  @override
  String get menuCameraFlash => 'ライトの切り替え';

  @override
  String get menuCapturePhoto => 'メニューを撮影';

  @override
  String get menuChoosePhoto => '写真から選ぶ';

  @override
  String get menuResumePhoto => '選択した写真を確認';

  @override
  String get menuRecentAnalyses => '過去の解析';

  @override
  String get menuViewMore => 'もっと見る';

  @override
  String menuDatedHistory(String date) {
    return '$dateのメニュー';
  }

  @override
  String get menuConfirmPhoto => '写真を確認';

  @override
  String get menuZoomPhoto => 'タップで拡大';

  @override
  String get menuRetakePhoto => '撮り直す';

  @override
  String get menuCropPhoto => '切り抜き';

  @override
  String get menuAnalyzePhoto => 'この写真で解析する';

  @override
  String get menuPhotoCropped => '切り抜き済み';

  @override
  String get menuRestorePhoto => '元に戻す';

  @override
  String get menuCropHeading => '読み取りたい範囲に合わせる';

  @override
  String get menuCropHint => '角や辺をドラッグして調整・枠の内側で移動';

  @override
  String get menuConfirmCrop => 'この範囲で決定';

  @override
  String get menuOriginalPreserved => '元の写真は残ります';

  @override
  String get menuAnalyzingTitle => '解析中';

  @override
  String get menuAnalyzingHeading => 'メニューを読み取っています';

  @override
  String get menuAnalyzingDescription => '見つかったお酒の情報を確認しています';

  @override
  String get menuStopAnalysis => '解析を中止';

  @override
  String get menuPhotoPreserved => '写真は消えません';

  @override
  String get menuCropFailed => '切り抜きできませんでした。写真を残したまま、もう一度お試しください。';

  @override
  String get menuPhotoLoadFailed => '写真を読み込めませんでした。写真を選び直してください。';

  @override
  String get sakeDetailAnalysisComplete => '解析完了';

  @override
  String get sakeDetailRetry => '再試行';

  @override
  String get sakeDetailCouldNotLoadDetailsForTheSuggested =>
      'AI候補の詳細情報を取得できませんでした';

  @override
  String get sakeDetailASakeIDIsRequiredToLoad => '詳細取得に必要な日本酒IDがありません';

  @override
  String get sakeDetailSakeActions => 'この日本酒の操作';

  @override
  String get sakeDetailSearchForThisNameInYourBrowser => 'この名前でブラウザで検索';

  @override
  String get sakeDetailEditTimelinePost => 'タイムライン投稿を編集';

  @override
  String get sakeDetailShareToTimeline => 'タイムラインで共有';

  @override
  String get sakeDetailChooseAnotherProductFromThisBrand => '同じ銘柄から選び直す';

  @override
  String get sakeDetailChangeTheProductLinkedToYourSaved => '自分の保存記録の商品を選び直します';

  @override
  String get sakeDetailWrongSakeAnalyzeAgain => '全く違うので再解析';

  @override
  String get sakeDetailAnalyzeTheSavedLabelImageAgain => '登録済みのラベル画像でもう一度解析します';

  @override
  String get sakeDetailCouldNotOpenTheBrowser => 'ブラウザを開けませんでした';

  @override
  String get sakeDetailCouldNotLoadProductsFromThisBrand =>
      '同じ銘柄の商品を取得できませんでした。もう一度お試しください。';

  @override
  String get sakeDetailThereAreNoOtherRegisteredProductsFrom =>
      '同じ銘柄に選び直せる登録商品がありません。';

  @override
  String get sakeDetailChooseAProductFromTheSameBrand => '同じ銘柄の商品から再選択';

  @override
  String get sakeDetailYourPhotosPlacesRatingAndNotesWill =>
      '選択後、写真・場所・評価・メモはその商品へ移管されます。';

  @override
  String get sakeDetailCouldNotLoadMoreProductsFromThis =>
      '同じ銘柄の商品の続きが取得できませんでした';

  @override
  String get sakeDetailCouldNotMoveYourRecordToThe => '保存記録を選択した商品へ移管できませんでした。';

  @override
  String get sakeDetailYourPhotosPlacesRatingAndNotesWere =>
      '写真・場所・評価・メモを選択した商品へ移管しました。';

  @override
  String get sakeDetailCouldNotChangeTheSelectedProduct => '商品の再選択を完了できませんでした。';

  @override
  String get sakeDetailThereIsNoSavedImageToAnalyze => '再解析に使える登録画像がありません。';

  @override
  String get sakeDetailYourPhotosPlacesRatingAndNotesWere2 =>
      '再解析結果へ写真・場所・評価・メモを移管しました。';

  @override
  String get sakeDetailCouldNotStartAnalysisWithTheSaved =>
      '登録画像を使った再解析を開始できませんでした。';

  @override
  String get sakeDetailSavedImageNotFound => '登録画像が見つかりません';

  @override
  String get sakeDetailCouldNotLoadTheImage => '画像の取得に失敗しました';

  @override
  String get sakeDetailCouldNotLoadProductDetails => '詳細情報を取得できませんでした。';

  @override
  String get sakeDetailSignInToReport => '報告にはログインが必要です';

  @override
  String get sakeDetailPleaseSignInToPreventDuplicateReports =>
      '同じ画像への重複報告を防ぐため、ログインしてください。';

  @override
  String get sakeDetailDeleteThisImage => 'この画像を削除';

  @override
  String get sakeDetailReportThisImage => 'この画像を報告';

  @override
  String get sakeDetailReportThisImage2 => '画像を報告しますか？';

  @override
  String get sakeDetailItWillBeRemovedFromProductDetails =>
      '詳細画面とラベル照合用の参照画像から削除されます。';

  @override
  String get sakeDetailThisImageWillBeReportedToThe => '不適切な画像として運営に報告します。';

  @override
  String get sakeDetailReport => '報告';

  @override
  String get sakeDetailImageDeleted => '画像を削除しました。';

  @override
  String get sakeDetailImageReported => '画像を報告しました。';

  @override
  String get sakeDetailCouldNotCompleteThisAction => '操作を完了できませんでした。';

  @override
  String get sakeDetailSignInToRate => '評価にはログインが必要です';

  @override
  String get sakeDetailYourReviewWillBePublicWithYour =>
      '表示名とアイコン付きで、みんなの評価に投稿されます。';

  @override
  String get sakeDetailPublicReviewDeleted => '公開評価を削除しました。';

  @override
  String get sakeDetailYourReviewHasBeenPublished => 'みんなの評価に投稿しました。';

  @override
  String get sakeDetailCouldNotSaveYourReview => '評価を保存できませんでした。';

  @override
  String get sakeDetailPleaseSignInToPreventDuplicateReports2 =>
      '同じ評価への重複報告を防ぐため、ログインしてください。';

  @override
  String get sakeDetailReportThisReview => 'この評価を報告しますか？';

  @override
  String get sakeDetailThisPostWillBeReportedToThe => '不適切な投稿として運営に報告します。';

  @override
  String get sakeDetailReviewReported => '評価を報告しました。';

  @override
  String get sakeDetailCouldNotReportTheReview => '評価を報告できませんでした。';

  @override
  String get sakeDetailSaveThisSakeToRecordWhereYou =>
      'このお酒を保存すると、飲んだ場所・買った場所を登録できます。';

  @override
  String get sakeDetailCouldNotAddThePlaceToThe => '場所を地図へ登録できませんでした。';

  @override
  String get sakeDetailPlaceAddedToTheMap => '場所を地図へ登録しました。';

  @override
  String get sakeDetailSignInToShare => '共有にはログインが必要です';

  @override
  String get sakeDetailSignInToPreviewYourPublicPost =>
      'ログインすると、公開内容を確認してタイムラインへ投稿できます。';

  @override
  String get sakeDetailCouldNotSyncTheSavedRecordNeeded =>
      '共有に必要な保存データを同期できませんでした。';

  @override
  String get sakeDetailCouldNotUpdateTheTimelineVisibility =>
      'タイムラインの公開設定を更新できませんでした。';

  @override
  String get sakeDetailYourTimelinePostIsNoLongerPublic => 'タイムラインでの公開を停止しました。';

  @override
  String get sakeDetailTimelinePostUpdated => 'タイムライン投稿を更新しました。';

  @override
  String get sakeDetailPostedToTheTimeline => 'タイムラインへ投稿しました。';

  @override
  String get sakeDetailChooseWhereYouDrankOrBoughtIt => '飲んだ場所・買った場所を選ぶ';

  @override
  String get sakeDetailReviewAnswersAndSave => '回答を確認して記録する';

  @override
  String get sakeDetailLater => 'あとで';

  @override
  String get sakeDetailChooseAnotherCandidate => '候補を選び直す';

  @override
  String get sakeDetailRateThisSake => 'このお酒を評価しよう！';

  @override
  String get sakeDetailReportImage => '画像を報告';

  @override
  String get sakeDetailLoadingProductDetails => '詳細情報を取得中';

  @override
  String get sakeDetailAnalyzingTheTasteProfile => '味わいプロフィールを解析中';

  @override
  String get sakeDetailRiceVariety => '原料米';

  @override
  String get sakeDetailRicePolishingRatio => '精米歩合';

  @override
  String get sakeDetailAlcoholContent => 'アルコール度数';

  @override
  String get sakeDetailAcidity => '酸度';

  @override
  String get sakeDetailAminoAcidLevel => 'アミノ酸度';

  @override
  String get sakeDetailPasteurization => '火入れ';

  @override
  String get sakeDetailAvailability => '流通区分';

  @override
  String get sakeDetailReleaseSeason => '販売時期';

  @override
  String get sakeDetailSweetness => '甘み';

  @override
  String get sakeDetailBody => 'コク';

  @override
  String get sakeDetailCorrectSakeInformation => 'お酒の情報を修正';

  @override
  String get sakeDetailYourTasteMatch => 'あなたの好みマッチ度';

  @override
  String get sakeDetailTasteProfile => '味わいプロフィール';

  @override
  String get sakeDetailAIEstimate => 'AI推定';

  @override
  String get sakeDetailOfficialInformation => '公式情報';

  @override
  String get sakeDetailReferenceInformation => '参考情報';

  @override
  String get sakeDetailAboutThisSake => 'このお酒について';

  @override
  String get sakeDetailCommunityReviews => 'みんなの評価';

  @override
  String get sakeDetailTryTheseFoodPairings => 'この食事に合うかも！';

  @override
  String get sakeDetailAFewDishesSelectedForThisTaste =>
      '味わいプロフィールから選んだ、今日のひと皿です。';

  @override
  String get sakeDetailSpecifications => '基本スペック';

  @override
  String get sakeDetailRecommendedServingTemperature => 'おすすめの温度';

  @override
  String get sakeDetailBottleSizesAndReferencePrices => '容量と参考価格';

  @override
  String get sakeDetailBottleSizeUnavailable => '容量未登録';

  @override
  String get sakeDetailPricesAreForReferenceAndReflectThe => '価格は登録時点の参考情報です。';

  @override
  String get sakeDetailBrandAndBrewery => '銘柄・蔵元';

  @override
  String get sakeDetailOfficialBreweryWebsite => '蔵元の公式サイト';

  @override
  String get sakeDetailViewTheSourceOfThisProductInformation => '商品情報の出典を見る';

  @override
  String get sakeDetailViewThisProductOnYahooShopping =>
      '画像の商品をYahoo!ショッピングで見る';

  @override
  String get sakeDetailWebServicesByYahooJAPAN => 'Webサービス by Yahoo! JAPAN';

  @override
  String get sakeDetailAsAnAmazonAssociateSAKEPEDIAEarnsFrom =>
      'Amazonのアソシエイトとして、SAKEPEDIAは適格販売により収入を得ています。';

  @override
  String get sakeDetailFindNearbyPlacesServingThisSake => '近くで飲める場所を探す';

  @override
  String get sakeDetailCouldNotUpdateYourSavedStatusPlease =>
      '保存状態を変更できませんでした。もう一度お試しください。';

  @override
  String get sakeDetailPreviewYourPublicPost => '公開内容を確認';

  @override
  String get sakeDetailNameNotSet => '名前未設定';

  @override
  String get sakeDetailYourFrontLabelImageWillBePublic => '正面画像を公開します';

  @override
  String get sakeDetailPublicCommentOptional => '公開コメント（任意）';

  @override
  String get sakeDetailWhatWouldYouLikeToShare => 'みんなに伝えたいことを書く';

  @override
  String get sakeDetailYourTastingNotesPersonalTagsDrinkingOr =>
      '感想メモ、個人タグ、飲んだ／買った場所、裏ラベル画像は公開されません。\\n「このお酒を評価」は別の公開機能です。';

  @override
  String get sakeDetailUpdatePost => '投稿を更新';

  @override
  String get sakeDetailPostToTimeline => 'タイムラインへ投稿';

  @override
  String get sakeDetailMakePrivate => '公開を停止';

  @override
  String get sakeDetailSaveThisSake => 'このお酒を保存する';

  @override
  String get sakeDetailYourRecord => 'あなたの記録';

  @override
  String get sakeDetailEdit => '編集';

  @override
  String get sakeDetailNoDrinkingOrPurchasePlaceRecorded => '飲んだ場所・買った場所は未記録';

  @override
  String get sakeDetailEditYourRecord => 'あなたの記録を編集';

  @override
  String get sakeDetailRecordSaved => '記録を保存しました。';

  @override
  String get sakeDetailSignInToSeeHowWellThis => 'ログインすると、あなたにおすすめかどうかが分かります！';

  @override
  String get sakeDetailCompareYourPreferencesWithThisSakeTo =>
      '好みの傾向とこのお酒を比べて、ぴったり度を表示します。';

  @override
  String get sakeDetailRecordNotFound => '記録が見つかりません。';

  @override
  String get sakeDetailCouldNotSyncYourSavedSakeTo => '保存酒をサーバーへ同期できませんでした。';

  @override
  String get sakeDetailCouldNotSaveCheckYourConnectionAnd =>
      '保存に失敗しました。通信状態を確認してもう一度お試しください。';

  @override
  String get sakeDetailYouCanAddUpToThreePhotos => '写真は3枚まで追加できます。';

  @override
  String get sakeDetailTakeAPhoto => 'カメラで撮る';

  @override
  String get sakeDetailChooseFromPhotoLibrary => '写真ライブラリから選ぶ';

  @override
  String get sakeDetailCouldNotDeleteThePhoto => '写真を削除できませんでした。';

  @override
  String get sakeDetailPhotoDeleted => '写真を削除しました。';

  @override
  String get sakeDetailCouldNotDeleteThePhotoPleaseTry =>
      '写真を削除できませんでした。もう一度お試しください。';

  @override
  String get sakeDetailSaveThisSakeFirst => '先にこのお酒を記録してください。';

  @override
  String get sakeDetailCouldNotAddThePhoto => '写真を追加できませんでした。';

  @override
  String get sakeDetailPhotoAdded => '写真を追加しました。';

  @override
  String get sakeDetailCouldNotAddThePhotoPleaseTry =>
      '写真を追加できませんでした。もう一度お試しください。';

  @override
  String get sakeDetailChooseByCurrentLocationOrPlaceName => '現在地・店舗名から選ぶ';

  @override
  String get sakeDetailTags => 'タグ';

  @override
  String get sakeDetailKeepAMemory => '思い出をのこそう';

  @override
  String get sakeDetailTastingNotes => '感想メモ';

  @override
  String get sakeDetailRecordTheAromaFlavorAndFoodPairings => '香りや味、食事との相性を残す';

  @override
  String get sakeDetailSaving => '保存中…';

  @override
  String get sakeDetailSaveRecord => '記録を保存';

  @override
  String get sakeDetailDeleteThisPhoto => 'この写真を削除しますか？';

  @override
  String get sakeDetailThisActionCannotBeUndone => 'この操作は取り消せません。';

  @override
  String get sakeDetailNoReviewsYet => 'まだ評価はありません';

  @override
  String get sakeDetailRateThisSake2 => 'このお酒を評価';

  @override
  String get sakeDetailEditYourReview => '自分の評価を編集';

  @override
  String get sakeDetailReportThisReview2 => 'この評価を報告';

  @override
  String get sakeDetailYourRatingTasteScoresAndCommentWill =>
      '評価・味わい・コメントは表示名とアイコン付きで公開されます。';

  @override
  String get sakeDetailPublicTastingCommentOptional => 'みんなに公開する感想（任意）';

  @override
  String get sakeDetailSaveAndPublish => '公開して保存';

  @override
  String get sakeDetailDeletePublicReview => '公開評価を削除';

  @override
  String get sakeDetailBuyThisSake => 'このお酒を買う';

  @override
  String get sakeDetailAdsAndReferencePrices => '広告・参考価格';

  @override
  String get sakeDetailRakuten => '楽天市場';

  @override
  String get sakeDetailCouldNotOpenTheLink => 'リンクを開けませんでした。';

  @override
  String get sakeDetailSashimiAndGrilledWhiteFish => 'お刺身・白身魚の塩焼き';

  @override
  String get sakeDetailACleanFinishComplementsTheDelicateFlavor =>
      'すっきりしたキレが、魚の繊細な旨みを引き立てます。';

  @override
  String get sakeDetailSaltGrilledChickenSkewers => '焼き鳥（塩）';

  @override
  String get sakeDetailTheSavoryGrilledFlavorPairsWithA =>
      '香ばしさを受け止めながら、後味を軽やかに整えます。';

  @override
  String get sakeDetailSimmeredFishAndDaikon => 'ぶり大根・魚の煮付け';

  @override
  String get sakeDetailRichUmamiComplementsTheDashiBasedSeasoning =>
      'ふくらみのある旨みが、だしの効いた味付けによく合います。';

  @override
  String get sakeDetailMushroomRice => 'きのこの炊き込みご飯';

  @override
  String get sakeDetailEnjoyRiceDerivedBodyAlongsideEarthyMushroom =>
      '米由来のコクを、きのこの香りと一緒に楽しめます。';

  @override
  String get sakeDetailProsciuttoAndCreamCheese => '生ハムとクリームチーズ';

  @override
  String get sakeDetailAromaticSakePairsWithGentleSaltinessAnd =>
      '華やかな香りに、ほどよい塩味とミルキーなコクが寄り添います。';

  @override
  String get sakeDetailTeriyakiChicken => '鶏の照り焼き';

  @override
  String get sakeDetailTheSweetSavorySauceComplementsASoft =>
      '甘辛いタレと重なり、やわらかな余韻を楽しめます。';

  @override
  String get sakeDetailUnpasteurized => '生';

  @override
  String get sakeDetailTempura => '天ぷら';

  @override
  String get sakeDetailRefreshingAcidityBalancesTheRichnessOfFried =>
      '爽やかな酸味が、揚げ物の香ばしさを軽快にまとめます。';

  @override
  String get sakeDetailGrilledFishAndSeasonalSideDishes => '焼き魚と季節の小鉢';

  @override
  String get sakeDetailGentleFlavorsPairWellWithGrilledFish =>
      '穏やかな味わいなので、だしを生かした小鉢や焼き魚と合わせやすいです。';

  @override
  String get sakeDetailPriceUnavailable => '価格未登録';

  @override
  String get sakeDetailTaxIncluded => '（税込）';

  @override
  String get sakeDetailExcludingTax => '（税別）';

  @override
  String get sakeDetailSakeNameCopied => '日本酒名をコピーしました';

  @override
  String get sakeDetailTranslatingProductInformationIntoEnglish =>
      '商品情報を英語に翻訳中';

  @override
  String get sakeDetailEnglishTranslationIsUnavailablePleaseReloadTo =>
      '英語の翻訳を取得できませんでした。再読み込みしてお試しください。';

  @override
  String get sakeDetailNotesAdded => '感想あり';

  @override
  String get sakeDetailNoNotes => '感想なし';

  @override
  String get sakeDetailRich => '芳醇';

  @override
  String get sakeDetailJunmai => '純米酒';

  @override
  String get sakeDetailJunmaiGinjo => '純米吟醸酒';

  @override
  String get sakeDetailJunmaiDaiginjo => '純米大吟醸酒';

  @override
  String get sakeDetailTokubetsuJunmai => '特別純米酒';

  @override
  String get sakeDetailDaiginjo => '大吟醸酒';

  @override
  String get sakeDetailGinjo => '吟醸酒';

  @override
  String get sakeDetailHonjozo => '本醸造酒';

  @override
  String get sakeDetailTokubetsuHonjozo => '特別本醸造酒';

  @override
  String get sakeDetailFutsushu => '普通酒';

  @override
  String get sakeDetailJunmaiGinjo2 => '純米吟醸';

  @override
  String get sakeDetailJunmaiDaiginjo2 => '純米大吟醸';

  @override
  String get sakeDetailTokubetsuJunmai2 => '特別純米';

  @override
  String get sakeDetailDaiginjo2 => '大吟醸';

  @override
  String get sakeDetailGinjo2 => '吟醸';

  @override
  String get sakeDetailHonjozo2 => '本醸造';

  @override
  String get sakeDetailTokubetsuHonjozo2 => '特別本醸造';

  @override
  String get sakeDetailUnpasteurized2 => '生酒';

  @override
  String get sakeDetailUnpasteurizedUndiluted => '生原酒';

  @override
  String get sakeDetailUndiluted => '原酒';

  @override
  String get sakeDetailUnfiltered => '無濾過';

  @override
  String get sakeDetailStoredUnpasteurized => '生貯蔵';

  @override
  String get sakeDetailPasteurizedBeforeStorage => '生詰';

  @override
  String get sakeDetailHiyaoroshi => 'ひやおろし';

  @override
  String get sakeDetailAkiagari => '秋あがり';

  @override
  String get sakeDetailSparkling => 'スパークリング';

  @override
  String get sakeDetailChilled => '冷酒';

  @override
  String get sakeDetailRoomTemperature => '常温';

  @override
  String get sakeDetailWarm => 'ぬる燗';

  @override
  String get sakeDetailHot => '熱燗';

  @override
  String get sakeDetailYearRound => '通年';

  @override
  String get sakeDetailSeasonal => '季節限定';

  @override
  String get sakeDetailSpring => '春';

  @override
  String get sakeDetailSummer => '夏';

  @override
  String get sakeDetailAutumn => '秋';

  @override
  String get sakeDetailWinter => '冬';

  @override
  String sakeDetailPublicName(String name) {
    return '公開名: $name';
  }

  @override
  String sakeDetailPhotoSummary(int count, String notes) {
    return '写真 $count枚 ・ $notes';
  }

  @override
  String sakeDetailRatingSummary(String rating, int count) {
    return 'みんなの評価 $rating、$count件';
  }

  @override
  String sakeDetailReviewCount(int count) {
    return '$count件';
  }

  @override
  String sakeDetailVerifiedDate(String date) {
    return '$date確認';
  }

  @override
  String get sakeDetailOrangePurpleThisSake => '橙・紫：このお酒';

  @override
  String get sakeDetailBlueYourPreferences => '青：あなたの好きな傾向';

  @override
  String get sakeDetailMoreFromThisBrand => '同じ銘柄の商品';

  @override
  String get sakeDetailCouldNotLoadProductsRetry => '商品を取得できませんでした。再試行';

  @override
  String get sakeDetailThereAreNoOtherProductsFromThis => '同じ銘柄のほかの商品はまだありません';

  @override
  String get sakeDetailNewestFirst => '新着順';

  @override
  String get sakeDetailOldestFirst => '古い順';

  @override
  String get sakeDetailBestMatch => 'マッチ度順';

  @override
  String get sakeDetailCouldNotLoadTasteMatchesRetry => 'マッチ度を取得できませんでした。再試行';

  @override
  String get sakeDetailViewDetails => '詳細を見る';

  @override
  String get sakeDetailYouCanChooseAnotherCandidate => '候補から変更できます';

  @override
  String get sakeDetailSelected => '選択中';

  @override
  String get sakeDetailChooseThisProduct => 'この商品に変更';

  @override
  String get sakeDetailSearchAndSelectByName => '名前で探して選ぶ';

  @override
  String get sakeDetailAiFoundMoreCandidates => 'AIが追加候補を見つけました';

  @override
  String get sakeDetailThisInformationIsNotEnoughToIdentify =>
      'この情報だけでは商品を特定できませんでした';

  @override
  String get sakeDetailReviewTheNewlyFoundSake => '新発見のお酒を確認';

  @override
  String get sakeDetailTakeALabelPhotoToConfirm => 'ラベルを撮影して確認';

  @override
  String get sakeDetailSakeSummary => 'お酒の簡易情報';

  @override
  String get sakeDetailSampleFictionalProduct => 'サンプル（架空の商品）';

  @override
  String get sakeDetailAiEstimateForReference => 'AI推定・参考情報';

  @override
  String get sakeDetailSetYourPreferencesToSeeYourTaste =>
      '好みを設定するとマッチ度を表示できます。';

  @override
  String get sakeDetailSakeCharacteristics => 'お酒の特徴';

  @override
  String get sakeDetailCouldNotLoadMoreInformationReferTo =>
      '情報を取得できませんでした。読み取った説明を参考にしてください。';

  @override
  String get sakeDetailScannedDescription => '読み取った説明';

  @override
  String sakeDetailSortBy(String order) {
    return '並び替え：$order';
  }

  @override
  String get sakeDetailAroma => '香り';

  @override
  String get sakeDetailUmamiAndBody => '旨味・コク';

  @override
  String get sakeDetailLight => '軽快';

  @override
  String get sakeDetailBalanced => 'バランス';
}
