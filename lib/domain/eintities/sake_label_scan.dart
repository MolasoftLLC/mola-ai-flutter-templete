import 'dart:convert';

import 'response/sake_menu_recognition_response/sake_menu_recognition_response.dart';

enum SakeScanApiStatus {
  nonSake,
  candidates,
  needBackLabel,
  aiRequired,
  cacheHit,
  analysisRequired,
}

enum SakeScanBackLabelReason { ocrUnreadable, noCatalogMatch, lowConfidence }

bool isPlausibleRecognizedSakeName(String? value) {
  final compact = value?.trim().replaceAll(
    RegExp(r'''[\s\-_・/\\|,.:;、。'"「」『』（）()\[\]{}【】]'''),
    '',
  );
  if (compact == null || compact.isEmpty) return false;
  if (compact.runes.length >= 2) return true;

  // 「貴」「作」など実在する一文字銘柄は許可し、OCRが装飾から拾った
  // "W" や数字一文字だけを日本酒名として扱わない。
  return RegExp(r'[\u3040-\u30ff\u3400-\u9fff]').hasMatch(compact);
}

class SakeScanCandidate {
  const SakeScanCandidate({
    required this.sakeId,
    required this.name,
    this.brandId,
    this.type,
    this.brewery,
    this.imageUrl,
    this.imageScore,
    this.ocrScore,
    this.confidence,
    this.candidateSource,
    this.candidateKey,
    this.officiallyVerified = false,
    this.sourceUrl,
    this.labelHint,
  });

  factory SakeScanCandidate.fromJson(Map<String, dynamic> json) {
    return SakeScanCandidate(
      sakeId: _asInt(json['sakeId']) ?? 0,
      brandId: _asInt(json['brandId']),
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString(),
      brewery: json['brewery']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
      imageScore: _asDouble(json['imageScore']),
      ocrScore: _asDouble(json['ocrScore']),
      confidence: _asDouble(json['confidence']),
      candidateSource: json['candidateSource']?.toString(),
      candidateKey: json['candidateKey']?.toString(),
      officiallyVerified: json['officiallyVerified'] == true,
      sourceUrl: json['sourceUrl']?.toString(),
      labelHint: json['labelHint']?.toString(),
    );
  }

  final int sakeId;
  final int? brandId;
  final String name;
  final String? type;
  final String? brewery;
  final String? imageUrl;
  final double? imageScore;
  final double? ocrScore;
  final double? confidence;
  final String? candidateSource;
  final String? candidateKey;
  bool get isLensDiscovery =>
      candidateSource == 'lens_discovery' && candidateKey != null;
  final bool officiallyVerified;
  final String? sourceUrl;
  final String? labelHint;

  bool get isOfficialTemporary => candidateSource == 'official_temporary';
  bool get isAiTemporary => candidateSource == 'ai_temporary';
  bool get isTemporary =>
      isOfficialTemporary || isAiTemporary || isLensDiscovery;

  bool get isRegisteredProduct =>
      sakeId > 0 &&
      !isTemporary &&
      (candidateSource == null || candidateSource == 'master');

  /// Reject explicit beverage classifications, not brewery names or search hints.
  bool get isExplicitlyNonSake {
    final otherAlcohol = RegExp(
      r'焼酎|しょうちゅう|泡盛|ウイスキー|ウィスキー|ブランデー|リキュール|ビール|ワイン|ウォッカ|テキーラ|(?:^|\s)(?:shochu|awamori|whisk(?:e)?y|brandy|liqueur|beer|wine|vodka|tequila|gin|rum)(?:$|\s)',
      caseSensitive: false,
    );
    final classification = type?.trim() ?? '';
    if (otherAlcohol.hasMatch(classification) ||
        classification == 'ジン' ||
        classification == 'ラム') {
      return true;
    }
    // Sake aged in whisky barrels is still sake. Prefer an explicit sake type.
    if (RegExp(r'日本酒|清酒|純米|吟醸|本醸造|普通酒').hasMatch(classification)) {
      return false;
    }
    return RegExp(
      r'(?:焼酎|泡盛|ウイスキー|ウィスキー|ブランデー|リキュール|ビール|ワイン|ウォッカ|テキーラ)(?:\s|$)',
    ).hasMatch(name);
  }

