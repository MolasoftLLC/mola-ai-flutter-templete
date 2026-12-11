import 'package:chopper/chopper.dart';

import '../../domain/eintities/request/favorite_body.dart';

part 'api_client.chopper.dart';

@ChopperApi(baseUrl: '/')
abstract class ApiClient extends ChopperService {
  static ApiClient create([ChopperClient? client]) => _$ApiClient(client);

  @Post(path: 'app-feedback')
  Future<Response> sendAppFeedback(@Body() Map<String, dynamic> body);

  @Get(path: 'check_api_use_count')
  Future<Response> checkApiUseCount();

  @Get(path: 'prompt_with_text')
  Future<Response> promptWithText(@Body() Map<String, String> text);

  @Get(path: 'open_ai/prompt_with_text')
  Future<Response> promptWithTextByOpenAI(@Body() Map<String, String> text);

  @Post(path: 'prompt_with_image')
  @Multipart()
  Future<Response> promptWithImage(@Part() String image, @Part() String hint);

  @Post(path: 'open_ai/prompt_with_image')
  @Multipart()
  Future<Response> promptWithImageByOpenAI(
    @Part() String image,
    @Part() String hint,
  );

  @Post(path: 'open_ai/prompt_with_menu')
  @Multipart()
  Future<Response> promptWithMenuByOpenAI(
    @Part() String image,
    @Part() List<String> favorites,
  );

  @Get(path: 'prompt_with_favorite')
  @Multipart()
  Future<Response> promptWithFavorite(@Body() FavoriteBody body);

  @Get(path: 'get_latest_version')
  Future<Response> getLatestVersion(@Query('platform') String platform);

  @Post(path: 'menu-analysis-history/details')
  Future<Response> fetchMenuHistoryDetails(@Body() Map<String, dynamic> body);

  @Get(path: 'menu-analysis-history')
  Future<Response> fetchMenuAnalysisHistory(@Query('ownerUid') String ownerUid);

  @Get(path: 'menu-analysis-history/page')
  Future<Response> fetchMenuAnalysisHistoryPage(
    @Query('ownerUid') String ownerUid, {
    @Query('cursor') String? cursor,
  });

