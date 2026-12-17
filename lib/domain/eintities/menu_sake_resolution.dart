import 'response/sake_menu_recognition_response/sake_menu_recognition_response.dart';
import 'sake_label_scan.dart';

enum MenuSakeResolutionStatus { resolved, multiple, unresolved }

class MenuSakeCandidate {
  const MenuSakeCandidate({required this.sake, this.tasteProfile});

  factory MenuSakeCandidate.fromJson(Map<String, dynamic> json) =>
      MenuSakeCandidate(
        sake: Sake.fromJson(json),
        tasteProfile: json['tasteProfile'] is Map
            ? SakeTasteProfileDetails.tryFromJson(
                Map<String, dynamic>.from(json['tasteProfile'] as Map),
              )
            : null,
      );

  final Sake sake;
  final SakeTasteProfileDetails? tasteProfile;
}

class MenuSakeResolution {
  const MenuSakeResolution({
    required this.inputName,
    required this.status,
    required this.candidates,
    this.inputType,
    this.alternatives = const [],
    this.canDiscover = false,
    this.fallback,
    this.fallbackTasteProfile,
  });

  factory MenuSakeResolution.fromJson(Map<String, dynamic> json) {
    final statusName = json['status']?.toString();
    return MenuSakeResolution(
      inputName: json['inputName']?.toString() ?? '',
      inputType: json['inputType']?.toString(),
      canDiscover: json['canDiscover'] == true,
      status: MenuSakeResolutionStatus.values.firstWhere(
        (value) => value.name == statusName,
        orElse: () => MenuSakeResolutionStatus.unresolved,
      ),
      candidates: (json['candidates'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (item) =>
                MenuSakeCandidate.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false),
      alternatives: (json['alternatives'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (item) =>
                MenuSakeCandidate.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false),
      fallback: json['fallback'] is Map
          ? Sake.fromJson(Map<String, dynamic>.from(json['fallback'] as Map))
          : null,
      fallbackTasteProfile:
          json['fallback'] is Map &&
              (json['fallback'] as Map)['tasteProfile'] is Map
          ? SakeTasteProfileDetails.tryFromJson(
              Map<String, dynamic>.from(
                (json['fallback'] as Map)['tasteProfile'] as Map,
              ),
            )
          : null,
    );
  }

  // Same-brand alternatives are shown for an explicit choice.
  MenuSakeCandidate? get suggestedCandidate => candidates.firstOrNull;

  SakeTasteProfileDetails? get suggestedTasteProfile {
    final candidate = suggestedCandidate;
    return candidate == null
        ? (alternatives.isEmpty ? fallbackTasteProfile : null)
        : candidate.tasteProfile;
  }

  final String inputName;
  final String? inputType;
  final bool canDiscover;
  final MenuSakeResolutionStatus status;
  final List<MenuSakeCandidate> candidates;
  final List<MenuSakeCandidate> alternatives;
  final Sake? fallback;
  final SakeTasteProfileDetails? fallbackTasteProfile;
}