  String get canonicalProductName {
    final productType = type?.trim();
    final compactName = name.replaceAll(RegExp(r'\s+'), '');
    final compactType = productType?.replaceAll(RegExp(r'\s+'), '');
    // Classification can surround the rice name (e.g. 純米 出羽燦々 無濾過生原酒).
    // Suppress repetition only when every recognized classification is present.
    final classifications = RegExp(
      r'純米大吟醸酒?|純米吟醸酒?|特別純米酒?|特別本醸造酒?|大吟醸酒?|吟醸酒?|本醸造酒?|純米酒?|無濾過|生原酒|生酒|原酒|火入れ',
    );
    final parts = compactType == null
        ? const <String>[]
        : classifications.allMatches(compactType).map((m) => m[0]!).toList();
    final alreadyDescribed =
        parts.isNotEmpty &&
        compactType!.replaceAll(classifications, '').isEmpty &&
        parts.every(
          (part) =>
              compactName.contains(part) ||
              (RegExp(
                    r'^(?:純米大吟醸|純米吟醸|特別純米|特別本醸造|大吟醸|吟醸|本醸造|純米)酒$',
                  ).hasMatch(part) &&
                  compactName.contains(part.substring(0, part.length - 1))),
        );
    return productType == null ||
            productType.isEmpty ||
            compactName.contains(compactType!) ||
            alreadyDescribed
        ? name
        : '$name $productType';
  }

