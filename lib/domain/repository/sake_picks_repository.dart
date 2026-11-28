import 'package:chopper/chopper.dart' as chopper;
import 'package:flutter/foundation.dart';
import '../../infrastructure/api_client/api_client.dart';
import '../eintities/preferences/taste_preference_profile.dart';
import '../eintities/sake_label_scan.dart';
import 'place_map_repository.dart';

class SakePick {
  const SakePick(this.sake, {this.note = '', this.available = true});
  final SakeMapSearchResult sake;
  final String note;
  final bool available;
}

class SakePickList {
  SakePickList.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int?,
      username = json['username'] as String,
      iconUrl = json['iconUrl'] as String?,
      revision = json['revision'] as int? ?? 0,
      isOwner = json['isOwner'] == true,
      related = (json['related'] as List? ?? const [])
          .map((r) => SakePickList.fromJson(r))
          .where((r) => r.id != null && r.slots.nonNulls.isNotEmpty)
          .toList(),
      sharesTaste = json['sharesTaste'] == true,
      tasteProfile = json['tasteProfile'] is Map<String, dynamic>
          ? TastePreferenceProfile.tryFromJson(json['tasteProfile'])
          : null,
      slots = List.filled(7, null) {
    for (final p in json['picks'] as List) {
      slots[p['slot'] as int] = SakePick(
        SakeMapSearchResult.fromJson({
          ...Map<String, dynamic>.from(p),
          'source': 'master',
        }),
        note: p['note'] as String,
        available: p['available'] == true,
      );
    }
  }
  final int? id;
  final String username;
  final String? iconUrl;
  final int revision;
  final bool sharesTaste;
  final bool isOwner;
  final List<SakePickList> related;
  final TastePreferenceProfile? tasteProfile;
  final List<SakePick?> slots;
}

class PicksException implements Exception {
  const PicksException(this.message);
  final String message;
  @override
  String toString() => message;
}

class SakePicksRepository extends ChangeNotifier {
  SakePicksRepository(this.api);
  final ApiClient api;
  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    int? before,
    bool similar = false,
    bool includeRelated = false,
  }) async {
    final client = api.client;
    final res = await client
        .send<Map<String, dynamic>, Map<String, dynamic>>(
          chopper.Request(
            method,
            Uri.parse('/sake-picks$path'),
            client.baseUrl,
            body: body,
            parameters: {
              if (before != null) 'before': before,
              if (similar) 'sort': 'similar',
              if (includeRelated) 'include': 'related',
            },
          ),
        )
        .timeout(const Duration(seconds: 25));
    if (!res.isSuccessful || res.body == null) {
      final error = res.error;
      throw PicksException(
        error is Map && error['error'] is String
            ? error['error']
            : '推しを取得できませんでした。もう一度お試しください。',
      );
    }
    return res.body!;
  }

  Future<({List<SakePickList> lists, int? next})> feed({
    int? before,
    bool similar = false,
  }) async {
    final json = await _request('GET', '', before: before, similar: similar);
    return (
      lists: (json['lists'] as List)
          .map((v) => SakePickList.fromJson(v))
          .toList(),
      next: json['nextCursor'] as int?,
    );
  }

  Future<SakePickList> detail(int id) async => SakePickList.fromJson(
    await _request('GET', '/$id', includeRelated: true),
  );
  Future<SakePickList> mine() async =>
      SakePickList.fromJson(await _request('GET', '/me'));
  Future<SakePickList> save(
    String ownerUid,
    int revision,
    List<SakePick?> slots,
  ) async {
    final json = await _request(
      'PUT',
      '/me',
      body: {
        'ownerUid': ownerUid,
        'shareTaste': slots.nonNulls.isNotEmpty,
        'revision': revision,
        'picks': [
          for (var i = 0; i < slots.length; i++)
            if (slots[i] case final pick?)
              {'slot': i, 'sakeId': pick.sake.sakeId, 'note': pick.note},
        ],
      },
    );
    refresh();
    return SakePickList.fromJson(json);
  }

  int version = 0;
  void refresh() {
    version++;
    notifyListeners();
  }
}

({TastePreferenceProfile profile, int count})? tasteFromPicks(
  Iterable<int> ids,
  Map<int, SakeTasteProfileDetails> profiles,
) {
  final rows = <TastePreferenceProfile>[];
  for (final id in ids.toSet()) {
    final p = profiles[id];
    if (p == null) continue;
    final row = TastePreferenceProfile.tryFromJson({
      'fruity': p.fruity,
      'sweetness': p.sweetness,
      'acidity': p.acidity,
      'umami': p.umami,
      'kire': p.kire,
      'spiciness': p.dryness,
    });
    if (row != null && row.toJson().values.any((v) => v > 0)) rows.add(row);
  }
  if (rows.isEmpty) return null;
  final axes = {
    for (final key in rows.first.toJson().keys)
      key:
          rows.fold<double>(0, (v, r) => v + (r.toJson()[key] as double)) /
          rows.length,
  };
  return (profile: TastePreferenceProfile.fromJson(axes), count: rows.length);
}