  @Put(path: 'menu-analysis-history/{id}')
  Future<Response> saveMenuAnalysisHistoryItem(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @Get(path: 'app-content')
  Future<Response> fetchAppContent(@Query('platform') String platform);

  @Get(path: 'sakes/recommendations')
  Future<Response> fetchHomeSakeRecommendations(@Query('limit') int limit);

  @Post(path: 'sakes/recommendations/refresh', optionalBody: true)
  Future<Response> refreshHomeSakeRecommendations();

  @Post(path: 'saved-sakes/analysis-start')
  Future<Response> uploadSavedSakeAnalysisStart(
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'saved-sakes/analysis-complete')
  Future<Response> uploadSavedSakeAnalysisComplete(
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'saved-sakes/{savedId}/analysis-failed')
  Future<Response> markSavedSakeAnalysisFailed(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Get(path: 'saved-sakes')
  Future<Response> fetchSavedSakes(@Query('userId') String userId);

  @Get(path: 'saved-sakes/timeline')
  Future<Response> fetchSavedSakeTimeline({
    @Query('userId') String? userId,
    @Query('cursor') String? cursor,
    @Query('limit') int? limit,
    @Query('locale') String? locale,
  });

  @Get(path: 'saved-sakes/timeline/envy-ranking')
  Future<Response> fetchTimelineEnvyRanking({
    @Query('limit') int? limit,
    @Query('locale') String? locale,
  });

  @Post(path: 'saved-sakes/{savedId}/envy')
  Future<Response> incrementSavedSakeEnvy(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'saved-sakes/{savedId}/report')
  Future<Response> reportSavedSake(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'saved-sakes/{savedId}/visibility')
  Future<Response> updateSavedSakeVisibility(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Patch(path: 'saved-sakes/{savedId}/bookmark')
  Future<Response> updateSavedSakeBookmark(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'saved-sakes/{savedId}/remove')
  Future<Response> removeSavedSake(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'saved-sakes/{savedId}/reassign')
  Future<Response> reassignSavedSake(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'saved-sakes/{savedId}/images')
  Future<Response> uploadSavedSakeImage(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'saved-sakes/{savedId}/images/delete')
  Future<Response> deleteSavedSakeImage(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'places/search/nearby')
  Future<Response> searchNearbyPlaces(@Body() Map<String, dynamic> body);

  @Post(path: 'places/search/text')
  Future<Response> searchTextPlaces(@Body() Map<String, dynamic> body);

  @Put(path: 'saved-sakes/{savedId}/place')
  Future<Response> saveSavedSakePlace(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Delete(path: 'saved-sakes/{savedId}/place')
  Future<Response> deleteSavedSakePlace(@Path('savedId') String savedId);

  @Patch(path: 'saved-sakes/{savedId}/map-photo-visibility')
  Future<Response> updateSavedSakeMapPhotoVisibility(
    @Path('savedId') String savedId,
    @Body() Map<String, dynamic> body,
  );

  @Get(path: 'map/venues')
  Future<Response> fetchMapVenues({
    @Query('swLat') required double swLat,
    @Query('swLng') required double swLng,
    @Query('neLat') required double neLat,
    @Query('neLng') required double neLng,
    @Query('zoom') required double zoom,
    @Query('sakeId') int? sakeId,
    @Query('sakeToken') String? sakeToken,
    @Query('sinceDays') int? sinceDays,
    @Query('ownOnly') bool? ownOnly,
  });

  @Get(path: 'map/venues/{venueId}/sakes')
  Future<Response> fetchVenueSakes(
    @Path('venueId') String venueId, {
    @Query('cursor') String? cursor,
    @Query('sinceDays') int? sinceDays,
  });

  @Get(path: 'map/sakes/search')
  Future<Response> searchSakesForMap(
    @Query('q') String query, {
    @Query('limit') int limit = 20,
  });

  @Get(path: 'sakes/search')
  Future<Response> searchSakeMasters(
    @Query('q') String query, {
    @Query('limit') int limit = 20,
  });

  @Post(path: 'sakes/discover')
  Future<Response> discoverSakeMasters(@Body() Map<String, dynamic> body);

  @Post(path: 'sake-bottle/comprehensive-analysis')
  Future<Response> comprehensiveSakeBottleAnalysis(
    @Body() Map<String, dynamic> body,
  );

  @Post(path: 'sakes/ai-search')
  Future<Response> searchSakeMastersByAi(@Body() Map<String, dynamic> body);

  @Get(path: 'favorites')
  Future<Response> fetchFavorites(@Query('userId') String userId);

  @Post(path: 'favorites')
  Future<Response> addFavorite(@Body() Map<String, dynamic> body);

  @Post(path: 'favorites/delete')
  Future<Response> removeFavorite(@Body() Map<String, dynamic> body);

  @Get(path: 'preferences')
  Future<Response> fetchPreferences(@Query('userId') String userId);

  @Post(path: 'preferences')
  Future<Response> updatePreferences(@Body() Map<String, dynamic> body);

  @Get(path: 'preferences/taste-profile')
  Future<Response> fetchTasteProfile(@Query('userId') String userId);

  @Put(path: 'preferences/taste-profile')
  Future<Response> updateTasteProfile(@Body() Map<String, dynamic> body);

  @Post(path: 'preferences/taste-profile/analyze')
  Future<Response> analyzeTasteProfile(@Body() Map<String, dynamic> body);

  @Post(path: 'sake-users/register')
  Future<Response> registerSakeUser(@Body() Map<String, dynamic> body);

  @Get(path: 'sake-users/me')
  Future<Response> fetchSakeUser(@Query('userId') String userId);

  @Post(path: 'sake-users/username')
  Future<Response> updateUsername(@Body() Map<String, dynamic> body);

  @Post(path: 'sake-users/icon')
  Future<Response> uploadUserPhoto(@Body() Map<String, dynamic> body);

  @Post(path: 'sake-users/auto-tweet')
  Future<Response> updateAutoTweetSetting(@Body() Map<String, dynamic> body);

  @Post(path: 'sake-users/withdrawal')
  Future<Response> requestSakeWithdrawal(@Body() Map<String, dynamic> body);

  @Get(path: 'users/{userId}/achievement-stats')
  Future<Response> fetchAchievementStats(@Path('userId') String userId);
}