  // Display only: retain the original name for identity and confirmation APIs.
  String get displayProductName {
    final cleaned = canonicalProductName
        .replaceAll(
          RegExp(
            r'(?<![A-Za-z0-9])(?:[RH]\s*\d{1,2}|(?:19|20)\d{2})\s*BY(?![A-Za-z0-9])',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(
          RegExp(
            r'(?:令和|平成|昭和)[0-9０-９元一二三四五六七八九十]+\s*(?:酒造年度|年度|年(?:度)?\s*BY)|(?:19|20)\d{2}\s*(?:酒造年度|年度)',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\(\s*\)|（\s*）|\[\s*\]|【\s*】'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.isEmpty ? canonicalProductName : cleaned;
  }

  Sake toSake() => Sake(
    sakeId: sakeId > 0 ? sakeId : null,
    brandId: brandId,
    // Keep the candidate's product name and classification separate. The API
    // resolves the final identity from Perplexity after the user selects it.
    name: name,
    type: type,
    brewery: brewery,
    primaryImageUrl: imageUrl,
  );
}

class SakeScanResult {
  const SakeScanResult({
    required this.status,
    required this.scanSessionId,
    this.candidates = const <SakeScanCandidate>[],
    this.backLabelReason,
  });

  factory SakeScanResult.fromJson(Map<String, dynamic> json) {
    final rawCandidates = json['candidates'];
    final candidates = rawCandidates is List
        ? rawCandidates
              .whereType<Map>()
              .map(
                (item) =>
                    SakeScanCandidate.fromJson(Map<String, dynamic>.from(item)),
              )
              .where(
                (item) =>
                    (item.sakeId > 0 || item.isTemporary) &&
                    isPlausibleRecognizedSakeName(item.name),
              )
              .toList(growable: false)
        : const <SakeScanCandidate>[];
    return SakeScanResult(
      status: parseSakeScanApiStatus(json['status']),
      scanSessionId: json['scanSessionId']?.toString() ?? '',
      candidates: candidates,
      backLabelReason: parseSakeScanBackLabelReason(json['backLabelReason']),
    );
  }

  final SakeScanApiStatus status;
  final String scanSessionId;
  final List<SakeScanCandidate> candidates;
  final SakeScanBackLabelReason? backLabelReason;
}

class SakeScanConfirmation {
  const SakeScanConfirmation({required this.status, required this.sakeId});

  factory SakeScanConfirmation.fromJson(Map<String, dynamic> json) {
    return SakeScanConfirmation(
      status: parseSakeScanApiStatus(json['status']),
      sakeId: _asInt(json['sakeId']) ?? 0,
    );
  }

  final SakeScanApiStatus status;
  final int sakeId;
}

class SakeOverview {
  const SakeOverview({
    required this.sake,
    required this.analysisCompleted,
    this.analysisPayload,
    this.localizedSake,
    this.localizedMaster,
    this.translationStatus,
    this.displaySource = const {},
    this.localizedFields = const {},
    this.masterEnrichmentPending = false,
    this.isProvisional = false,
    this.lensDetailAnalysisStatus,
    this.master = const SakeMasterDetails(),
    this.brand = const SakeBrandDetails(),
    this.brewery = const SakeBreweryDetails(),
    this.publicSavedSakeCount = 0,
    this.relatedProducts = const <RelatedSakeProduct>[],
    this.community = const SakeCommunitySummary(),
  });

  factory SakeOverview.fromJson(Map<String, dynamic> json) {
    final sakeJson = _asStringMap(json['sake']);
    final analysisJson = _asStringMap(json['analysis']);
    final brandJson = _asStringMap(json['brand']);
    final breweryJson = _asStringMap(json['brewery']);
    final enrichmentJson = _asStringMap(json['masterEnrichment']);
    final recentPublicPosts = json['recentPublicPosts'] is List
        ? List<dynamic>.from(json['recentPublicPosts'] as List)
        : const <dynamic>[];
    final communityJson = <String, dynamic>{
      'publicSavedSakeCount': _asInt(json['publicSavedSakeCount']) ?? 0,
      'recentPublicPosts': recentPublicPosts,
    };
    final sameBrandRaw = json['relatedProducts'];
    final relatedProducts = sameBrandRaw is List
        ? sameBrandRaw
              .whereType<Map>()
              .map(
                (item) => RelatedSakeProduct.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <RelatedSakeProduct>[];
    final sameBrandSakes = relatedProducts
        .map((item) => item.toJson())
        .toList(growable: false);

    final embeddedSake = _asStringMap(analysisJson['sakeInfo']);
    final analysisSakeJson = embeddedSake.isNotEmpty
        ? embeddedSake
        : analysisJson;
    final merged = <String, dynamic>{...analysisSakeJson, ...sakeJson};
    merged['sakeId'] = _asInt(sakeJson['sakeId']) ?? _asInt(sakeJson['id']);
    merged['brandId'] = _asInt(sakeJson['brandId']) ?? _asInt(brandJson['id']);
    merged['brewery'] =
        sakeJson['brewery']?.toString() ?? breweryJson['name']?.toString();
    merged['prefectureCode'] =
        sakeJson['prefectureCode']?.toString() ??
        breweryJson['prefectureCode']?.toString();
    merged['primaryImageUrl'] =
        sakeJson['primaryImageUrl']?.toString() ??
        sakeJson['imageUrl']?.toString();
    merged['thumbnailImageUrl'] = sakeJson['thumbnailImageUrl']?.toString();
    merged['community'] = communityJson;
    merged['sameBrandSakes'] = sameBrandSakes;

    final localized = _asStringMap(json['localizedSake']);
    // Older servers can already return an English analysis cache. Use only its
    // display text; master identity, numerical specs and saved records stay canonical.
    if (localized.isEmpty &&
        json['locale'] == 'en' &&
        analysisSakeJson.isNotEmpty) {
      for (final key in [
        'description',
        'riceVariety',
        'riceOrigin',
        'pasteurizationType',
        'availabilityType',
        'releaseSeason',
        'tasteTags',
        'aromaTags',
        'recommendedTemperatures',
      ]) {
        final value = analysisSakeJson[key];
        if (value is String &&
            RegExp(r'[A-Za-z]').hasMatch(value) &&
            !RegExp(r'[\u3040-\u30ff\u3400-\u9fff]').hasMatch(value)) {
          localized[key] = value;
        }
        if (value is List &&
            value.every(
              (x) =>
                  x is String &&
                  !RegExp(r'[\u3040-\u30ff\u3400-\u9fff]').hasMatch(x),
            )) {
          localized[key] = value;
        }
      }
    }
    final display = localized.isEmpty
        ? null
        : <String, dynamic>{...merged, ...localized};
    return SakeOverview(
      sake: Sake.fromJson(merged),
      localizedSake: display == null ? null : Sake.fromJson(display),
      localizedMaster: display == null
          ? null
          : SakeMasterDetails.fromJson(display),
      displaySource: Map.unmodifiable(merged),
      localizedFields: Map.unmodifiable(localized),
      translationStatus: _asStringMap(json['translation'])['status'] as String?,
      analysisCompleted: analysisJson.isNotEmpty,
      analysisPayload: analysisJson.isEmpty ? null : analysisJson,
      masterEnrichmentPending: enrichmentJson['status'] == 'pending',
      isProvisional: sakeJson['isProvisional'] == true,
      lensDetailAnalysisStatus: sakeJson['lensDetailAnalysisStatus'] as String?,
      master: SakeMasterDetails.fromJson(sakeJson),
      brand: SakeBrandDetails.fromJson(brandJson),
      brewery: SakeBreweryDetails.fromJson(breweryJson),
      publicSavedSakeCount: _asInt(json['publicSavedSakeCount']) ?? 0,
      relatedProducts: relatedProducts,
      community: SakeCommunitySummary.fromJson(_asStringMap(json['community'])),
    );
  }

  final Sake sake;
  final Sake? localizedSake;
  final SakeMasterDetails? localizedMaster;
  final String? translationStatus;
  final Map<String, dynamic> displaySource;
  final Map<String, dynamic> localizedFields;

  /// Keep already displayed English when a refresh temporarily lacks its cache.
  /// Never carry it across products, locales or a change to the source text.
  SakeOverview retainEnglishDisplayFrom(SakeOverview? previous, String locale) {
    if (locale != 'en' ||
        previous == null ||
        sake.sakeId == null ||
        sake.sakeId != previous.sake.sakeId)
      return this;
    final source = displaySource.isEmpty ? sake.toJson() : displaySource;
    final oldSource = previous.displaySource.isEmpty
        ? previous.sake.toJson()
        : previous.displaySource;
    final previousDisplay = previous.localizedSake;
    if (previousDisplay == null) return this;
    final values = <String, dynamic>{
      ...source,
      ...?localizedSake?.toJson(),
      ...localizedFields,
    };
    // Display text, including romanized names, survives only unchanged sources.
    // Specs, provenance, counters, images, profile and community always refresh.
    final oldDisplay = previous.localizedFields.isEmpty
        ? previous.localizedSake!.toJson()
        : previous.localizedFields;
    final carried = <String, dynamic>{...localizedFields};
    var kept = false;
    for (final key in [
      'name',
      'brewery',
      'description',
      'type',
      'category',
      'specialDesignation',
      'riceVariety',
      'riceOrigin',
      'pasteurizationType',
      'availabilityType',
      'releaseSeason',
      'tasteTags',
      'aromaTags',
      'recommendedTemperatures',
      'styles',
    ]) {
      final oldValue = oldDisplay[key];
      if (_isEnglishDisplayText(oldValue) &&
          !_isEnglishDisplayText(values[key]) &&
          jsonEncode(source[key]) == jsonEncode(oldSource[key])) {
        values[key] = oldValue;
        carried[key] = oldValue;
        kept = true;
      }
    }
    if (!kept) return this;
    return SakeOverview(
      sake: sake,
      analysisCompleted: analysisCompleted,
      analysisPayload: analysisPayload,
      localizedSake: Sake.fromJson(values),
      localizedMaster: displaySource.isEmpty
          ? (localizedMaster ?? master)
          : SakeMasterDetails.fromJson(values),
      translationStatus: translationStatus,
      displaySource: displaySource,
      localizedFields: Map.unmodifiable(carried),
      masterEnrichmentPending: masterEnrichmentPending,
      isProvisional: isProvisional,
      lensDetailAnalysisStatus: lensDetailAnalysisStatus,
      master: master,
      brand: brand,
      brewery: brewery,
      publicSavedSakeCount: publicSavedSakeCount,
      relatedProducts: relatedProducts,
      community: community,
    );
  }

  static bool _isEnglishDisplayText(dynamic value) => value is Map
      ? _isEnglishDisplayText(value['name'])
      : value is List
      ? value.isNotEmpty && value.every(_isEnglishDisplayText)
      : value is String &&
            RegExp(r'[A-Za-z]').hasMatch(value) &&
            !RegExp(r'[\u3040-\u30ff\u3400-\u9fff]').hasMatch(value);

  Sake get displaySake => localizedSake ?? sake;
  SakeMasterDetails get displayMaster => localizedMaster ?? master;
  bool get translationPending => translationStatus == 'pending';
  final bool analysisCompleted;
  final Map<String, dynamic>? analysisPayload;
  final bool masterEnrichmentPending;
  final bool isProvisional;
  final String? lensDetailAnalysisStatus;
  final SakeMasterDetails master;
  final SakeBrandDetails brand;
  final SakeBreweryDetails brewery;
  final int publicSavedSakeCount;
  final List<RelatedSakeProduct> relatedProducts;
  final SakeCommunitySummary community;
}

class SakeCommunitySummary {
  const SakeCommunitySummary({
    this.averageRating,
    this.reviewCount = 0,
    this.averageTasteRatings = const <String, double>{},
    this.images = const <SakeCommunityImage>[],
    this.reviews = const <SakeCommunityReview>[],
    this.myReview,
  });

  factory SakeCommunitySummary.fromJson(Map<String, dynamic> json) {
    final ratings = _asStringMap(
      json['averageTasteRatings'],
    ).map((key, value) => MapEntry(key, _asDouble(value) ?? 0));
    return SakeCommunitySummary(
      averageRating: _asDouble(json['averageRating']),
      reviewCount: _asInt(json['reviewCount']) ?? 0,
      averageTasteRatings: ratings,
      images: _parseCommunityList(json['images'], SakeCommunityImage.fromJson),
      reviews: _parseCommunityList(
        json['reviews'],
        SakeCommunityReview.fromJson,
      ),
      myReview: json['myReview'] is Map
          ? SakeCommunityReview.fromJson(_asStringMap(json['myReview']))
          : null,
    );
  }

  final double? averageRating;
  final int reviewCount;
  final Map<String, double> averageTasteRatings;
  final List<SakeCommunityImage> images;
  final List<SakeCommunityReview> reviews;
  final SakeCommunityReview? myReview;
}

class SakeCommunityImage {
  const SakeCommunityImage({
    required this.imageId,
    required this.imageUrl,
    required this.username,
    required this.createdAt,
    this.iconUrl,
    this.reviewId,
    this.isOwner = false,
  });

  factory SakeCommunityImage.fromJson(Map<String, dynamic> json) =>
      SakeCommunityImage(
        imageId: _asInt(json['imageId']) ?? 0,
        imageUrl: json['imageUrl']?.toString() ?? '',
        username: _asNonEmptyString(json['username']) ?? 'ユーザー',
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
        iconUrl: _asNonEmptyString(json['iconUrl']),
        reviewId: _asInt(json['reviewId']),
        isOwner: json['isOwner'] == true,
      );

  final int imageId;
  final String imageUrl;
  final String username;
  final DateTime? createdAt;
  final String? iconUrl;
  final int? reviewId;
  final bool isOwner;
}

class SakeCommunityReview {
  const SakeCommunityReview({
    required this.reviewId,
    required this.sakeId,
    required this.overallRating,
    required this.username,
    required this.createdAt,
    required this.updatedAt,
    this.tasteRatings = const <String, double>{},
    this.comment,
    this.imageId,
    this.imageUrl,
    this.iconUrl,
    this.isOwner = false,
  });

  factory SakeCommunityReview.fromJson(Map<String, dynamic> json) =>
      SakeCommunityReview(
        reviewId: _asInt(json['reviewId']) ?? 0,
        sakeId: _asInt(json['sakeId']) ?? 0,
        overallRating: _asDouble(json['overallRating']) ?? 0,
        tasteRatings: _asStringMap(
          json['tasteRatings'],
        ).map((key, value) => MapEntry(key, _asDouble(value) ?? 0)),
        comment: _asNonEmptyString(json['comment']),
        imageId: _asInt(json['imageId']),
        imageUrl: _asNonEmptyString(json['imageUrl']),
        username: _asNonEmptyString(json['username']) ?? 'ユーザー',
        iconUrl: _asNonEmptyString(json['iconUrl']),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
        updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
        isOwner: json['isOwner'] == true,
      );

  final int reviewId;
  final int sakeId;
  final double overallRating;
  final Map<String, double> tasteRatings;
  final String? comment;
  final int? imageId;
  final String? imageUrl;
  final String username;
  final String? iconUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isOwner;
}

List<T> _parseCommunityList<T>(
  dynamic value,
  T Function(Map<String, dynamic>) parse,
) {
  if (value is! List) return <T>[];
  return value
      .whereType<Map>()
      .map((item) => parse(Map<String, dynamic>.from(item)))
      .toList(growable: false);
}

class SakeShopOffer {
  const SakeShopOffer({
    required this.price,
    required this.affiliateUrl,
    this.currency = 'JPY',
  });
  final double price;
  final String affiliateUrl;
  final String currency;

  static SakeShopOffer? fromJson(dynamic value) {
    final json = _asStringMap(value);
    final price = _asDouble(json['price']);
    final url = _asNonEmptyString(json['affiliateUrl']);
    final uri = Uri.tryParse(url ?? '');
    if (price == null ||
        !price.isFinite ||
        price <= 0 ||
        url == null ||
        uri?.scheme != 'https' ||
        uri?.host != 'hb.afl.rakuten.co.jp') {
      return null;
    }
    return SakeShopOffer(
      price: price,
      affiliateUrl: url,
      currency: _asNonEmptyString(json['currency']) ?? 'JPY',
    );
  }
}

class AmazonShopOffer {
  const AmazonShopOffer({
    required this.price,
    required this.affiliateUrl,
    this.currency = 'JPY',
  });

  final double price;
  final String affiliateUrl;
  final String currency;

  static AmazonShopOffer? fromJson(dynamic value) {
    final json = _asStringMap(value);
    final price = _asDouble(json['price']);
    final url = _asNonEmptyString(json['affiliateUrl']);
    final uri = Uri.tryParse(url ?? '');
    final host = uri?.host.toLowerCase() ?? '';
    if (price == null ||
        !price.isFinite ||
        price <= 0 ||
        url == null ||
        uri?.scheme != 'https' ||
        (host != 'amazon.co.jp' && !host.endsWith('.amazon.co.jp'))) {
      return null;
    }
    return AmazonShopOffer(
      price: price,
      affiliateUrl: url,
      currency: _asNonEmptyString(json['currency']) ?? 'JPY',
    );
  }
}

class SakeMasterDetails {
  const SakeMasterDetails({
    this.categoryCode,
    this.imageSource,
    this.imageProductUrl,
    this.imagePrice,
    this.imageCurrency,
    this.rakutenOffer,
    this.amazonOffer,
    this.amazonSearchUrl,
    this.detailViewCount = 0,
    this.category,
    this.specialDesignation,
    this.seriesName,
    this.riceVariety,
    this.riceOrigin,
    this.polishingRatio,
    this.alcoholPercentage,
    this.sakeMeterValue,
    this.acidity,
    this.aminoAcid,
    this.sweetnessLevel,
    this.bodyLevel,
    this.aromaLevel,
    this.tasteTags = const <String>[],
    this.aromaTags = const <String>[],
    this.recommendedTemperatures = const <String>[],
    this.pasteurizationType,
    this.availabilityType,
    this.releaseSeason,
    this.dataSource,
    this.sourceUrl,
    this.verifiedAt,
    this.officialUrl,
    this.status,
    this.styles = const <SakeStyleDetails>[],
    this.variants = const <SakeProductVariant>[],
    this.tasteProfile,
  });

  factory SakeMasterDetails.fromJson(Map<String, dynamic> json) {
    final styles = json['styles'];
    final variants = json['variants'];
    final tasteProfile = _asStringMap(json['tasteProfile']);
    return SakeMasterDetails(
      categoryCode: _asNonEmptyString(json['categoryCode']),
      imageSource: _asNonEmptyString(json['imageSource']),
      imageProductUrl: _asNonEmptyString(json['imageProductUrl']),
      imagePrice: _asDouble(json['imagePrice']),
      imageCurrency: _asNonEmptyString(json['imageCurrency']),
      rakutenOffer: SakeShopOffer.fromJson(json['rakutenOffer']),
      amazonOffer: AmazonShopOffer.fromJson(json['amazonOffer']),
      amazonSearchUrl: _amazonUrl(json['amazonSearchUrl']),
      detailViewCount: _asInt(json['detailViewCount']) ?? 0,
      category: _asNonEmptyString(json['category']),
      specialDesignation: _asNonEmptyString(json['specialDesignation']),
      seriesName: _asNonEmptyString(json['seriesName']),
      riceVariety: _asNonEmptyString(json['riceVariety']),
      riceOrigin: _asNonEmptyString(json['riceOrigin']),
      polishingRatio: _asDouble(json['polishingRatio']),
      alcoholPercentage: _asDouble(json['alcoholPercentage']),
      sakeMeterValue: _asDouble(json['sakeMeterValue']),
      acidity: _asDouble(json['acidity']),
      aminoAcid: _asDouble(json['aminoAcid']),
      sweetnessLevel: _asDouble(json['sweetnessLevel']),
      bodyLevel: _asDouble(json['bodyLevel']),
      aromaLevel: _asDouble(json['aromaLevel']),
      tasteTags: _asStringList(json['tasteTags']),
      aromaTags: _asStringList(json['aromaTags']),
      recommendedTemperatures: _asStringList(json['recommendedTemperatures']),
      pasteurizationType: _asNonEmptyString(json['pasteurizationType']),
      availabilityType: _asNonEmptyString(json['availabilityType']),
      releaseSeason: _asNonEmptyString(json['releaseSeason']),
      dataSource: _asNonEmptyString(json['dataSource']),
      sourceUrl: _asNonEmptyString(json['sourceUrl']),
      verifiedAt: DateTime.tryParse(json['verifiedAt']?.toString() ?? ''),
      officialUrl: _asNonEmptyString(json['officialUrl']),
      status: _asNonEmptyString(json['status']),
      styles: styles is List
          ? styles
                .whereType<Map>()
                .map(
                  (item) => SakeStyleDetails.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const <SakeStyleDetails>[],
      variants: variants is List
          ? variants
                .whereType<Map>()
                .map(
                  (item) => SakeProductVariant.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const <SakeProductVariant>[],
      tasteProfile: tasteProfile.isEmpty
          ? null
          : SakeTasteProfileDetails.tryFromJson(tasteProfile),
    );
  }

  final String? categoryCode;
  final String? imageSource;
  final String? imageProductUrl;
  final double? imagePrice;
  final String? imageCurrency;
  final SakeShopOffer? rakutenOffer;
  final AmazonShopOffer? amazonOffer;
  final String? amazonSearchUrl;
  final int detailViewCount;
  final String? category;
  final String? specialDesignation;
  final String? seriesName;
  final String? riceVariety;
  final String? riceOrigin;
  final double? polishingRatio;
  final double? alcoholPercentage;
  final double? sakeMeterValue;
  final double? acidity;
  final double? aminoAcid;
  final double? sweetnessLevel;
  final double? bodyLevel;
  final double? aromaLevel;
  final List<String> tasteTags;
  final List<String> aromaTags;
  final List<String> recommendedTemperatures;
  final String? pasteurizationType;
  final String? availabilityType;
  final String? releaseSeason;
  final String? dataSource;
  final String? sourceUrl;
  final DateTime? verifiedAt;
  final String? officialUrl;
  final String? status;
  final List<SakeStyleDetails> styles;
  final List<SakeProductVariant> variants;
  final SakeTasteProfileDetails? tasteProfile;
}

String? _amazonUrl(dynamic value) {
  final url = _asNonEmptyString(value);
  final uri = Uri.tryParse(url ?? '');
  final host = uri?.host.toLowerCase() ?? '';
  return url != null &&
          uri?.scheme == 'https' &&
          (host == 'amazon.co.jp' || host.endsWith('.amazon.co.jp'))
      ? url
      : null;
}

class SakeStyleDetails {
  const SakeStyleDetails({required this.code, required this.name});

  factory SakeStyleDetails.fromJson(Map<String, dynamic> json) =>
      SakeStyleDetails(
        code: json['code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
      );

  final String code;
  final String name;
}

class SakeProductVariant {
  const SakeProductVariant({
    this.variantId,
    this.volumeMl,
    this.suggestedPrice,
    this.taxIncluded,
    this.currency,
    this.priceBand,
  });

  factory SakeProductVariant.fromJson(Map<String, dynamic> json) =>
      SakeProductVariant(
        variantId: _asInt(json['variantId']),
        volumeMl: _asInt(json['volumeMl']),
        suggestedPrice: _asDouble(json['suggestedPrice']),
        taxIncluded: json['taxIncluded'] as bool?,
        currency: _asNonEmptyString(json['currency']),
        priceBand: _asNonEmptyString(json['priceBand']),
      );

  final int? variantId;
  final int? volumeMl;
  final double? suggestedPrice;
  final bool? taxIncluded;
  final String? currency;
  final String? priceBand;
}

class SakeTasteProfileDetails {
  const SakeTasteProfileDetails({
    required this.fruity,
    required this.sweetness,
    required this.acidity,
    required this.umami,
    required this.kire,
    required this.dryness,
    this.body,
    this.aroma,
    this.sourceType,
    this.confidence,
  });

  static SakeTasteProfileDetails? tryFromJson(Map<String, dynamic> json) {
    const axes = ['fruity', 'sweetness', 'acidity', 'umami', 'kire', 'dryness'];
    if (!axes.every((key) {
      final value = _asDouble(json[key]);
      return value != null && value.isFinite && value >= 0 && value <= 1;
    })) {
      return null;
    }
    return SakeTasteProfileDetails.fromJson(json);
  }

  factory SakeTasteProfileDetails.fromJson(Map<String, dynamic> json) =>
      SakeTasteProfileDetails(
        fruity: _asDouble(json['fruity'])!,
        sweetness: _asDouble(json['sweetness'])!,
        acidity: _asDouble(json['acidity'])!,
        umami: _asDouble(json['umami'])!,
        kire: _asDouble(json['kire'])!,
        dryness: _asDouble(json['dryness'])!,
        body: _asDouble(json['body']),
        aroma: _asDouble(json['aroma']),
        sourceType: _asNonEmptyString(json['sourceType']),
        confidence: _asDouble(json['confidence']),
      );

  final double fruity;
  final double sweetness;
  final double acidity;
  final double umami;
  final double kire;
  final double dryness;
  final double? body;
  final double? aroma;
  final String? sourceType;
  final double? confidence;
}

class SakeBrandDetails {
  const SakeBrandDetails({this.id, this.name, this.description, this.imageUrl});

  factory SakeBrandDetails.fromJson(Map<String, dynamic> json) =>
      SakeBrandDetails(
        id: _asInt(json['id']),
        name: _asNonEmptyString(json['name']),
        description: _asNonEmptyString(json['description']),
        imageUrl: _asNonEmptyString(json['imageUrl']),
      );

  final int? id;
  final String? name;
  final String? description;
  final String? imageUrl;
}

class SakeBreweryDetails {
  const SakeBreweryDetails({
    this.id,
    this.name,
    this.prefectureCode,
    this.officialUrl,
  });

  factory SakeBreweryDetails.fromJson(Map<String, dynamic> json) =>
      SakeBreweryDetails(
        id: _asInt(json['id']),
        name: _asNonEmptyString(json['name']),
        prefectureCode: _asNonEmptyString(json['prefectureCode']),
        officialUrl: _asNonEmptyString(json['officialUrl']),
      );

  final int? id;
  final String? name;
  final String? prefectureCode;
  final String? officialUrl;
}

class RelatedSakeProduct {
  const RelatedSakeProduct({
    required this.sakeId,
    required this.name,
    this.type,
    this.imageUrl,
  });

  factory RelatedSakeProduct.fromJson(Map<String, dynamic> json) =>
      RelatedSakeProduct(
        sakeId: _asInt(json['sakeId']) ?? 0,
        name: json['name']?.toString() ?? '',
        type: _asNonEmptyString(json['type']),
        imageUrl: _asNonEmptyString(json['imageUrl']),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'sakeId': sakeId,
    'name': name,
    if (type != null) 'type': type,
    if (imageUrl != null) 'imageUrl': imageUrl,
  };

  final int sakeId;
  final String name;
  final String? type;
  final String? imageUrl;
}

SakeScanApiStatus parseSakeScanApiStatus(dynamic value) {
  return switch (value?.toString()) {
    'non_sake' => SakeScanApiStatus.nonSake,
    'candidates' => SakeScanApiStatus.candidates,
    'need_back_label' => SakeScanApiStatus.needBackLabel,
    'ai_required' => SakeScanApiStatus.aiRequired,
    'cache_hit' => SakeScanApiStatus.cacheHit,
    'analysis_required' => SakeScanApiStatus.analysisRequired,
    _ => throw FormatException('不明なスキャンステータスです: $value'),
  };
}

SakeScanBackLabelReason? parseSakeScanBackLabelReason(dynamic value) {
  return switch (value?.toString()) {
    'ocr_unreadable' => SakeScanBackLabelReason.ocrUnreadable,
    'no_catalog_match' => SakeScanBackLabelReason.noCatalogMatch,
    'low_confidence' => SakeScanBackLabelReason.lowConfidence,
    _ => null,
  };
}

Map<String, dynamic> _asStringMap(dynamic value) {
  return value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

String? _asNonEmptyString(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

List<String> _asStringList(dynamic value) {
  if (value is! List) return const <String>[];
  return value
      .map(_asNonEmptyString)
      .whereType<String>()
      .toList(growable: false);
}
