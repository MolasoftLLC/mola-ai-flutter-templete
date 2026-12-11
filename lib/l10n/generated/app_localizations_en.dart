// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SAKE MIKKE';

  @override
  String get navigationSearch => 'Search';

  @override
  String get navigationHome => 'Home';

  @override
  String get navigationMap => 'Map';

  @override
  String get newFeatureBadge => 'NEW & HANDY';

  @override
  String get convenientFeatureBadge => 'HANDY';

  @override
  String get mapSearchShortcut => 'Map search';

  @override
  String get mapSearchShortcutDescription => 'Find sake by shop';

  @override
  String get fastSearchShortcut => 'Quick search';

  @override
  String get fastSearchShortcutDescription => 'Scan a label to search';

  @override
  String get scanMethodGoogleLens => 'Google Lens';

  @override
  String get scanMethodChatGpt => 'ChatGPT vision';

  @override
  String registeredVenueCount(int count) {
    return '$count registered shops';
  }

  @override
  String get navigationMenuAnalysis => 'Menu Scan';

  @override
  String get navigationRecommendation => 'For You';

  @override
  String get navigationScan => 'Scan';

  @override
  String get navigationTimeline => 'Timeline';

  @override
  String get navigationMyPage => 'My Page';

  @override
  String get newHomeSearchHint => 'Search by name, type, and more';

  @override
  String get newHomeRecentSakes => 'Recently viewed sake';

  @override
  String get newHomeTimeline => 'Timeline';

  @override
  String get searchPageTitle => 'Sake Search';

  @override
  String get menuSearchPageTitle => 'Menu Scan';

  @override
  String get preferenceSearchPageTitle => 'Find by Taste';

  @override
  String get helpGuide => 'Help guide';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get mainSearchHelpTitle => 'How to search for sake';

  @override
  String get menuSearchHelpTitle => 'How to scan a menu';

  @override
  String get myPageHelpTitle => 'How to use My Page';

  @override
  String get helpBottleFlowTitle => 'Scan a sake bottle';

  @override
  String get helpBottleFlowDescription =>
      'On the Bottle Scan tab, take or select a photo. AI analyzes the label and retrieves sake information. Use the save button to add the result to My Page.';

  @override
  String get helpAfterAnalysisTitle => 'After analysis';

  @override
  String get helpAfterAnalysisDescription =>
      'Enter a brand name and tap Analyze only to see details such as the brewery and flavor. Use favorites and saved sake to build your own list.';

  @override
  String get helpMenuCaptureTitle => 'Photograph or upload a menu';

  @override
  String get helpMenuCaptureDescription =>
      'Upload a restaurant menu photo from the Menu Scan tab to list the sake shown in it. Keep the screen open until analysis finishes.';

  @override
  String get helpMenuResultTitle => 'Review the results';

  @override
  String get helpMenuResultDescription =>
      'Tap a detected sake to view its brewery, flavor, and recommendation score. Add favorites with the heart or save entries to My Page for tasting notes.';

  @override
  String get helpSavedListTitle => 'Review your saved sake';

  @override
  String get helpSavedListDescription =>
      'My Page brings together your saved sake and favorites. Tap an entry to edit its details, notes, and photos.';

  @override
  String get helpPreferenceAnalysisTitle => 'Analyze your favorites';

  @override
  String get helpPreferenceAnalysisDescription =>
      'AI analyzes your preferences from your favorite sake. You can also edit the resulting preference profile yourself.';

  @override
  String get termsTitle => 'SAKE MIKKE Terms of Use';

  @override
  String get termsAiUsage =>
      'SAKE MIKKE is a sake-focused app that uses AI provided by Google LLC and OpenAI. You may lose access to the service if you do any of the following:\n\n• Send an unnecessary number of requests\n• Use generated data commercially\n• Violate any other terms established by Google LLC or OpenAI';

  @override
  String get termsAiDisclaimer =>
      'Depending on the availability and behavior of the AI services, the app may fail to respond or may return inaccurate or unreliable information. The development team assumes no liability for any inconvenience or loss this may cause. Please use the app with this understanding.';

  @override
  String get termsAccount =>
      'This service uses email addresses and passwords for sign-in. If unauthorized use is suspected, features may be restricted or your access may be suspended.';

  @override
  String get termsContentPolicy =>
      'Users may not post inappropriate photos or information such as the following:\n\n• Photos containing people\n• Violent, threatening, discriminatory, or harassing content\n• Sexual content (excluding alcohol-related content)\n• Content that infringes copyright or other intellectual property rights\n• Any other content we deem inappropriate\n\nThe app uses AI to prevent photos other than sake bottles from being posted. However, inappropriate posts that are detected may be hidden or deleted.';

  @override
  String get termsServiceAvailability =>
      'The service may be suspended or discontinued without notice for operational reasons. Analysis images and other data stored on the server may be deleted as a result. Be sure to keep your own copy of important data.';

  @override
  String get termsClosing =>
      'By accepting the terms above, we hope you enjoy using SAKE MIKKE.';

  @override
  String get sakeTrivia => 'SAKE TRIVIA';

  @override
  String get triviaLoadFailed => 'Could not load sake trivia';

  @override
  String get triviaQuestionFallback => 'Did you know?';

  @override
  String get triviaTailOne =>
      'It is a useful detail to remember when ordering sake.';

  @override
  String get triviaTailTwo =>
      'Knowing this can open up more pairing possibilities.';

  @override
  String get triviaTailThree =>
      'It makes a great conversation starter with friends.';

  @override
  String get triviaTailFour =>
      'Keep it in mind for your next brewery visit or tasting.';

  @override
  String get triviaTailFive =>
      'A little knowledge makes choosing sake even more enjoyable.';

  @override
  String get everyoneSake => 'Everyone\'s Sake';

  @override
  String get publicTimelineEmpty =>
      'There are no saved sake posts on the timeline yet.\nPosts from other users will appear here.';

  @override
  String get myPosts => 'My Timeline Posts';

  @override
  String get myPostsEmpty =>
      'You have not shared any sake on the timeline yet.\nShare one of your favorites!';

  @override
  String get understood => 'Got it';

  @override
  String get envyTutorialTitle => 'Send some envy';

  @override
  String get envyTutorialDescription =>
      'Tap Good on a sake that catches your eye.\nIt is anonymous, so feel free to tap away!';

  @override
  String get timelineLoginTitle => 'Sign in to enjoy more';

  @override
  String get timelineLoginMessage =>
      'Sign in to save, favorite, envy, or report posts from the timeline.';

  @override
  String get rankingLoginMessage => 'Sign in to send envy from the ranking.';

  @override
  String get dataFetchFailed =>
      'Could not load the data. Check your connection.';

  @override
  String get reload => 'Reload';

  @override
  String get envySent => 'Envy sent!';

  @override
  String get envySendFailed => 'Could not send envy. Check your connection.';

  @override
  String get envyAlready => 'You already envied this post!';

  @override
  String get reportAccepted => 'Thank you. Your report has been received.';

  @override
  String get reportAlready => 'You have already reported this post.';

  @override
  String get reportFailed =>
      'Could not submit the report. Check your connection.';

  @override
  String get refresh => 'Refresh';

  @override
  String get envyRankingTitle => 'Most Envied Sake';

  @override
  String get envyRankingSubtitle => 'See the top 20 most-envied posts';

  @override
  String tasteLabel(String taste) {
    return 'Taste: $taste';
  }

  @override
  String get readMore => 'Read more';

  @override
  String get anonymousUser => 'Anonymous user';

  @override
  String get reportPostTitle => 'Report this post?';

  @override
  String get reportPostDescription =>
      'This post will be reported for review. Do you want to continue?';

  @override
  String get no => 'No';

  @override
  String get yes => 'Yes';

  @override
  String get rankingEmpty => 'There are no posts to rank yet.';

  @override
  String get rankingFetchFailed =>
      'Could not load the ranking. Please wait and try again.';

  @override
  String get ownPostsLoginRequired => 'Sign in to view your posts.';

  @override
  String get sessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get timelineLoginRequired => 'Sign in to view the timeline.';

  @override
  String get preferenceSweet => 'Sweet';

  @override
  String get preferenceDry => 'Dry';

  @override
  String get preferenceClean => 'Clean';

  @override
  String get preferenceFruity => 'Fruity';

  @override
  String get preferenceNigori => 'Nigori';

  @override
  String get preferenceSparkling => 'Lightly sparkling';

  @override
  String get preferenceAcidic => 'Acidic';

  @override
  String get favoriteSakeQuestion => 'What kind of sake do you like?';

  @override
  String get selectPreferenceFeatures =>
      'Select one or more characteristics you enjoy';

  @override
  String get selectAtLeastOne => 'Select at least one option';

  @override
  String get preferencesChangeAnytime =>
      'You can change this anytime from My Page!';

  @override
  String betaVersion(String version) {
    return 'Beta $version';
  }

  @override
  String get noBottleImages => 'No bottle images have been saved';

  @override
  String get captureBottleHint => 'Try taking a photo with Bottle Scan';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get unknownSake => 'Unknown sake';

  @override
  String capturedDate(String date) {
    return 'Captured: $date';
  }

  @override
  String get deleteBottleImageTitle => 'Delete image';

  @override
  String get deleteBottleImageDescription => 'Delete this sake bottle image?';

  @override
  String get errorSelectImage => 'Could not select the image';

  @override
  String get unanalyzedBottle => 'Unanalyzed bottle';

  @override
  String get errorSaveBottleImage => 'Could not save the bottle image';

  @override
  String get errorLoadBottleImages => 'Could not load bottle images';

  @override
  String get errorDeleteBottleImage => 'Could not delete the bottle image';

  @override
  String get axisFruity => 'Fruity';

  @override
  String get axisCalm => 'Subtle';

  @override
  String get axisSweetness => 'Sweetness';

  @override
  String get axisDry => 'Dry';

  @override
  String get axisSweet => 'Sweet';

  @override
  String get axisAcidity => 'Acidity';

  @override
  String get axisLowAcid => 'Low';

  @override
  String get axisHighAcid => 'High';

  @override
  String get axisUmami => 'Umami';

  @override
  String get axisLight => 'Light';

  @override
  String get axisRich => 'Rich';

  @override
  String get axisFinish => 'Finish';

  @override
  String get axisMellow => 'Mellow';

  @override
  String get axisSharp => 'Sharp';

  @override
  String get axisSpiciness => 'Spiciness';

  @override
  String get axisGentle => 'Gentle';

  @override
  String get axisKick => 'Bold';

  @override
  String get tasteTrendSample => 'Your sake profile (sample)';

  @override
  String get tasteTrend => 'Your sake profile';

  @override
  String get tasteTrendSampleDescription =>
      'Your personalized chart will appear here once you have enough favorite sake data.';

  @override
  String get editTasteProfile => 'Edit yourself';

  @override
  String get editTasteProfileTitle => 'Edit your taste preferences';

  @override
  String get tasteTrendDescription =>
      'Your taste preferences. Adjust them to update your sake match scores.';

  @override
  String get signedInUsersOnly => 'Signed-in users only';

  @override
  String get tasteChartLoginDescription =>
      'Generate a preference chart from your favorite sake. Sign in to view your personalized analysis.';

  @override
  String get loginToViewChart => 'Sign in to view chart';

  @override
  String get sakeDiagnosisTitle => 'Sake analysis from your favorites';

  @override
  String get tasteChartUpdated =>
      'Your taste chart has been updated!\nAdd more favorites to improve its accuracy.';

  @override
  String get sakeDiagnosisFailed =>
      'Could not create an analysis from your favorites. Try adding different sake.';

  @override
  String get savePreferenceAndClose => 'Save to preferences and close';

  @override
  String get badges => 'Badges';

  @override
  String get achievementWelcomeTitle => 'Welcome Toast';

  @override
  String get achievementWelcomeDescription =>
      'Keep using the app to collect badges';

  @override
  String get achievementBottleTitle => 'Bottle Master';

  @override
  String get achievementBottleDescription =>
      'Learn more about sake through bottle analysis';

  @override
  String get achievementEnvyTitle => 'Envy Collector';

  @override
  String get achievementEnvyDescription =>
      'Collect envy and become the center of attention';

  @override
  String get badgeComplete => 'Complete! You earned this badge';

  @override
  String badgeRemaining(int count) {
    return '$count more to the next badge';
  }

  @override
  String get badgeStart => 'Start your first challenge';

  @override
  String get goldBadge => 'Gold badge';

  @override
  String get silverBadge => 'Silver badge';

  @override
  String get bronzeBadge => 'Bronze badge';

  @override
  String get badgeNotEarned => 'Not earned';

  @override
  String get totalEnvyPoints => 'Total envy points';

  @override
  String get mapContributionPoints => 'Map contribution points';

  @override
  String mapContributionPointCount(int count) {
    return '$count pt';
  }

  @override
  String get mapContributionHint =>
      'Earn 10 pt for adding a shop and sake, once per shop and sake.';

  @override
  String get collectEnvy => 'Collect envy';

  @override
  String envyEarnedCount(int count) {
    return 'You have received $count envy points';
  }

  @override
  String get envyShareHint =>
      'Share on the timeline to receive envy from the community';

  @override
  String get everyonePraises => 'Community favorite!';

  @override
  String get tryCollecting => 'Start collecting';

  @override
  String get timelineIntroTitle => 'Welcome to the Timeline';

  @override
  String get timelineIntroDescription =>
      'Discover sake enjoyed by the community.\nSave anything that catches your eye to build your own list!';

  @override
  String get timelineIntroEnvyHint =>
      'Tap 👍 when you see a sake worth envying.';

  @override
  String get timelinePublishingTitle => 'Timeline publishing';

  @override
  String get timelinePublishingDescription =>
      'Only the sake information and the first photo will appear on the timeline. Your private notes and impressions will not be shown.';

  @override
  String get continueAnalysis => 'Keep enabled';

  @override
  String get removeCheck => 'Turn off';

  @override
  String get loginToToggleAutoPost => 'Sign in to change automatic posting.';

  @override
  String get autoPostUpdateFailed =>
      'Could not update automatic posting. Please wait and try again.';

  @override
  String autoPostUpdated(String status) {
    return 'Automatic posting to X is now $status.';
  }

  @override
  String get statusOn => 'on';

  @override
  String get statusOff => 'off';

  @override
  String get autoPostDialogTitle => 'About automatic posting to X';

  @override
  String get autoPostDialogDescription =>
      'One photo and the analysis are posted to SAKEPEDIA’s X account. You do not need to connect your own X account.';

  @override
  String get continuePosting => 'Keep automatic posting on';

  @override
  String get disableAutoPost => 'Turn automatic posting off';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Use device language';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageEnglish => 'English';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get licenseInformation => 'Licenses';

  @override
  String get developer => 'Developer';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saveAction => 'Save';

  @override
  String get apply => 'Apply';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get search => 'Search';

  @override
  String get close => 'Close';

  @override
  String get unknown => 'Unknown';

  @override
  String get unknownName => 'Unknown name';

  @override
  String get updateRequiredMessage =>
      'Thank you for using SAKE MIKKE. This version is no longer supported. Please update the app from the store.';

  @override
  String get openAppStore => 'Open App Store';

  @override
  String get openPlayStore => 'Open Google Play';

  @override
  String get welcomeTitle => 'Welcome to SAKE MIKKE!';

  @override
  String get welcomeDescription =>
      'Sign in with your email to sync saved sake and favorites across devices. Complete verification using the email sent after signing in.';

  @override
  String get welcomeFree => 'Free to use';

  @override
  String get welcomeBackup => 'Automatically back up saved sake and favorites';

  @override
  String get welcomeMoreStorage => 'Save more sake';

  @override
  String get loginOrRegisterWithEmail => 'Sign in or register with email';

  @override
  String get continueAsGuest => 'Continue without signing in';

  @override
  String get loginLaterHint => 'You can sign in later from My Page.';

  @override
  String get loginBenefitsTitle => 'Get more by signing in';

  @override
  String get loginBenefitsDescription =>
      'You can use the app without registering. Sign in for a higher save limit, backups, and syncing across devices.';

  @override
  String get userFallbackName => 'User';

  @override
  String get signedIn => 'Signed in';

  @override
  String helloUser(String name) {
    return 'Hello, $name!';
  }

  @override
  String get authPageTitle => 'Sign in or register with email';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signInAction => 'Sign in';

  @override
  String get signUpAction => 'Create account';

  @override
  String get signInDescription =>
      'Sign in with your registered email and password. If you forgot your password, you can request a reset email.';

  @override
  String get signUpDescription =>
      'Create an account with an email and password. You can use the same details to sign in afterward.';

  @override
  String get emailAddress => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get guestUseAvailable => 'You can use the app without registering.';

  @override
  String get passwordMismatch => 'The passwords do not match.';

  @override
  String get passwordResetSent =>
      'A password reset email was sent. Please also check your spam folder.';

  @override
  String get verificationEmailSent =>
      'A verification email was sent. Check your inbox and spam folder, open the link, then sign in again.';

  @override
  String get passwordResetEmailSent => 'A password reset email was sent.';

  @override
  String get loginCompleted => 'Signed in.';

  @override
  String get logoutCompleted => 'Signed out.';

  @override
  String get withdrawalAccepted => 'Account deletion request received.';

  @override
  String get withdrawalAcceptedNotice =>
      'Deleting many photos may take some time. The process continues even if you close the app.';

  @override
  String get withdrawalUnconfirmed =>
      'We couldn’t confirm your account deletion request. Please check your connection.';

  @override
  String get accountDeleted => 'Account deleted.';

  @override
  String get accountDeletedLocalDataNotice =>
      'Search history, some images, and stamps collected while signed out may remain on your device after account deletion. Uninstalling the app removes this data from the app’s storage.\n\nImages saved to your device’s Photos app or Gallery remain on your device.';

  @override
  String get nicknameUpdated => 'Nickname updated.';

  @override
  String get accountSettings => 'Account settings';

  @override
  String get notSet => 'Not set';

  @override
  String get nickname => 'Nickname';

  @override
  String get nicknameHint => 'Example: Sake fan';

  @override
  String get saveNickname => 'Save nickname';

  @override
  String get errorEnterNickname => 'Enter a nickname.';

  @override
  String get errorNicknameLength =>
      'Enter a nickname of no more than 10 characters.';

  @override
  String get errorNicknameUpdate =>
      'Could not update the nickname. Please wait and try again.';

  @override
  String get updating => 'Updating...';

  @override
  String get changeIcon => 'Change profile image';

  @override
  String get iconUpdated => 'Profile image updated.';

  @override
  String get errorIconUpdate =>
      'Could not update the profile image. Please wait and try again.';

  @override
  String get selectFromPhotoLibrary => 'Choose from photo library';

  @override
  String get emailChangeUnavailable =>
      'The email address cannot currently be changed in the app.';

  @override
  String get signingOut => 'Signing out...';

  @override
  String get signOut => 'Sign out';

  @override
  String get accountDeletion => 'Delete account';

  @override
  String get accountDeletionConfirmation => 'Confirm account deletion';

  @override
  String get accountDeletionWarning =>
      'Deleting your account permanently removes all saved sake, favorites, and preference data. This cannot be undone.';

  @override
  String get accountDeletionWarningShort =>
      'Deleting your account removes all saved sake, favorites, and preference data.';

  @override
  String get enterPasswordToConfirm => 'Enter your password to confirm.';

  @override
  String get deleteAction => 'Delete';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get nameSearch => 'Search by name';

  @override
  String get bottleSearch => 'Scan bottle';

  @override
  String get sakeName => 'Sake name';

  @override
  String get enterSakeName => 'Enter a sake name';

  @override
  String get sakeType => 'Type';

  @override
  String get enterOptionalSakeType => 'Enter a type (optional)';

  @override
  String get selectBottleImage => 'Select a photo of a sake label or bottle';

  @override
  String get tapToSelectImage => 'Tap to select an image';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get shareToTimeline => 'Show on the timeline';

  @override
  String get onlyFirstImageShared => 'Only the first image will be shared.';

  @override
  String get autoPostToX => 'Automatically post to X';

  @override
  String get scanPostToX => 'Post to X too';

  @override
  String get scanPostToXDescription =>
      'View details posts one photo and the analysis to SAKEPEDIA’s X account. Use this checkbox to turn posting on or off.';

  @override
  String get autoPostToXDescription =>
      'Your photo and analysis are posted to SAKEPEDIA’s X account. Use this checkbox to turn posting on or off.';

  @override
  String get loginToChangeSetting => 'Sign in to change this setting.';

  @override
  String get loadingAutoPostSetting => 'Loading the auto-post setting...';

  @override
  String get updatingSetting => 'Updating setting...';

  @override
  String get analyzeAndSave => 'Analyze and save';

  @override
  String get analyzeOnly => 'Analyze only';

  @override
  String get analyzingWithAd =>
      'Analyzing... Thank you for supporting us by viewing ads.';

  @override
  String get loadingSakeInfo => 'Loading sake information...';

  @override
  String get aiAnalysisResult => 'AI analysis';

  @override
  String get tryBackLabelHint => 'The back label may work better.';

  @override
  String get saveSake => 'Save';

  @override
  String get removeSavedSake => 'Remove from saved';

  @override
  String get savedToMyPage => 'Saved to My Page!';

  @override
  String get favorite => 'Favorite';

  @override
  String get removeFavorite => 'Remove favorite';

  @override
  String get unknownType => 'Unknown type';

  @override
  String get loadingDetails => 'Loading details...';

  @override
  String get detailsUnavailable => 'Details could not be loaded';

  @override
  String get expand => 'Expand';

  @override
  String get highlyRecommended => 'Highly recommended!';

  @override
  String get recommended => 'Recommended!';

  @override
  String get goodSake => 'Good choice';

  @override
  String get characteristics => 'Characteristics';

  @override
  String get brewery => 'Brewery';

  @override
  String get sakeMeterValue => 'Sake meter value';

  @override
  String get searchByType => 'Search by type';

  @override
  String get sweet => 'Sweet';

  @override
  String get dry => 'Dry';

  @override
  String get savedSake => 'Saved sake';

  @override
  String get savedSakeEmpty => 'No saved sake yet.';

  @override
  String get savedSakeEmptyHint =>
      'No saved sake yet.\nBookmark sake from Menu Scan to see it here!';

  @override
  String get sort => 'Sort';

  @override
  String get gridView => 'Grid view';

  @override
  String get listView => 'List view';

  @override
  String get filterByTag => 'Filter by tag';

  @override
  String get noAvailableTags => 'No tags are available yet.';

  @override
  String savedSakeLimit(int count) {
    return 'You can save up to $count sake entries. Please remove an entry before saving another.';
  }

  @override
  String removedFromSaved(String name) {
    return 'Removed $name from saved sake';
  }

  @override
  String get sakeDetails => 'Sake details';

  @override
  String get price => 'Price';

  @override
  String get recommendationScore => 'Recommendation';

  @override
  String get tasteAndFeatures => 'Taste & characteristics';

  @override
  String get description => 'Description';

  @override
  String get basicInformation => 'Basic information';

  @override
  String get noDetailedInformation => 'No detailed information is available.';

  @override
  String get processing => 'Processing…';

  @override
  String savedDate(String date) {
    return 'Saved $date';
  }

  @override
  String get syncedToServer => 'Saved to server';

  @override
  String get localOnly => 'Not synced (stored on this device only)';

  @override
  String get notSynced => 'Not synced';

  @override
  String consumedAt(String place) {
    return 'Where you drank or bought it: $place';
  }

  @override
  String get noMatchingTags => 'No sake matches the selected tags.';

  @override
  String get syncToServer => 'Sync to server';

  @override
  String get manualNameSearchHint =>
      'You can search by entering the name manually';

  @override
  String get reanalyze => 'Analyze again';

  @override
  String get change => 'Change';

  @override
  String get loginToReanalyze => 'Sign in to analyze again';

  @override
  String get loginToReanalyzeAfterRename =>
      'Sign in to analyze again after renaming';

  @override
  String get memo => 'Notes';

  @override
  String get memoFilterHint => 'Add tags to filter your saved sake list.';

  @override
  String get impressionLabel => 'Impressions (up to 200 characters)';

  @override
  String get impressionHint =>
      'Record your impressions of the flavor and aroma';

  @override
  String get placeConsumed => 'Where you drank or bought it';

  @override
  String registeredShop(String shop) {
    return 'Registered shop: $shop';
  }

  @override
  String get placeConsumedHint => 'Select a shop from Google search results';

  @override
  String get addConsumedPlace => 'Add shop';

  @override
  String get changeConsumedPlace => 'Change shop';

  @override
  String get shopContributionNotice =>
      'Selecting a shop anonymously adds the shop, sake and captured photos to the map. Earn 10 pt for the first registration.';

  @override
  String get findPlaceNearby => 'Nearby';

  @override
  String get findPlaceByName => 'Search by name';

  @override
  String get placeNameSearchHint => 'Enter a restaurant or place name';

  @override
  String get searchingNearbyPlaces => 'Searching near your location…';

  @override
  String get searchingPlaces => 'Searching for places…';

  @override
  String get noNearbyPlaces => 'No nearby places found';

  @override
  String get noPlaceResults => 'No matching places found';

  @override
  String useEnteredPlace(String place) {
    return 'Use “$place”';
  }

  @override
  String get placeSearchFailed =>
      'Could not search for shops. Please try again later.';

  @override
  String get locationServicesDisabled =>
      'Turn on Location Services on your device';

  @override
  String get locationPermissionDenied =>
      'Location permission is required to find nearby places';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Allow location access from Settings';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get poweredByGoogle => 'Powered by Google';

  @override
  String get saveMemories => 'Save your memories';

  @override
  String get recordPrompt => 'Would you like to keep a record of this sake?';

  @override
  String get add => 'Add';

  @override
  String get maxThreeImages => 'You can add up to three images';

  @override
  String get syncToAddImages => 'Sync to the server to add images';

  @override
  String get memoSaved => 'Notes saved';

  @override
  String get savingToServer => 'Saving to server…';

  @override
  String get savedToServer => 'Saved to server';

  @override
  String get errorSaveToServer =>
      'Could not save to the server. Check your connection.';

  @override
  String get errorEnterSakeNameDetail => 'Enter the sake name';

  @override
  String get noChanges => 'There are no changes';

  @override
  String get nameSaved => 'Name saved';

  @override
  String get reanalyzing => 'Analyzing again…';

  @override
  String get reanalyzeCompleted => 'Analysis completed';

  @override
  String get errorReanalyze =>
      'Analysis failed. Check your connection and try again.';

  @override
  String get syncingWithServer => 'Syncing with server…';

  @override
  String get syncedWithServer => 'Synced with server!';

  @override
  String get errorSync => 'Sync failed. Check your connection and try again.';

  @override
  String get imageAdded => 'Image added';

  @override
  String get deleteImageConfirmation => 'Delete this image?';

  @override
  String get deleteImageDescription =>
      'This image will be removed from the list.';

  @override
  String get deleteImage => 'Delete image';

  @override
  String get imageDeleted => 'Image deleted';

  @override
  String get errorImageAdd => 'Could not add the image';

  @override
  String get errorImageDelete => 'Could not delete the image';

  @override
  String get addedToFavorites => 'Added to favorites';

  @override
  String get removedFromFavoritesToast => 'Removed from favorites';

  @override
  String get missingSavedIdReanalyze =>
      'Analysis is unavailable because the saved ID is missing';

  @override
  String get errorVisibilityUpdate =>
      'Could not update visibility. Check your connection.';

  @override
  String get missingSavedIdServerSave =>
      'The entry cannot be saved to the server because its saved ID is missing';

  @override
  String get loginForServerReanalyze => 'Sign in to use server analysis';

  @override
  String get savedIdNotFound => 'The saved ID could not be found';

  @override
  String get syncableSavedIdNotFound => 'No saved ID is available to sync.';

  @override
  String get savedInformationNotFound => 'Saved information could not be found';

  @override
  String get favoriteSake => 'Favorite sake';

  @override
  String get favoriteEmpty =>
      'No favorites yet.\nSearch for sake and tap the heart icon!';

  @override
  String removedFromFavorites(String name) {
    return 'Removed $name from favorites';
  }

  @override
  String get favoriteDiagnosis => 'Sake analysis from your favorites';

  @override
  String get diagnosisDailyLimit =>
      'You can run this analysis up to three times per day. Please try again later.';

  @override
  String get needMoreFavorites => 'Add a few more favorite sake first.';

  @override
  String get tastePreferences => 'Sake preferences';

  @override
  String get tastePreferencesDescription =>
      'Describe what you enjoy to make it easier to find sake recommendations.';

  @override
  String get tastePreferencesHint =>
      'Example: I like sweet, fruity sake and prefer it not too dry.';

  @override
  String get preferencesSaved => 'Preferences saved';

  @override
  String get menuPhotoDescription => 'Upload a menu photo to find sake';

  @override
  String get searchSakeFromMenu => 'Find sake';

  @override
  String get detectedSake => 'Detected sake';

  @override
  String get menuHistory => 'Scan history';

  @override
  String get noMenuHistory => 'No scan history';

  @override
  String get pastMenuAnalysis => 'Previous menu scans';

  @override
  String get deleteConfirmation => 'Confirm deletion';

  @override
  String get deleteMenuHistoryConfirmation =>
      'Delete this menu scan from history?';

  @override
  String get delete => 'Delete';

  @override
  String menuPrintedName(String name) {
    return 'On the menu: $name';
  }

  @override
  String analyzeNextMenuBatch(int count) {
    return 'Analyze next $count';
  }

  @override
  String sakeCount(int count) {
    return '$count sake entries';
  }

  @override
  String get enterStoreName => 'Enter restaurant name';

  @override
  String get enterStoreNameHint => 'Enter the restaurant name';

  @override
  String get preferenceSearchDescription => 'Find sake by region and flavor!';

  @override
  String get searchByRegion => 'Search by region';

  @override
  String get continueInquiry => 'Ask another question';

  @override
  String get flavorGroupOne => 'Flavor profile 1';

  @override
  String get flavorGroupTwo => 'Flavor profile 2';

  @override
  String get specificDesignation => 'Sake classification';

  @override
  String get selectRegion => 'Select a region';

  @override
  String get region => 'Region';

  @override
  String get flavor => 'Aroma & profile';

  @override
  String get taste => 'Taste';

  @override
  String get type => 'Type';

  @override
  String get askAi => 'Ask AI';

  @override
  String get savedLimitTitle => 'Saved sake limit reached';

  @override
  String savedLimitMessage(int count) {
    return 'Create a free account to increase your saved sake limit.\nYour current limit is $count.\nRegister before analysis to save more sake for free!';
  }

  @override
  String get favoriteLimitTitle => 'Favorites limit reached';

  @override
  String favoriteLimitMessage(int count) {
    return 'Create a free account to increase your favorites limit.\nYour current limit is $count.\nRegister to add unlimited favorites!';
  }

  @override
  String get goToLoginOrRegister => 'Sign in or register';

  @override
  String get adConfirmation => 'Watch an ad?';

  @override
  String get adFeatureDescription => 'Watch an ad to use this feature.';

  @override
  String get searchAdDescription =>
      'Watch an ad to search for sake information. Thank you for your support.';

  @override
  String get bottleAdDescription =>
      'Watch an ad to analyze the sake bottle. Continue?';

  @override
  String get menuAdDescription =>
      'Watch an ad to analyze sake information from a menu.';

  @override
  String get searchCancelled =>
      'Search canceled. Please consider watching the ad next time.';

  @override
  String get analysisCancelled =>
      'Analysis canceled. Please consider watching the ad next time.';

  @override
  String get imageSaveFailed => 'Could not save the image';

  @override
  String get agree => 'Continue';

  @override
  String get errorEnterEmail => 'Enter your email address.';

  @override
  String get errorEnterPassword => 'Enter your password.';

  @override
  String get errorPasswordLength =>
      'Enter a password with at least 6 characters.';

  @override
  String get errorInvalidEmail => 'Enter a valid email address.';

  @override
  String get errorInvalidCredential =>
      'The email address or password is incorrect.';

  @override
  String get errorUserNotFound =>
      'No matching user was found. Check whether you have registered.';

  @override
  String get errorEmailInUse => 'This email address is already in use.';

  @override
  String get errorWeakPassword => 'Choose a stronger password.';

  @override
  String get errorTooManyRequests =>
      'Too many requests. Please wait and try again.';

  @override
  String get errorSignInFailed =>
      'Sign-in failed. Check your connection and try again.';

  @override
  String get errorSignUpFailed =>
      'Registration failed. Please wait and try again.';

  @override
  String get errorVerificationEmailFailed =>
      'Could not send the verification email. Please wait and try again.';

  @override
  String get errorEmailSendFailed =>
      'Could not send the email. Check your connection and try again.';

  @override
  String get errorSignOutFailed =>
      'Sign-out failed. Please wait and try again.';

  @override
  String get errorUserDisabled =>
      'This email address cannot be used. Try another email address.';

  @override
  String get errorRecentLoginRequired =>
      'For security, please sign out and sign in again before retrying.';

  @override
  String get errorLoginStateUnavailable =>
      'Your sign-in state could not be confirmed. Sign in again and retry.';

  @override
  String get errorAuthenticationFailed =>
      'Authentication failed. Check your connection and try again.';

  @override
  String get errorAccountDeletion =>
      'Could not delete the account. Please wait and try again.';

  @override
  String get errorGeneric => 'An error occurred. Please try again.';

  @override
  String get errorEnterSakeName => 'Enter a sake name.';

  @override
  String get manualSakeSearchTitle =>
      'We could not identify the sake name with enough confidence';

  @override
  String manualSakeSearchDescription(String query) {
    return 'Search for “$query” and choose from the candidates.';
  }

  @override
  String manualSakeSearchAction(String query) {
    return 'Search for “$query”';
  }

  @override
  String get errorSakeNotFound => 'No sake information was found.';

  @override
  String get errorSakeFetch => 'Could not load sake information.';

  @override
  String get errorImageNotFound => 'The image to analyze could not be found.';

  @override
  String get errorMenuExtraction => 'Could not extract sake information.';

  @override
  String get errorNoSakeExtracted => 'No sake information could be extracted.';

  @override
  String get errorSakeDetailFetch =>
      'Could not load detailed sake information.';

  @override
  String get noPreferenceConfigured =>
      'Set your preferences before trying this feature.';

  @override
  String get fastLabelScan => 'Scan a label';

  @override
  String get frontLabelScanTitle => 'Capture the front label';

  @override
  String get frontLabelScanDescription =>
      'Align the bottle with the guide and move close enough to capture a large, clear label.';

  @override
  String get backLabelScanTitle => 'Capture the back label';

  @override
  String get backLabelScanDescription =>
      'Make sure the product name, producer, and volume are readable.';

  @override
  String get scanBackPromptTitle => 'Capture the back label';

  @override
  String get scanBackPromptOcrUnreadable =>
      'We couldn\'t read the text on the front label. Capture the back label so the product name and producer are visible.';

  @override
  String get scanBackPromptNoCatalogMatch =>
      'We couldn\'t identify the product from the front label alone. Capture the back label showing the product name and producer.';

  @override
  String get scanBackPromptLowConfidence =>
      'The front label didn\'t provide enough information to narrow down the product. Capture the back label to confirm it.';

  @override
  String get scanBackPromptAction => 'Capture back label';

  @override
  String get scanRetakeFrontAction => 'Retake front label';

  @override
  String get captureLabel => 'Capture label';

  @override
  String get closeUpMode => 'Close-up';

  @override
  String get selectFromGallery => 'Choose from gallery';

  @override
  String get searchingLabel => 'Matching this sake…';

  @override
  String get isThisSake => 'Is this the sake?';

  @override
  String get whichSakeCandidate => 'Is it one of these?';

  @override
  String get officiallyVerified => 'Officially verified';

  @override
  String get yesThisSake => 'Yes, this is it';

  @override
  String get showOtherCandidate => 'Other candidates';

  @override
  String get wrongTakeBackLabel => 'Not this one — scan back label';

  @override
  String get wrongRetakeBackLabel => 'Not this one — retake back label';

  @override
  String get searchCandidatesWithAi => 'Find more candidates with AI';

  @override
  String get searchCandidatesWithAiDescription =>
      'Analyze the captured front and back labels for more candidates';

  @override
  String get loadingSakeOverview => 'Loading sake information…';

  @override
  String get scanCompleted => 'Sake identified';

  @override
  String get finishScan => 'View details';

  @override
  String get scanNextBottle => 'Scan next';

  @override
  String get scanCameraPermissionDenied =>
      'Camera access is not allowed. Enable it in device settings or choose an image from your gallery.';

  @override
  String get scanCameraUnavailable =>
      'The camera is unavailable. Choose an image from your gallery instead.';

  @override
  String get retryScan => 'Start over';

  @override
  String get scanErrorCompression =>
      'The image could not be prepared. Try another image.';

  @override
  String get scanErrorTimeout =>
      'The request timed out. Check your connection.';

  @override
  String get scanErrorNoCandidates => 'No matching sake candidates were found.';

  @override
  String get scanErrorSessionExpired =>
      'This scan session expired. Please start over.';

  @override
  String get scanErrorRateLimited =>
      'Too many requests. Please wait and try again.';

  @override
  String get scanErrorServer =>
      'The server encountered a problem. Please try again later.';

  @override
  String get scanErrorAi => 'AI analysis failed. Please try again later.';

  @override
  String get scanErrorGeneric => 'The label scan failed. Please try again.';

  @override
  String get shareScannedSakeToTimeline =>
      'Publish to the timeline after saving';

  @override
  String get communityImpressions => 'What people say about this sake';

  @override
  String communityImpressionCount(int count) {
    return '$count impressions';
  }

  @override
  String get recentPublicPosts => 'Recent public posts';

  @override
  String get sameBrandSakes => 'More from this brand';

  @override
  String get menuHistorySaveFailed =>
      'The analysis could not be saved to history. You can retry without losing the result.';

  @override
  String get menuRemovePlace => 'Remove drinking location';

  @override
  String get retryLoad => 'Retry';

  @override
  String get menuHistoryLoadFailed =>
      'The analysis history could not be loaded.';

  @override
  String get retryHistorySave => 'Retry saving history';

  @override
  String get menuHistoryPartial => 'Partially resolved';

  @override
  String get menuHistoryPending => 'Details pending';

  @override
  String get scanMethodProgressiveLens => 'Progressive Google Lens';

  @override
  String get scanLensPreviewNotice => 'Search result · checking the label';

  @override
  String get hideCaptureGuide => 'Hide guide';

  @override
  String get showCaptureGuide => 'Show guide';

  @override
  String get labelSearchMode => 'Label Scan';

  @override
  String get menuCaptureTitle => 'Capture the menu';

  @override
  String get menuCaptureDescription =>
      'Capture the whole menu so the sake names are readable.';

  @override
  String get menuCaptureTagline => 'Find your next sake\nfrom the menu';

  @override
  String get menuPhotoCaptureFailed =>
      'Could not take the photo. Please try again.';

  @override
  String get menuCameraFlash => 'Toggle light';

  @override
  String get menuCapturePhoto => 'Photograph a menu';

  @override
  String get menuChoosePhoto => 'Choose a photo';

  @override
  String get menuResumePhoto => 'Review selected photo';

  @override
  String get menuRecentAnalyses => 'Recent analyses';

  @override
  String get menuViewMore => 'View more';

  @override
  String menuDatedHistory(String date) {
    return 'Menu from $date';
  }

  @override
  String get menuConfirmPhoto => 'Review photo';

  @override
  String get menuZoomPhoto => 'Tap to enlarge';

  @override
  String get menuRetakePhoto => 'Retake';

  @override
  String get menuCropPhoto => 'Crop';

  @override
  String get menuAnalyzePhoto => 'Analyze this photo';

  @override
  String get menuPhotoCropped => 'Cropped';

  @override
  String get menuRestorePhoto => 'Restore original';

  @override
  String get menuCropHeading => 'Select the area to read';

  @override
  String get menuCropHint =>
      'Drag corners or edges to resize; drag inside to move';

  @override
  String get menuConfirmCrop => 'Use this area';

  @override
  String get menuOriginalPreserved => 'Your original photo is preserved';

  @override
  String get menuAnalyzingTitle => 'Analyzing';

  @override
  String get menuAnalyzingHeading => 'Reading your menu';

  @override
  String get menuAnalyzingDescription =>
      'Checking information about the sake found';

  @override
  String get menuStopAnalysis => 'Stop analysis';

  @override
  String get menuPhotoPreserved => 'Your photo will be kept';

  @override
  String get menuCropFailed =>
      'Could not crop. Your photo is kept. Please try again.';

  @override
  String get menuPhotoLoadFailed =>
      'Could not load the photo. Please choose it again.';

  @override
  String get sakeDetailAnalysisComplete => 'Analysis complete';

  @override
  String get sakeDetailRetry => 'Retry';

  @override
  String get sakeDetailCouldNotLoadDetailsForTheSuggested =>
      'Could not load details for the suggested sake';

  @override
  String get sakeDetailASakeIDIsRequiredToLoad =>
      'A sake ID is required to load details';

  @override
  String get sakeDetailSakeActions => 'Sake actions';

  @override
  String get sakeDetailSearchForThisNameInYourBrowser =>
      'Search for this name in your browser';

  @override
  String get sakeDetailEditTimelinePost => 'Edit timeline post';

  @override
  String get sakeDetailShareToTimeline => 'Share to timeline';

  @override
  String get sakeDetailChooseAnotherProductFromThisBrand =>
      'Choose another product from this brand';

  @override
  String get sakeDetailChangeTheProductLinkedToYourSaved =>
      'Change the product linked to your saved record';

  @override
  String get sakeDetailWrongSakeAnalyzeAgain => 'Wrong sake? Analyze again';

  @override
  String get sakeDetailAnalyzeTheSavedLabelImageAgain =>
      'Analyze the saved label image again';

  @override
  String get sakeDetailCouldNotOpenTheBrowser => 'Could not open the browser';

  @override
  String get sakeDetailCouldNotLoadProductsFromThisBrand =>
      'Could not load products from this brand. Please try again.';

  @override
  String get sakeDetailThereAreNoOtherRegisteredProductsFrom =>
      'There are no other registered products from this brand.';

  @override
  String get sakeDetailChooseAProductFromTheSameBrand =>
      'Choose a product from the same brand';

  @override
  String get sakeDetailYourPhotosPlacesRatingAndNotesWill =>
      'Your photos, places, rating and notes will move to the selected product.';

  @override
  String get sakeDetailCouldNotLoadMoreProductsFromThis =>
      'Could not load more products from this brand';

  @override
  String get sakeDetailCouldNotMoveYourRecordToThe =>
      'Could not move your record to the selected product.';

  @override
  String get sakeDetailYourPhotosPlacesRatingAndNotesWere =>
      'Your photos, places, rating and notes were moved to the selected product.';

  @override
  String get sakeDetailCouldNotChangeTheSelectedProduct =>
      'Could not change the selected product.';

  @override
  String get sakeDetailThereIsNoSavedImageToAnalyze =>
      'There is no saved image to analyze again.';

  @override
  String get sakeDetailYourPhotosPlacesRatingAndNotesWere2 =>
      'Your photos, places, rating and notes were moved to the new analysis result.';

  @override
  String get sakeDetailCouldNotStartAnalysisWithTheSaved =>
      'Could not start analysis with the saved image.';

  @override
  String get sakeDetailSavedImageNotFound => 'Saved image not found';

  @override
  String get sakeDetailCouldNotLoadTheImage => 'Could not load the image';

  @override
  String get sakeDetailCouldNotLoadProductDetails =>
      'Could not load product details.';

  @override
  String get sakeDetailSignInToReport => 'Sign in to report';

  @override
  String get sakeDetailPleaseSignInToPreventDuplicateReports =>
      'Please sign in to prevent duplicate reports of the same image.';

  @override
  String get sakeDetailDeleteThisImage => 'Delete this image';

  @override
  String get sakeDetailReportThisImage => 'Report this image';

  @override
  String get sakeDetailReportThisImage2 => 'Report this image?';

  @override
  String get sakeDetailItWillBeRemovedFromProductDetails =>
      'It will be removed from product details and label reference images.';

  @override
  String get sakeDetailThisImageWillBeReportedToThe =>
      'This image will be reported to the moderators.';

  @override
  String get sakeDetailReport => 'Report';

  @override
  String get sakeDetailImageDeleted => 'Image deleted.';

  @override
  String get sakeDetailImageReported => 'Image reported.';

  @override
  String get sakeDetailCouldNotCompleteThisAction =>
      'Could not complete this action.';

  @override
  String get sakeDetailSignInToRate => 'Sign in to rate';

  @override
  String get sakeDetailYourReviewWillBePublicWithYour =>
      'Your review will be public with your display name and icon.';

  @override
  String get sakeDetailPublicReviewDeleted => 'Public review deleted.';

  @override
  String get sakeDetailYourReviewHasBeenPublished =>
      'Your review has been published.';

  @override
  String get sakeDetailCouldNotSaveYourReview => 'Could not save your review.';

  @override
  String get sakeDetailPleaseSignInToPreventDuplicateReports2 =>
      'Please sign in to prevent duplicate reports of the same review.';

  @override
  String get sakeDetailReportThisReview => 'Report this review?';

  @override
  String get sakeDetailThisPostWillBeReportedToThe =>
      'This post will be reported to the moderators.';

  @override
  String get sakeDetailReviewReported => 'Review reported.';

  @override
  String get sakeDetailCouldNotReportTheReview =>
      'Could not report the review.';

  @override
  String get sakeDetailSaveThisSakeToRecordWhereYou =>
      'Save this sake to record where you drank or bought it.';

  @override
  String get sakeDetailCouldNotAddThePlaceToThe =>
      'Could not add the place to the map.';

  @override
  String get sakeDetailPlaceAddedToTheMap => 'Place added to the map.';

  @override
  String get sakeDetailSignInToShare => 'Sign in to share';

  @override
  String get sakeDetailSignInToPreviewYourPublicPost =>
      'Sign in to preview your public post and share it to the timeline.';

  @override
  String get sakeDetailCouldNotSyncTheSavedRecordNeeded =>
      'Could not sync the saved record needed for sharing.';

  @override
  String get sakeDetailCouldNotUpdateTheTimelineVisibility =>
      'Could not update the timeline visibility.';

  @override
  String get sakeDetailYourTimelinePostIsNoLongerPublic =>
      'Your timeline post is no longer public.';

  @override
  String get sakeDetailTimelinePostUpdated => 'Timeline post updated.';

  @override
  String get sakeDetailPostedToTheTimeline => 'Posted to the timeline.';

  @override
  String get sakeDetailChooseWhereYouDrankOrBoughtIt =>
      'Choose where you drank or bought it';

  @override
  String get sakeDetailReviewAnswersAndSave => 'Review answers and save';

  @override
  String get sakeDetailLater => 'Later';

  @override
  String get sakeDetailChooseAnotherCandidate => 'Choose another candidate';

  @override
  String get sakeDetailRateThisSake => 'Rate this sake!';

  @override
  String get sakeDetailReportImage => 'Report image';

  @override
  String get sakeDetailLoadingProductDetails => 'Loading product details';

  @override
  String get sakeDetailAnalyzingTheTasteProfile =>
      'Analyzing the taste profile';

  @override
  String get sakeDetailRiceVariety => 'Rice variety';

  @override
  String get sakeDetailRicePolishingRatio => 'Rice polishing ratio';

  @override
  String get sakeDetailAlcoholContent => 'Alcohol content';

  @override
  String get sakeDetailAcidity => 'Acidity';

  @override
  String get sakeDetailAminoAcidLevel => 'Amino acid level';

  @override
  String get sakeDetailPasteurization => 'Pasteurization';

  @override
  String get sakeDetailAvailability => 'Availability';

  @override
  String get sakeDetailReleaseSeason => 'Release season';

  @override
  String get sakeDetailSweetness => 'Sweetness';

  @override
  String get sakeDetailBody => 'Body';

  @override
  String get sakeDetailCorrectSakeInformation => 'Correct sake information';

  @override
  String get sakeDetailYourTasteMatch => 'Your taste match';

  @override
  String get sakeDetailTasteProfile => 'Taste profile';

  @override
  String get sakeDetailAIEstimate => 'AI estimate';

  @override
  String get sakeDetailOfficialInformation => 'Official information';

  @override
  String get sakeDetailReferenceInformation => 'Reference information';

  @override
  String get sakeDetailAboutThisSake => 'About this sake';

  @override
  String get sakeDetailCommunityReviews => 'Community reviews';

  @override
  String get sakeDetailTryTheseFoodPairings => 'Try these food pairings';

  @override
  String get sakeDetailAFewDishesSelectedForThisTaste =>
      'A few dishes selected for this taste profile.';

  @override
  String get sakeDetailSpecifications => 'Specifications';

  @override
  String get sakeDetailRecommendedServingTemperature =>
      'Recommended serving temperature';

  @override
  String get sakeDetailBottleSizesAndReferencePrices =>
      'Bottle sizes and reference prices';

  @override
  String get sakeDetailBottleSizeUnavailable => 'Bottle size unavailable';

  @override
  String get sakeDetailPricesAreForReferenceAndReflectThe =>
      'Prices are for reference and reflect the information at registration.';

  @override
  String get sakeDetailBrandAndBrewery => 'Brand and brewery';

  @override
  String get sakeDetailOfficialBreweryWebsite => 'Official brewery website';

  @override
  String get sakeDetailViewTheSourceOfThisProductInformation =>
      'View the source of this product information';

  @override
  String get sakeDetailViewThisProductOnYahooShopping =>
      'View this product on Yahoo! Shopping';

  @override
  String get sakeDetailWebServicesByYahooJAPAN =>
      'Web services by Yahoo! JAPAN';

  @override
  String get sakeDetailAsAnAmazonAssociateSAKEPEDIAEarnsFrom =>
      'As an Amazon Associate, SAKE MIKKE earns from qualifying purchases.';

  @override
  String get sakeDetailFindNearbyPlacesServingThisSake =>
      'Find nearby places serving this sake';

  @override
  String get sakeDetailCouldNotUpdateYourSavedStatusPlease =>
      'Could not update your saved status. Please try again.';

  @override
  String get sakeDetailPreviewYourPublicPost => 'Preview your public post';

  @override
  String get sakeDetailNameNotSet => 'Name not set';

  @override
  String get sakeDetailYourFrontLabelImageWillBePublic =>
      'Your front label image will be public';

  @override
  String get sakeDetailPublicCommentOptional => 'Public comment (optional)';

  @override
  String get sakeDetailWhatWouldYouLikeToShare =>
      'What would you like to share?';

  @override
  String get sakeDetailYourTastingNotesPersonalTagsDrinkingOr =>
      'Your tasting notes, personal tags, drinking or purchase locations and back label images will not be public.\nRating this sake is a separate public feature.';

  @override
  String get sakeDetailUpdatePost => 'Update post';

  @override
  String get sakeDetailPostToTimeline => 'Post to timeline';

  @override
  String get sakeDetailMakePrivate => 'Make private';

  @override
  String get sakeDetailSaveThisSake => 'Save this sake';

  @override
  String get sakeDetailYourRecord => 'Your record';

  @override
  String get sakeDetailEdit => 'Edit';

  @override
  String get sakeDetailNoDrinkingOrPurchasePlaceRecorded =>
      'No drinking or purchase place recorded';

  @override
  String get sakeDetailEditYourRecord => 'Edit your record';

  @override
  String get sakeDetailRecordSaved => 'Record saved.';

  @override
  String get sakeDetailSignInToSeeHowWellThis =>
      'Sign in to see how well this sake matches your taste!';

  @override
  String get sakeDetailCompareYourPreferencesWithThisSakeTo =>
      'Compare your preferences with this sake to see your match.';

  @override
  String get sakeDetailRecordNotFound => 'Record not found.';

  @override
  String get sakeDetailCouldNotSyncYourSavedSakeTo =>
      'Could not sync your saved sake to the server.';

  @override
  String get sakeDetailCouldNotSaveCheckYourConnectionAnd =>
      'Could not save. Check your connection and try again.';

  @override
  String get sakeDetailYouCanAddUpToThreePhotos =>
      'You can add up to three photos.';

  @override
  String get sakeDetailTakeAPhoto => 'Take a photo';

  @override
  String get sakeDetailChooseFromPhotoLibrary => 'Choose from photo library';

  @override
  String get sakeDetailCouldNotDeleteThePhoto => 'Could not delete the photo.';

  @override
  String get sakeDetailPhotoDeleted => 'Photo deleted.';

  @override
  String get sakeDetailCouldNotDeleteThePhotoPleaseTry =>
      'Could not delete the photo. Please try again.';

  @override
  String get sakeDetailSaveThisSakeFirst => 'Save this sake first.';

  @override
  String get sakeDetailCouldNotAddThePhoto => 'Could not add the photo.';

  @override
  String get sakeDetailPhotoAdded => 'Photo added.';

  @override
  String get sakeDetailCouldNotAddThePhotoPleaseTry =>
      'Could not add the photo. Please try again.';

  @override
  String get sakeDetailChooseByCurrentLocationOrPlaceName =>
      'Choose by current location or place name';

  @override
  String get sakeDetailTags => 'Tags';

  @override
  String get sakeDetailKeepAMemory => 'Keep a memory';

  @override
  String get sakeDetailTastingNotes => 'Tasting notes';

  @override
  String get sakeDetailRecordTheAromaFlavorAndFoodPairings =>
      'Record the aroma, flavor and food pairings';

  @override
  String get sakeDetailSaving => 'Saving…';

  @override
  String get sakeDetailSaveRecord => 'Save record';

  @override
  String get sakeDetailDeleteThisPhoto => 'Delete this photo?';

  @override
  String get sakeDetailThisActionCannotBeUndone =>
      'This action cannot be undone.';

  @override
  String get sakeDetailNoReviewsYet => 'No reviews yet';

  @override
  String get sakeDetailRateThisSake2 => 'Rate this sake';

  @override
  String get sakeDetailEditYourReview => 'Edit your review';

  @override
  String get sakeDetailReportThisReview2 => 'Report this review';

  @override
  String get sakeDetailYourRatingTasteScoresAndCommentWill =>
      'Your rating, taste scores and comment will be public with your display name and icon.';

  @override
  String get sakeDetailPublicTastingCommentOptional =>
      'Public tasting comment (optional)';

  @override
  String get sakeDetailSaveAndPublish => 'Save and publish';

  @override
  String get sakeDetailDeletePublicReview => 'Delete public review';

  @override
  String get sakeDetailBuyThisSake => 'Buy this sake';

  @override
  String get sakeDetailAdsAndReferencePrices => 'Ads and reference prices';

  @override
  String get sakeDetailRakuten => 'Rakuten';

  @override
  String get sakeDetailCouldNotOpenTheLink => 'Could not open the link.';

  @override
  String get sakeDetailSashimiAndGrilledWhiteFish =>
      'Sashimi and grilled white fish';

  @override
  String get sakeDetailACleanFinishComplementsTheDelicateFlavor =>
      'A clean finish complements the delicate flavor of fish.';

  @override
  String get sakeDetailSaltGrilledChickenSkewers =>
      'Salt-grilled chicken skewers';

  @override
  String get sakeDetailTheSavoryGrilledFlavorPairsWithA =>
      'The savory grilled flavor pairs with a light, clean finish.';

  @override
  String get sakeDetailSimmeredFishAndDaikon => 'Simmered fish and daikon';

  @override
  String get sakeDetailRichUmamiComplementsTheDashiBasedSeasoning =>
      'Rich umami complements the dashi-based seasoning.';

  @override
  String get sakeDetailMushroomRice => 'Mushroom rice';

  @override
  String get sakeDetailEnjoyRiceDerivedBodyAlongsideEarthyMushroom =>
      'Enjoy rice-derived body alongside earthy mushroom aromas.';

  @override
  String get sakeDetailProsciuttoAndCreamCheese =>
      'Prosciutto and cream cheese';

  @override
  String get sakeDetailAromaticSakePairsWithGentleSaltinessAnd =>
      'Aromatic sake pairs with gentle saltiness and creamy richness.';

  @override
  String get sakeDetailTeriyakiChicken => 'Teriyaki chicken';

  @override
  String get sakeDetailTheSweetSavorySauceComplementsASoft =>
      'The sweet-savory sauce complements a soft, lingering finish.';

  @override
  String get sakeDetailUnpasteurized => 'Unpasteurized';

  @override
  String get sakeDetailTempura => 'Tempura';

  @override
  String get sakeDetailRefreshingAcidityBalancesTheRichnessOfFried =>
      'Refreshing acidity balances the richness of fried food.';

  @override
  String get sakeDetailGrilledFishAndSeasonalSideDishes =>
      'Grilled fish and seasonal side dishes';

  @override
  String get sakeDetailGentleFlavorsPairWellWithGrilledFish =>
      'Gentle flavors pair well with grilled fish and dashi-based sides.';

  @override
  String get sakeDetailPriceUnavailable => 'Price unavailable';

  @override
  String get sakeDetailTaxIncluded => ' (tax included)';

  @override
  String get sakeDetailExcludingTax => ' (excluding tax)';

  @override
  String get sakeDetailSakeNameCopied => 'Sake name copied';

  @override
  String get sakeDetailTranslatingProductInformationIntoEnglish =>
      'Translating product information into English';

  @override
  String get sakeDetailEnglishTranslationIsUnavailablePleaseReloadTo =>
      'English translation is unavailable. Please reload to try again.';

  @override
  String get sakeDetailNotesAdded => 'Notes added';

  @override
  String get sakeDetailNoNotes => 'No notes';

  @override
  String get sakeDetailRich => 'Rich';

  @override
  String get sakeDetailJunmai => 'Junmai';

  @override
  String get sakeDetailJunmaiGinjo => 'Junmai Ginjo';

  @override
  String get sakeDetailJunmaiDaiginjo => 'Junmai Daiginjo';

  @override
  String get sakeDetailTokubetsuJunmai => 'Tokubetsu Junmai';

  @override
  String get sakeDetailDaiginjo => 'Daiginjo';

  @override
  String get sakeDetailGinjo => 'Ginjo';

  @override
  String get sakeDetailHonjozo => 'Honjozo';

  @override
  String get sakeDetailTokubetsuHonjozo => 'Tokubetsu Honjozo';

  @override
  String get sakeDetailFutsushu => 'Futsushu';

  @override
  String get sakeDetailJunmaiGinjo2 => 'Junmai Ginjo';

  @override
  String get sakeDetailJunmaiDaiginjo2 => 'Junmai Daiginjo';

  @override
  String get sakeDetailTokubetsuJunmai2 => 'Tokubetsu Junmai';

  @override
  String get sakeDetailDaiginjo2 => 'Daiginjo';

  @override
  String get sakeDetailGinjo2 => 'Ginjo';

  @override
  String get sakeDetailHonjozo2 => 'Honjozo';

  @override
  String get sakeDetailTokubetsuHonjozo2 => 'Tokubetsu Honjozo';

  @override
  String get sakeDetailUnpasteurized2 => 'Unpasteurized';

  @override
  String get sakeDetailUnpasteurizedUndiluted => 'Unpasteurized, undiluted';

  @override
  String get sakeDetailUndiluted => 'Undiluted';

  @override
  String get sakeDetailUnfiltered => 'Unfiltered';

  @override
  String get sakeDetailStoredUnpasteurized => 'Stored unpasteurized';

  @override
  String get sakeDetailPasteurizedBeforeStorage => 'Pasteurized before storage';

  @override
  String get sakeDetailHiyaoroshi => 'Hiyaoroshi';

  @override
  String get sakeDetailAkiagari => 'Akiagari';

  @override
  String get sakeDetailSparkling => 'Sparkling';

  @override
  String get sakeDetailChilled => 'Chilled';

  @override
  String get sakeDetailRoomTemperature => 'Room temperature';

  @override
  String get sakeDetailWarm => 'Warm';

  @override
  String get sakeDetailHot => 'Hot';

  @override
  String get sakeDetailYearRound => 'Year-round';

  @override
  String get sakeDetailSeasonal => 'Seasonal';

  @override
  String get sakeDetailSpring => 'Spring';

  @override
  String get sakeDetailSummer => 'Summer';

  @override
  String get sakeDetailAutumn => 'Autumn';

  @override
  String get sakeDetailWinter => 'Winter';

  @override
  String sakeDetailPublicName(String name) {
    return 'Public name: $name';
  }

  @override
  String sakeDetailPhotoSummary(int count, String notes) {
    return '$count photos · $notes';
  }

  @override
  String sakeDetailRatingSummary(String rating, int count) {
    return 'Community rating $rating, $count reviews';
  }

  @override
  String sakeDetailReviewCount(int count) {
    return '$count reviews';
  }

  @override
  String sakeDetailVerifiedDate(String date) {
    return 'Verified $date';
  }

  @override
  String get sakeDetailOrangePurpleThisSake => 'Orange / purple: this sake';

  @override
  String get sakeDetailBlueYourPreferences => 'Blue: your preferences';

  @override
  String get sakeDetailMoreFromThisBrand => 'More from this brand';

  @override
  String get sakeDetailCouldNotLoadProductsRetry =>
      'Could not load products. Retry';

  @override
  String get sakeDetailThereAreNoOtherProductsFromThis =>
      'There are no other products from this brand yet.';

  @override
  String get sakeDetailNewestFirst => 'Newest first';

  @override
  String get sakeDetailOldestFirst => 'Oldest first';

  @override
  String get sakeDetailBestMatch => 'Best match';

  @override
  String get sakeDetailCouldNotLoadTasteMatchesRetry =>
      'Could not load taste matches. Retry';

  @override
  String get sakeDetailViewDetails => 'View details';

  @override
  String get sakeDetailYouCanChooseAnotherCandidate =>
      'You can choose another candidate';

  @override
  String get sakeDetailSelected => 'Selected';

  @override
  String get sakeDetailChooseThisProduct => 'Choose this product';

  @override
  String get sakeDetailSearchAndSelectByName => 'Search and select by name';

  @override
  String get sakeDetailAiFoundMoreCandidates => 'AI found more candidates';

  @override
  String get sakeDetailThisInformationIsNotEnoughToIdentify =>
      'This information is not enough to identify the product.';

  @override
  String get sakeDetailReviewTheNewlyFoundSake => 'Review the newly found sake';

  @override
  String get sakeDetailTakeALabelPhotoToConfirm =>
      'Take a label photo to confirm';

  @override
  String get sakeDetailSakeSummary => 'Sake summary';

  @override
  String get sakeDetailSampleFictionalProduct => 'Sample (fictional product)';

  @override
  String get sakeDetailAiEstimateForReference => 'AI estimate · for reference';

  @override
  String get sakeDetailSetYourPreferencesToSeeYourTaste =>
      'Set your preferences to see your taste match.';

  @override
  String get sakeDetailSakeCharacteristics => 'Sake characteristics';

  @override
  String get sakeDetailCouldNotLoadMoreInformationReferTo =>
      'Could not load more information. Refer to the scanned description.';

  @override
  String get sakeDetailScannedDescription => 'Scanned description';

  @override
  String sakeDetailSortBy(String order) {
    return 'Sort: $order';
  }

  @override
  String get sakeDetailAroma => 'Aroma';

  @override
  String get sakeDetailUmamiAndBody => 'Umami and body';

  @override
  String get sakeDetailLight => 'Light';

  @override
  String get sakeDetailBalanced => 'Balanced';

  @override
  String get fixedUseTheSelectedSakeForThisMenuItem =>
      'Use the selected sake for this menu item.';

  @override
  String get fixedSearchByBrandOrProductName =>
      'Search by brand or product name';

  @override
  String get fixedSearchFailedPleaseTryAgain =>
      'Search failed. Please try again.';

  @override
  String get fixedSelect => 'Select';

  @override
  String get fixedOtherOptionsFromThisBrand => 'Other options from this brand';

  @override
  String get fixedCouldNotLoadRetry => 'Could not load. Retry';

  @override
  String get fixedDiscoverSakeByRegionAndFlavor =>
      'Discover sake by region and flavor.';

  @override
  String get fixedNoSakeMatchedYourFiltersTryBroadeningYourSearch =>
      'No sake matched your filters. Try broadening your search.';

  @override
  String get fixedYourTasteBasedOnYourPicks =>
      'Your taste, based on your picks';

  @override
  String get fixedYourSignInStatusHasChanged =>
      'Your sign-in status has changed.';

  @override
  String get fixedDiscardYourChanges => 'Discard your changes?';

  @override
  String get fixedKeepEditing => 'Keep editing';

  @override
  String get fixedDiscard => 'Discard';

  @override
  String get fixedEditPicks => 'Edit picks';

  @override
  String get fixedMySevenPicks => 'My seven picks';

  @override
  String get fixedReloadPicks => 'Reload picks';

  @override
  String get fixedAnalyzeTasteFromPicks => 'Analyze taste from picks';

  @override
  String get fixedYourPublicComment => 'Your public comment';

  @override
  String get fixedConfirm => 'Confirm';

  @override
  String get fixedChooseFromSavedSake => 'Choose from saved sake';

  @override
  String get fixedFilterSavedSake => 'Filter saved sake';

  @override
  String get fixedSearchAndChooseAProduct => 'Search and choose a product';

  @override
  String get fixedSelected => 'Selected';

  @override
  String get fixedSearchAllSake => 'Search all sake';

  @override
  String get fixedReload => 'Reload';

  @override
  String get fixedEveryoneSSevenPicks => 'Everyone\'s seven picks';

  @override
  String get fixedAddYourPicks => 'Add your picks';

  @override
  String get fixedLoadMore => 'Load more';

  @override
  String get fixedCommunityPicks => 'Community picks';

  @override
  String get fixedSevenFavorites => 'Seven favorites';

  @override
  String get fixedTastePreferences => 'Taste preferences';

  @override
  String get fixedThisSakeIsCurrentlyPrivate =>
      'This sake is currently private';

  @override
  String get fixedFavoritePlaces => 'Favorite places';

  @override
  String get fixedSuggestionDismissedYourRecordIsStillSaved =>
      'Suggestion dismissed. Your record is still saved.';

  @override
  String get fixedAddAPlace => 'Add a place';

  @override
  String get fixedPinTheSakeYouEnjoyedOrMenusYouFound =>
      'Pin the sake you enjoyed or menus you found to your map.';

  @override
  String get fixedEnlargePhoto => 'Enlarge photo';

  @override
  String get fixedAddAPlaceLabel => 'Add a place';

  @override
  String get fixedIDonTRemember => 'I don\'t remember';

  @override
  String get fixedViewMapWithoutLocationAccess =>
      'View map without location access';

  @override
  String get fixedSakeMap => 'Sake map';

  @override
  String get fixedFilterPlacesBySakeName => 'Filter places by sake name';

  @override
  String get fixedGoToMyLocation => 'Go to my location';

  @override
  String get fixedOpenInMaps => 'Open in Maps';

  @override
  String get fixedViewOnTheSakeMap => 'View on the sake map';

  @override
  String get fixedGoogleMaps => 'Google Maps';

  @override
  String get fixedSkip => 'Skip';

  @override
  String get fixedRemovePlace => 'Remove place';

  @override
  String get fixedWhichSakeIsIt => 'Which sake is it?';

  @override
  String get fixedNoneOfThese => 'None of these';

  @override
  String get fixedViewSakeDetails => 'View sake details';

  @override
  String get fixedPrivacyPolicy => 'Privacy policy';

  @override
  String get fixedContactUs => 'Contact us';

  @override
  String get fixedDeleteThisRecord => 'Delete this record?';

  @override
  String get fixedThisDeletesTheSavedSakeAndItsPhotosPlaces =>
      'This deletes the saved sake and its photos, places, and notes. This cannot be undone.';

  @override
  String get fixedReloadPhoto => 'Reload photo';

  @override
  String get fixedTo => 'to';

  @override
  String get fixedMySevenPicksLabel => 'My seven picks';

  @override
  String get fixedShareYourSevenFavoriteSakeWithEveryone =>
      'Share your seven favorite sake with everyone!';

  @override
  String get fixedAddYourPicksLabel => 'Add your picks';

  @override
  String get fixedBlockedUsers => 'Blocked users';

  @override
  String get fixedYouHavenTBlockedAnyone => 'You haven\'t blocked anyone.';

  @override
  String get fixedCouldNotLoadTheMapRetry => 'Could not load the map. Retry';

  @override
  String get fixedOpenYourFullMap => 'Open your full map';

  @override
  String get fixedOpenFullMap => 'Open full map';

  @override
  String get fixedYourPreferencesArenTSetYet =>
      'Your preferences aren\'t set yet';

  @override
  String get fixedChooseSweetDryOrOtherTastesToSeeYour =>
      'Choose sweet, dry, or other tastes to see your match scores.';

  @override
  String get fixedSetPreferences => 'Set preferences';

  @override
  String get fixedCouldNotLoadMatchScoresPleaseTryAgain =>
      'Could not load match scores. Please try again.';

  @override
  String get fixedContactAndReporting => 'Contact and reporting';

  @override
  String get fixedNoneOfTheseAddAsRead => 'None of these — add as read';

  @override
  String get fixedChooseYourSake => 'Choose your sake';

  @override
  String get fixedHowItWorks => 'How it works';

  @override
  String get fixedComparisonCart => 'Comparison cart';

  @override
  String get fixedTapForDetails => 'Tap for details';

  @override
  String get fixedRemove => 'Remove';

  @override
  String get fixedSakeActions => 'Sake actions';

  @override
  String get fixedRemoveFromCart => 'Remove from cart';

  @override
  String get fixedTasteProfileUnavailable => 'Taste profile unavailable';

  @override
  String get fixedChooseAMoodToSeeMatchScores =>
      'Choose a mood to see match scores';

  @override
  String get fixedScanToAdd => 'Scan to add';

  @override
  String get fixedAddFromPhotos => 'Add from photos';

  @override
  String get fixedWhatKindOfSakeAreYouLookingFor =>
      'What kind of sake are you looking for?';

  @override
  String get fixedChooseOneFewer => 'Choose one fewer';

  @override
  String get fixedChooseOneMore => 'Choose one more';

  @override
  String get fixedIncludeLimitedEditions => 'Include limited editions';

  @override
  String get fixedSeeRecommendations => 'See recommendations';

  @override
  String get fixedForMoreResultsUseAIAnalysisInTheTop =>
      'For more results, use AI analysis in the top right.';

  @override
  String get fixedThatSNotSake => 'That\'s not sake!';

  @override
  String get fixedPleasePhotographASakeLabel =>
      'Please photograph a sake label.';

  @override
  String get fixedAFaceWasDetected => 'A face was detected';

  @override
  String get fixedPleaseRetakeThePhotoWithoutAnyFaces =>
      'Please retake the photo without any faces.';

  @override
  String get fixedSearchAgainWithThisPhoto => 'Search again with this photo';

  @override
  String get fixedSearchByName => 'Search by name';

  @override
  String get fixedYouCanAddOrEditPlacesNotesAndTaste =>
      'You can add or edit places, notes, and taste details later.';

  @override
  String get fixedNotes => 'Notes';

  @override
  String get fixedSignInToScanLabels => 'Sign in to scan labels';

  @override
  String get fixedPleaseSignInToConsentToImageUseAnd =>
      'Please sign in to consent to image use and manage photos and reviews.';

  @override
  String get fixedHowYourPhotosAreUsed => 'How your photos are used';

  @override
  String get fixedLabelPhotosCapturedWithThisFeatureWillBeUsed =>
      'Label photos captured with this feature will be used for:';

  @override
  String get fixedDisplayToOtherUsersOnThisSakeSDetail =>
      '• Display to other users on this sake\'s detail page';

  @override
  String get fixedTrainingAndImprovingAILabelMatching =>
      '• Training and improving AI label matching';

  @override
  String get fixedPhotographOnlyTheBottleLabelAvoidFacesNamesAddresses =>
      'Photograph only the bottle label. Avoid faces, names, addresses, receipts, and other personal information. You can delete your images from the sake detail page after posting. However, results already used for AI training or improvements cannot be reversed.';

  @override
  String get fixedAgreeAndScanALabel => 'Agree and scan a label';

  @override
  String get fixedAgreeAndContinue => 'Agree and continue';

  @override
  String get fixedOurAppHasANewName => 'Our app has a new name!';

  @override
  String get fixedRemoveFromTheTimeline => 'Remove from the timeline?';

  @override
  String get fixedYourSavedSakePhotosAndNotesWillRemainPosts =>
      'Your saved sake, photos, and notes will remain. Posts already shared to X will not be deleted.';

  @override
  String get fixedRemovedFromTheTimeline => 'Removed from the timeline.';

  @override
  String get fixedCouldNotDeletePleaseTryAgain =>
      'Could not delete. Please try again.';

  @override
  String get fixedBlockThisUser => 'Block this user?';

  @override
  String get fixedYouWonTSeeThisUserSPostsYou =>
      'You won\'t see this user\'s posts. You can unblock them in My Page settings.';

  @override
  String get fixedBlock => 'Block';

  @override
  String get fixedUserBlocked => 'User blocked.';

  @override
  String get fixedCouldNotBlockThisUserPleaseTryAgain =>
      'Could not block this user. Please try again.';

  @override
  String get fixedRemoveFromTimeline => 'Remove from timeline';

  @override
  String get fixedReportPost => 'Report post';

  @override
  String get fixedBlockUser => 'Block user';

  @override
  String get fixedUnderMaintenance => 'Under maintenance';

  @override
  String get fixedNoPlacesOrNotesRecordedYet =>
      'No places or notes recorded yet.';

  @override
  String get fixedYouVeRefreshedThisMonthSRecommendationsTryAgain =>
      'You\'ve refreshed this month\'s recommendations. Try again next month.';

  @override
  String get fixedSetYourTastePreferencesFirst =>
      'Set your taste preferences first.';

  @override
  String get fixedCouldNotRefreshRecommendations =>
      'Could not refresh recommendations.';

  @override
  String get fixedSakeYouMightLike => 'Sake you might like';

  @override
  String get fixedHelp => 'Help';

  @override
  String get fixedReplayTutorial => 'Replay tutorial';

  @override
  String get fixedCouldNotSavePreferencesPleaseTryAgain =>
      'Could not save preferences. Please try again.';

  @override
  String get fixedCouldNotRemoveSavedSakePleaseTryAgain =>
      'Could not remove saved sake. Please try again.';

  @override
  String get fixedSortSavedSake => 'Sort saved sake';

  @override
  String get fixedNewestFirst => 'Newest first';

  @override
  String get fixedSetYourTastePreferencesToSeeRecommendationsYouCan =>
      'Set your taste preferences to see recommendations. You can refresh them once a month.';

  @override
  String get fixedAnalyzingYourTasteFromYourPicks =>
      'Analyzing your taste from your picks…';

  @override
  String get fixedSaveAsMyPreferences => 'Save as my preferences';

  @override
  String get fixedSaving => 'Saving…';

  @override
  String get fixedNoRecordsYet => 'No records yet';

  @override
  String get fixedAddNotesPlacesOrTasteDetailsToRevisitThem =>
      'Add notes, places, or taste details to revisit them here.';

  @override
  String get fixedFavoritePlacesLabel => 'Favorite places';

  @override
  String get fixedNoFavoritePlacesYet => 'No favorite places yet.';

  @override
  String get fixedSelectAPlaceOnTheMapAndTapThe =>
      'Select a place on the map and tap the star to save it here.';

  @override
  String get fixedAddAPlaceToASakeRecordToSee =>
      'Add a place to a sake record to see pins here.';

  @override
  String get fixedSevenPicksFromPeopleWithSimilarTastes =>
      'Seven picks from people with similar tastes';

  @override
  String get fixedClosestTaste => 'Closest taste';

  @override
  String get fixedSignatureThree => 'Signature three';

  @override
  String get fixedFourFavorites => 'Four favorites';

  @override
  String get fixedFromFourFavorites => 'From four favorites';

  @override
  String get fixedPublish => 'Publish';

  @override
  String get fixedMakePrivate => 'Make private';

  @override
  String get fixedEditComment => 'Edit comment';

  @override
  String get fixedReorderOrSwapSlots => 'Reorder or swap slots';

  @override
  String get fixedChooseAnotherSake => 'Choose another sake';

  @override
  String get fixedRemoveFromThisSlot => 'Remove from this slot';

  @override
  String get fixedChooseASlotToSwap => 'Choose a slot to swap';

  @override
  String get fixedChooseYourFavoriteSake => 'Choose your favorite sake';

  @override
  String get fixedNoPublicPicksYet => 'No public picks yet.';

  @override
  String get fixedNoPicksAvailableForTasteComparisonYet =>
      'No picks available for taste comparison yet.';

  @override
  String get fixedUnnamedSake => 'Unnamed sake';

  @override
  String get fixedNoSavedSakeYet => 'No saved sake yet.';

  @override
  String get fixedNoMatchingSavedSake => 'No matching saved sake.';

  @override
  String get fixedYourSelectedSakeCommentAndTastePreferencesYourMy =>
      'Your selected sake, comment, and taste preferences (your My Page chart) will be public.';

  @override
  String get fixedAddYourPicksLabelLabel => 'Add your picks';

  @override
  String get fixedSAKEPEDIAIsNowSAKEMIKKEAllYourRecordsAre =>
      'SAKEPEDIA is now SAKE MIKKE. All your records are still here. Thank you for being part of our journey.';

  @override
  String get fixedNoOtherProductsFromThisBrandYet =>
      'No other products from this brand yet.';

  @override
  String get fixedPleaseSignInAgain => 'Please sign in again.';

  @override
  String get fixedCouldNotLoadYourRecordsPleaseTryAgain =>
      'Could not load your records. Please try again.';

  @override
  String get fixedCouldNotSavePleaseTryAgain =>
      'Could not save. Please try again.';

  @override
  String get fixedChooseAPlaceThatCanBeShownOnThe =>
      'Choose a place that can be shown on the map.';

  @override
  String get fixedSavedOnThisDeviceYouCanRetrySyncingFrom =>
      'Saved on this device. You can retry syncing from your records.';

  @override
  String get fixedNoRecordsAvailableToAddAPlaceTo =>
      'No records available to add a place to.';

  @override
  String get fixedCouldNotLoadThePhoto => 'Could not load the photo';

  @override
  String get fixedAllPlaces => 'All places';

  @override
  String get fixedMyPlaces => 'My places';

  @override
  String get fixedCouldNotOpenTheMapPleaseTryAgain =>
      'Could not open the map. Please try again.';

  @override
  String get fixedCouldNotLoadTheImage => 'Could not load the image.';

  @override
  String get fixedMenu => 'Menu';

  @override
  String get fixedLoadingTasteProfile => 'Loading taste profile';

  @override
  String get fixedCouldNotLoadSakeDetailsPleaseTryAgainLater =>
      'Could not load sake details. Please try again later.';

  @override
  String get fixedCouldNotRemoveThisItemPleaseTryAgain =>
      'Could not remove this item. Please try again.';

  @override
  String get fixedYourMap => 'Your map';

  @override
  String get fixedWhichSakeWouldYouLikeToAdd =>
      'Which sake would you like to add?';

  @override
  String get fixedWhichSakeIsItLabel => 'Which sake is it?';

  @override
  String get fixedChooseYourSakeDemo => 'Choose your sake · Demo';

  @override
  String get fixedScanShelfCardsOrMenusOneAtATime =>
      'Scan shelf cards or menus one at a time';

  @override
  String get fixedCollectAndCompareSakeYouLike =>
      'Collect and compare sake you like';

  @override
  String get fixedChooseYourMoodAndQuantityForRecommendations =>
      'Choose your mood and quantity for recommendations';

  @override
  String get fixedScansCountTowardYourMenuAnalysisAllowanceTheCart =>
      'Scans count toward your menu analysis allowance. The cart holds up to 20 sake. Photos are not saved in the cart.';

  @override
  String get fixedAIDescriptionsTasteProfilesAndMatchScoresAreEstimates =>
      'AI descriptions, taste profiles, and match scores are estimates for reference. Limited-edition status is based on descriptions and does not guarantee rarity. Sample products are fictional.';

  @override
  String get fixedYourAccountHasChangedPleaseReopenThisScreen =>
      'Your account has changed. Please reopen this screen.';

  @override
  String get fixedSakeToTry => 'Sake to try';

  @override
  String get fixedRecommendationsForNow => 'Recommendations for now';

  @override
  String get fixedHowManyWouldYouLike => 'How many would you like?';

  @override
  String get fixedChooseTheMoodYouReIn => 'Choose the mood you\'re in';

  @override
  String get fixedRecentlyViewedSake => 'Recently viewed sake';

  @override
  String get fixedSakeSuggestions => 'Sake suggestions';

  @override
  String get fixedCanTFindItTryAIAnalysisInThe =>
      'Can\'t find it? Try AI analysis in the top right!';

  @override
  String get fixedCouldNotSaveToPhotosAllowPhotoAdditionsIn =>
      'Could not save to Photos. Allow photo additions in device settings. Analysis will continue.';

  @override
  String get fixedNoProductImage => 'No product image';

  @override
  String get fixedNoImage => 'No image';

  @override
  String get fixedYouCanNoteThePlaceWhileYouWait =>
      'You can note the place while you wait.';

  @override
  String get fixedCouldNotLoadThePhotoUsageTerms =>
      'Could not load the photo usage terms.';

  @override
  String get fixedCouldNotSaveYourConsentPleaseTryAgain =>
      'Could not save your consent. Please try again.';

  @override
  String get fixedYourAccountHasChangedPleaseReopenTheScanner =>
      'Your account has changed. Please reopen the scanner.';

  @override
  String get fixedCheckingYourSavedSake => 'Checking your saved sake…';

  @override
  String get fixedNoScannedSakeYet => 'No scanned sake yet';

  @override
  String get fixedYourRecord => 'Your record';

  @override
  String get fixedUnpublish => 'Unpublish';

  @override
  String get fixedEmptySlot => 'Empty slot';

  @override
  String get fixedCurrentlyPrivate => 'Currently private';

  @override
  String get fixedYouVeAlreadySelectedThisSake =>
      'You\'ve already selected this sake.';

  @override
  String get fixedYourPicksAreNowPrivate => 'Your picks are now private.';

  @override
  String get fixedYourPicksHaveBeenSaved => 'Your picks have been saved.';

  @override
  String get fixedYourTastePreferencesHaveBeenSaved =>
      'Your taste preferences have been saved.';

  @override
  String get fixedCouldNotSavePleaseTryAgainLabel =>
      'Could not save. Please try again.';

  @override
  String get fixedCouldNotAnalyzeYourTastePleaseTryAgainLater =>
      'Could not analyze your taste. Please try again later.';

  @override
  String get fixedRefreshing => 'Refreshing…';

  @override
  String get fixedRefreshPicks => 'Refresh picks';

  @override
  String get fixedSeeMore => 'See more';

  @override
  String get fixedSorryForTheInterruptionPleaseTryAgainLater =>
      'Sorry for the interruption. Please try again later.';

  @override
  String get fixedStartWithAnalyze => 'Start with Analyze';

  @override
  String get fixedSearchByNameOrFilters => 'Search by name or filters';

  @override
  String get fixedCollectStampsForSakeYouDiscover =>
      'Collect stamps for sake you discover';

  @override
  String get fixedTheCommunityMap => 'The community map';

  @override
  String get fixedFindSakeToSuitYourTaste => 'Find sake to suit your taste';

  @override
  String get fixedAJourneyThroughSake => 'A journey through sake';

  @override
  String get fixedUseScanALabelForBottlesOrScanA =>
      'Use “Scan a label” for a bottle or “Scan a menu” for a menu. “Batch scan” analyzes and posts up to 10 label photos from one place. This is a tutorial preview.';

  @override
  String get fixedUseTheHomeSearchBarToFindSakeBy =>
      'Use the home search bar to find sake by name or filters, then explore its details.';

  @override
  String get fixedCollectStampsFromSakeYouScanOrRecordBrowse =>
      'Collect stamps from sake you scan or record. Browse them nationwide or by prefecture.';

  @override
  String get fixedFindPlacesWithRecordedSakeOnTheMapSwitch =>
      'Find places with recorded sake on the map. Switch between All places and My places, or filter by sake name.';

  @override
  String get fixedViewSavedSakeFavoritesAndMenuHistoryTogetherAdd =>
      'View saved sake, favorites, and menu history together. Add tasting notes and places, or update your preferences.';

  @override
  String get fixedSetYourTastePreferencesInMyPageToPersonalize =>
      'Set your taste preferences in My Page to personalize recommendations and match scores.';

  @override
  String get fixedExploreTheSakeOthersHaveDiscoveredTapAPost =>
      'Explore the sake others have discovered. Tap a post for details or See more for the full timeline.';

  @override
  String get fixedPinchToZoomThenTapAPrefectureToBrowse =>
      'Pinch to zoom, then tap a prefecture to browse brands, products, and your records. Prefectures change color with your recorded product count, turning orange at 10 or more.';

  @override
  String get fixedMakeEverySakeAMemory => 'Make every sake a memory';

  @override
  String get fixedScanExploreAndRememberDiscoverYourNextFavoriteNLet =>
      'Scan, explore, and remember. Discover your next favorite.\\nLet\'s take a tour of SAKE MIKKE.';

  @override
  String get fixedGetStarted => 'Get started';

  @override
  String get fixedTakeATour => 'Take a tour';

  @override
  String get fixedYourSavedSakeFavoriteFlavorsAndMemoriesAllIn =>
      'Your saved sake, favorite flavors, and memories, all in one place.';

  @override
  String get fixedProfileAndPoints => 'Profile and points';

  @override
  String get fixedSavedSake => 'Saved sake';

  @override
  String get fixedMenuHistory => 'Menu history';

  @override
  String get fixedManageYourProfileOrSignInHereTapYour =>
      'Manage your profile or sign in here. Tap your points or badges for details about reactions and map contributions.';

  @override
  String get fixedRevisitSakeYouVeScannedAndSavedTapA =>
      'Revisit sake you\'ve scanned and saved. Tap a sake to see photos, places, and other records.';

  @override
  String get fixedRevisitMenusYouVeScannedOpenAHistoryEntry =>
      'Revisit menus you\'ve scanned. Open a history entry to see sake details and match scores.';

  @override
  String get fixedSeeSakeWithRecordedPlacesOnYourOwnMap =>
      'See sake with recorded places on your own map. Tap to open a full map filtered to My places.';

  @override
  String get fixedTapTheHeartOnSakeYouLikeToKeep =>
      'Tap the heart on sake you like to keep your favorites together.';

  @override
  String get fixedAddAtLeastTwoFavoritesToAnalyzeYourTaste =>
      'Add at least two favorites to analyze your taste. You can also set preferences yourself to personalize match scores and recommendations.';

  @override
  String get fixedUpdatingCart => 'Updating cart…';

  @override
  String get fixedFilter => 'Filter';

  @override
  String get fixedRefineYourChoices => 'Refine your choices';

  @override
  String get fixedSurpriseMe => 'Surprise me';

  @override
  String get fixedCrispAndDry => 'Crisp and dry';

  @override
  String get fixedRichAndSavory => 'Rich and savory';

  @override
  String get fixedGentleSweetness => 'Gentle sweetness';

  @override
  String get fixedFreshAcidity => 'Fresh acidity';

  @override
  String get fixedCouldNotLoad => 'Could not load';

  @override
  String get fixedReloadLabel => 'Reload';

  @override
  String get fixedYouVeReachedYourSavedSakeLimit =>
      'You\'ve reached your saved sake limit';

  @override
  String get fixedScanSakeYouDLikeToTry => 'Scan sake you\'d like to try';

  @override
  String get fixedShelfCardsOrMenusBothWork =>
      'Shelf cards or menus — both work.';

  @override
  String get fixedScan => 'Scan';

  @override
  String get fixedCollect => 'Collect';

  @override
  String get fixedChoose => 'Choose';

  @override
  String get fixedTryASample => 'Try a sample';

  @override
  String get fixedSignInToScanMenus => 'Sign in to scan menus';

  @override
  String get fixedPleaseSignInToSaveAnalysisResultsAndTrack =>
      'Please sign in to save analysis results and track your usage.';

  @override
  String get fixedLocationServicesAreOffTurnThemOnInSettings =>
      'Location services are off. Turn them on in Settings to find nearby places.';

  @override
  String get fixedAllowLocationAccessToFindPlacesNearby =>
      'Allow location access to find places nearby.';

  @override
  String get fixedCouldNotGetYourLocationCheckYourConnectionAnd =>
      'Could not get your location. Check your connection and location settings.';

  @override
  String get fixedAllowLocationAccess => 'Allow location access';

  @override
  String get fixedTryAgain => 'Try again';

  @override
  String get fixedTasteMatch => 'Taste match';

  @override
  String get fixedTodaySMoodMatch => 'Today\'s mood match';

  @override
  String get fixedYouVeAlreadyAnalyzedYourTasteThisMonthPlease =>
      'You\'ve already analyzed your taste this month. Please try again next month.';

  @override
  String get fixedCouldNotAnalyzeYourTastePleaseTryAgainLaterLabel =>
      'Could not analyze your taste. Please try again later.';

  @override
  String get fixedYouVeAlreadyUsedThisMonthSTasteAnalysis =>
      'You\'ve already used this month\'s taste analysis. Please try again next month.';

  @override
  String get fixedCouldNotAnalyzeYourTastePleaseTryAgain =>
      'Could not analyze your taste. Please try again.';

  @override
  String get fixedCouldNotTranslateYourTasteSummaryPleaseTryAgain =>
      'Could not translate your taste summary. Please try again.';

  @override
  String get fixedPleaseReopenTheLatestAnalysisResult =>
      'Please reopen the latest analysis result.';

  @override
  String get fixedYourPicksDonTHaveEnoughTasteDataFor =>
      'Your picks don\'t have enough taste data for analysis yet.';

  @override
  String get auditListLoadFailed => 'Could not load the list.';

  @override
  String get auditUser => 'User';

  @override
  String get auditUnblocking => 'Unblocking…';

  @override
  String get auditIdentityUnavailable =>
      'Could not verify your account. Please reopen this screen.';

  @override
  String get auditUnknownSake => 'Unknown sake';

  @override
  String get auditSweetness => 'Sweetness';

  @override
  String get auditBody => 'Body';

  @override
  String get auditFinish => 'Finish';

  @override
  String get auditDryness => 'Dryness';

  @override
  String get auditSearching => 'Searching…';

  @override
  String get auditSearchFilters => 'Search with these filters';

  @override
  String get auditSearchFailed =>
      'Search failed. Check your connection and try again.';

  @override
  String get auditNotice => 'Notice';

  @override
  String get auditCartLoadFailed => 'Could not load your comparison cart.';

  @override
  String get auditSelectTextArea => 'Select the area containing the text';

  @override
  String get auditReadingName => 'Reading the product name and description…';

  @override
  String get auditCheckingTaste => 'Checking flavor and your match…';

  @override
  String get auditReadSaveFailed =>
      'Could not read or save. Check your connection and try again.';

  @override
  String get auditCart20 => 'Your comparison cart can hold up to 20 items.';

  @override
  String get auditCart20Remove =>
      'Your comparison cart can hold up to 20 items. Remove an item to make room.';

  @override
  String get auditPhotoLogin => 'Sign in from My Page to scan a photo.';

  @override
  String get auditReadNameFailed =>
      'Could not read the product name. Select a smaller area and try again.';

  @override
  String get auditTasteUnavailable =>
      'Added the text only because flavor information was unavailable. No match score yet.';

  @override
  String get auditAlreadyInCart => 'This sake is already in your cart.';

  @override
  String get auditCartSaveFailed => 'Could not save your cart.';

  @override
  String get auditMakeRoom => 'Make room in your cart first.';

  @override
  String get auditSampleFailed => 'Could not add the sample.';

  @override
  String get auditChooseMood => 'Choose what you feel like drinking.';

  @override
  String get auditComparisonInfo =>
      'There is not enough information to compare. Choose a mood or add a sake with a description.';

  @override
  String get auditNoPlaces => 'You have not added any places yet.';

  @override
  String get auditNoPlacesInArea =>
      'No places or sake have been added in this area.';

  @override
  String get auditMapSearchFailed => 'Could not search for sake.';

  @override
  String get auditMapLoadFailed => 'Could not load places on the map.';

  @override
  String get auditFavoritesLoadFailed =>
      'Could not load your favorites. Please try again.';

  @override
  String get auditFavoriteAdded => 'Added to favorites';

  @override
  String get auditFavoriteRemoved => 'Removed from favorites';

  @override
  String get auditFavoriteFailed =>
      'Could not save your favorites. Please try again.';

  @override
  String get auditRemoveFavorite => 'Remove from favorites';

  @override
  String get auditAddFavorite => 'Add to favorites';

  @override
  String get auditRecordDeleted => 'Record deleted.';

  @override
  String get auditRecordDeleteFailed =>
      'Could not delete the record. Check your connection and try again.';

  @override
  String get auditPreviousAnalysis =>
      'Your previous analysis is still running. Please wait for it to finish.';

  @override
  String get auditFaceDetected =>
      'A face was detected. Please take a photo without any faces.';

  @override
  String get auditSavedLimit =>
      'Your saved sake limit has been reached. Remove a saved sake from My Page and try again.';

  @override
  String get auditRetakeFront => 'Retake the front label';

  @override
  String get auditDry => 'Dry';

  @override
  String get auditUmami => 'Umami';

  @override
  String get mapAddedWithinWeek => 'Added within 1 week';

  @override
  String get mapAddedWithinFortnight => 'Added within 2 weeks';

  @override
  String get mapAddedWithinMonth => 'Added within 1 month';

  @override
  String get mapAddedOverMonthAgo => 'Added over 1 month ago';

  @override
  String get mapStockDisclaimer => 'Listings do not guarantee current stock.';

  @override
  String get scanReviewRecord => 'Review and save your record';

  @override
  String get scanOneQuestion => 'One quick question while we analyze';

  @override
  String get scanSaveAndDetails => 'Save record and view details';

  @override
  String get scanRecordSaved => 'Saved';

  @override
  String get scanUpdateRecord => 'Update record';

  @override
  String get scanPreparingRecord => 'Preparing your record…';

  @override
  String get scanPostingX => 'Checking the result and posting to X…';

  @override
  String get scanReviewAnswers => 'Review answers';

  @override
  String get scanAiInProgress => 'Analyzing…';

  @override
  String get scanOriginMaster => 'Catalog match';

  @override
  String get scanOriginNew => 'New product candidate';

  @override
  String get scanOriginCandidate => 'Possible match';

  @override
  String get scanSourceProduct => 'Source product: ';

  @override
  String get memoLove => 'Love it';

  @override
  String get memoWant => 'Want to try';

  @override
  String get memoForLater => 'Save for later';

  @override
  String get memoRecommended => 'Recommended to me';

  @override
  String get memoDislike => 'Not my taste';

  @override
  String get memoRefreshing => 'Refreshing';

  @override
  String get memoDry => 'Dry';

  @override
  String get memoSweet => 'Sweet';

  @override
  String get memoCloudy => 'Cloudy';

  @override
  String get memoDistinctive => 'Distinctive';

  @override
  String get scanWhereEncountered => 'Where did you find this sake?';

  @override
  String get scanPlaceSelected => 'Place selected';

  @override
  String get scanChoosePlace => 'Choose a shop or place';

  @override
  String get scanChoosingPlace => 'Choosing a place…';

  @override
  String get scanContinuePlace => 'Continue with this place';

  @override
  String get scanViewCandidates => 'View candidates';
}
