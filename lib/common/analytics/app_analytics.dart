import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visibility_detector/visibility_detector.dart';

String analyticsId() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// Captured at operation time. Only a namespaced hash, never a raw UID, is queued.
class UsageIdentity {
  const UsageIdentity.guest() : type = 'guest', accountContext = null;
  const UsageIdentity.unresolved() : type = 'unresolved', accountContext = null;
  const UsageIdentity._capturedAccount(this.accountContext) : type = 'account';
  UsageIdentity.account(String uid)
    : type = 'account',
      accountContext = sha256
          .convert(utf8.encode('sakepedia-usage-account-context-v1:$uid'))
          .toString();
  final String type;
  final String? accountContext;
}

/// First-party usage events. No photos, free text, location, advertising ID or raw user ID.
class AppAnalytics with WidgetsBindingObserver {
  static final instance = AppAnalytics();
  AppAnalytics({
    bool enabled = kReleaseMode,
    http.Client? client,
    Future<String?> Function()? tokenReader,
    UsageIdentity Function()? identityReader,
    bool isTest = const bool.fromEnvironment('USAGE_ANALYTICS_TEST'),
  }) : _enabled = enabled,
       _client = client ?? http.Client(),
       _tokenReader = tokenReader ?? _firebaseToken,
       _identityReader = identityReader ?? _firebaseIdentity,
       _isTest = isTest;
  static Future<String?> _firebaseToken() async =>
      FirebaseAuth.instance.currentUser?.getIdToken();
  static UsageIdentity _firebaseIdentity() {
    try {
      final user = FirebaseAuth.instance.currentUser;
      return user == null || user.isAnonymous
          ? const UsageIdentity.guest()
          : UsageIdentity.account(user.uid);
    } catch (_) {
      return const UsageIdentity.unresolved();
    }
  }

  final bool _enabled;
  final http.Client _client;
  final Future<String?> Function() _tokenReader;
  final UsageIdentity Function() _identityReader;
  final bool _isTest;
  Timer? _timer;
  bool _initialized = false;
  Future<void> close() async {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    await _writes;
    _client.close();
  }

  SharedPreferences? _prefs;
  PackageInfo? _info;
  Uri? _endpoint;
  final List<Map<String, dynamic>> _queue = [];
  final Map<String, AnalysisTrace> _analyses = {};
  Future<void> _writes = Future.value();
  bool _sending = false;
  DateTime? _retryAfter;
  String _installation = '';
  int _batchSize = 50;
  String session = analyticsId();
  String screen = 'app';
  final homeVisit = ValueNotifier<String>(analyticsId());
  DateTime? _pausedAt;
  bool _foreground = true;
  final Set<String> _impressions = {};

  Future<void> initialize(String apiBase) async {
    if (!_enabled || _initialized) {
      return;
    }
    _initialized = true;
    try {
      _prefs = await SharedPreferences.getInstance();
      _info = await PackageInfo.fromPlatform();
      _installation =
          _prefs!.getString('usage_installation_v1') ?? analyticsId();
      await _prefs!.setString('usage_installation_v1', _installation);
      _endpoint = apiBase.contains('://')
          ? Uri.parse(apiBase).replace(path: '/api/app-usage/events')
          : Uri(
              scheme: apiBase == '127.0.0.1' || apiBase == '10.0.2.2'
                  ? 'http'
                  : 'https',
              host: apiBase,
              port: apiBase == '127.0.0.1' || apiBase == '10.0.2.2'
                  ? 8080
                  : null,
              path: '/api/app-usage/events',
            );
      for (final line
          in _prefs!.getStringList('usage_queue_v1') ?? <String>[]) {
        try {
          final event = Map<String, dynamic>.from(jsonDecode(line) as Map);
          final time = DateTime.tryParse(event['occurredAt'] as String? ?? '');
          if (time != null && DateTime.now().difference(time).inDays < 7) {
            _queue.add(event);
          }
        } catch (_) {}
      }
      _recoverAnalyses();
      WidgetsBinding.instance.addObserver(this);
      _timer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (_foreground) {
          for (final trace in _analyses.values.toList()) {
            trace._heartbeat();
          }
          unawaited(flush());
        }
      });
      view('app');
      unawaited(flush());
    } catch (_) {
      _endpoint = null;
    }
  }

  void event(
    String screen,
    String target, {
    String kind = 'tap',
    String? source,
    String? flowId,
    String? labelVariant,
    AnalysisTrace? analysis,
    AnalysisStage? stage,
    AnalysisReason? reason,
    int? httpStatus,
  }) {
    if (_endpoint == null || _info == null) {
      return;
    }
    final identity = analysis?._identity ?? _identityReader();
    _queue.add({
      'eventId': analyticsId(),
      'schemaVersion': analysis == null ? 3 : 4,
      if (analysis != null) ...{
        'analysisMode': analysis.mode.wire,
        'analysisStage': (stage ?? analysis.stage).wire,
        'analysisSequence': ++analysis._sequence,
        'analysisElapsedMs': analysis.elapsedMs,
        if (reason != null) 'analysisReason': reason.wire,
        if (httpStatus != null && httpStatus >= 100 && httpStatus <= 599)
          'analysisHttpStatus': httpStatus,
      },
      'sessionId': session,
      'flowId': flowId,
      'kind': kind,
      'isTest': analysis?._isTest ?? _isTest,
      'identityType': identity.type,
      if (identity.accountContext != null)
        'accountContext': identity.accountContext,
      if (labelVariant != null) 'labelVariant': labelVariant,
      'screen': screen,
      'target': target,
      'source': source ?? this.screen,
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
      'version': _info!.version,
      'build': _info!.buildNumber,
      'platform': Platform.isIOS
          ? 'ios'
          : Platform.isAndroid
          ? 'android'
          : 'other',
    });
    if (_queue.length > 500) {
      _queue.removeRange(0, _queue.length - 500);
    }
    _persist();
    if (_queue.length >= 20) {
      unawaited(flush());
    }
  }

  void view(String next) {
    final previous = screen;
    screen = next;
    if (next == 'home') {
      homeVisit.value = analyticsId();
    }
    event(next, 'screen', kind: 'screen_view', source: previous);
  }

  void impression(String target) {
    if (_endpoint == null || !_foreground || screen != 'home') {
      return;
    }
    if (_impressions.add('${homeVisit.value}:$target')) {
      event('home', target, kind: 'impression', source: 'home');
      if (_impressions.length > 100) {
        _impressions.remove(_impressions.first);
      }
    }
  }

  void _persist() {
    final snapshot = _queue.map(jsonEncode).toList();
    final analyses = _analyses.values
        .map((a) => jsonEncode(a._snapshot()))
        .toList();
    _writes = _writes
        .then((_) async {
          await _prefs?.setStringList('usage_queue_v1', snapshot);
          await _prefs?.setStringList('usage_analyses_v1', analyses);
        })
        .catchError((_) {});
  }

  AnalysisTrace startAnalysis(AnalysisMode mode) {
    UsageIdentity identity;
    try {
      identity = _identityReader();
    } catch (_) {
      identity = const UsageIdentity.unresolved();
    }
    final trace = AnalysisTrace._(
      this,
      mode,
      analyticsId(),
      identity,
      DateTime.now(),
    );
    if (_endpoint != null) {
      _analyses[trace.flowId] = trace;
    }
    trace._emit(trace.target, 'start');
    trace.move(
      mode == AnalysisMode.menu
          ? AnalysisStage.preflight
          : AnalysisStage.imagePrepare,
    );
    return trace;
  }

  void _recoverAnalyses() {
    for (final line
        in _prefs?.getStringList('usage_analyses_v1') ?? <String>[]) {
      try {
        final value = Map<String, dynamic>.from(jsonDecode(line) as Map);
        final id = value['flowId'];
        if (id is! String || !RegExp(r'^[0-9a-f-]{36}$').hasMatch(id)) {
          continue;
        }
        final mode = AnalysisMode.values.firstWhere(
          (m) => m.wire == value['mode'],
        );
        final stage = AnalysisStage.values.firstWhere(
          (s) => s.wire == value['stage'],
        );
        final target = mode == AnalysisMode.menu
            ? 'menu_analysis'
            : 'label_analysis';
        if (_queue.any(
          (e) =>
              e['flowId'] == id &&
              e['target'] == target &&
              ['success', 'cancel', 'failure'].contains(e['kind']),
        )) {
          continue;
        }
        final context = value['accountContext'];
        final identity =
            value['identityType'] == 'account' &&
                context is String &&
                RegExp(r'^[a-f0-9]{64}$').hasMatch(context)
            ? UsageIdentity._capturedAccount(context)
            : value['identityType'] == 'guest'
            ? const UsageIdentity.guest()
            : const UsageIdentity.unresolved();
        final trace = AnalysisTrace._(
          this,
          mode,
          id,
          identity,
          DateTime.parse(value['startedAt'] as String),
        );
        trace._sequence = (value['sequence'] as num?)?.toInt() ?? 0;
        trace._stage = stage;
        trace._elapsedOffset = DateTime.now()
            .difference(trace._startedAt)
            .inMilliseconds
            .clamp(0, 86400000);
        trace._isTest = _isTest || value['isTest'] == true;
        trace.cancel(AnalysisReason.interrupted);
      } catch (_) {
        /* Corrupt diagnostics never block app startup. */
      }
    }
    _persist();
  }

  Future<void> flush() async {
    if (_sending ||
        _endpoint == null ||
        _queue.isEmpty ||
        (_retryAfter != null && DateTime.now().isBefore(_retryAfter!))) {
      return;
    }
    _sending = true;
    try {
      for (var i = 0; i < 10 && _queue.isNotEmpty; i++) {
        final batch = _queue.take(_batchSize).toList();
        final headers = <String, String>{'Content-Type': 'application/json'};
        final token = await _tokenReader().timeout(const Duration(seconds: 5));
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
        final response = await _client
            .post(
              _endpoint!,
              headers: headers,
              body: jsonEncode({
                'installationId': _installation,
                'events': batch,
              }),
            )
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 400 && batch.length > 1) {
          // Older servers reject the entire batch. Isolate the offending event
          // before removing anything; valid neighbors must still be delivered.
          _batchSize = 1;
          continue;
        }
        if (response.statusCode != 200 && response.statusCode != 400) {
          _retryAfter = DateTime.now().add(const Duration(seconds: 30));
          break;
        }
        _retryAfter = null;
        final batchIds = batch.map((e) => e['eventId']).toSet();
        Set<dynamic> ids = batchIds;
        Set<dynamic> rejected = response.statusCode == 400 ? batchIds : {};
        if (response.statusCode == 200) {
          final receipt = jsonDecode(response.body);
          if (receipt is Map &&
              receipt['acceptedEventIds'] is List &&
              receipt['rejectedEventIds'] is List) {
            rejected = (receipt['rejectedEventIds'] as List)
                .toSet()
                .intersection(batchIds);
            ids = {
              ...receipt['acceptedEventIds'] as List,
              ...rejected,
            }.intersection(batchIds);
            if (ids.isEmpty) {
              _retryAfter = DateTime.now().add(const Duration(seconds: 30));
              break;
            }
          }
        }
        if (rejected.isNotEmpty) {
          // Bounded, local diagnostics only; contains the same sanitized events
          // as the queue and is never counted as successful usage.
          final failed = [
            ...?_prefs?.getStringList('usage_rejected_v1'),
            ...batch
                .where((e) => rejected.contains(e['eventId']))
                .map(jsonEncode),
          ];
          await _prefs?.setStringList(
            'usage_rejected_v1',
            failed.skip(failed.length > 50 ? failed.length - 50 : 0).toList(),
          );
        }
        _queue.removeWhere((e) => ids.contains(e['eventId']));
        if (_queue.isEmpty) {
          _batchSize = 50;
        }
        _persist();
      }
    } catch (_) {
      _retryAfter = DateTime.now().add(const Duration(seconds: 30));
      // Analytics must never interrupt a user action; retry on the next flush.
    } finally {
      _sending = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final reason = state == AppLifecycleState.resumed
        ? AnalysisReason.resumed
        : state == AppLifecycleState.inactive
        ? AnalysisReason.inactive
        : AnalysisReason.background;
    for (final trace in _analyses.values.toList()) {
      trace.note(reason);
    }
    _foreground = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _pausedAt ??= DateTime.now();
      unawaited(flush());
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedAt != null &&
          DateTime.now().difference(_pausedAt!) > const Duration(minutes: 30)) {
        session = analyticsId();
        homeVisit.value = analyticsId();
        _impressions.clear();
        event(screen, 'screen', kind: 'screen_view', source: 'app');
      }
      _pausedAt = null;
      unawaited(flush());
    }
  }
}

class AnalyticsExposure extends StatefulWidget {
  const AnalyticsExposure({
    super.key,
    required this.target,
    required this.child,
    this.analytics,
  });
  final String target;
  final Widget child;
  final AppAnalytics? analytics;
  @override
  State<AnalyticsExposure> createState() => _AnalyticsExposureState();
}

class _AnalyticsExposureState extends State<AnalyticsExposure> {
  double _visibleFraction = 0;
  AppAnalytics get _analytics => widget.analytics ?? AppAnalytics.instance;
  @override
  void initState() {
    super.initState();
    _analytics.homeVisit.addListener(_onHomeVisit);
  }

  void _onHomeVisit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _record();
      }
    });
  }

  void _record() {
    if (!mounted) {
      return;
    }
    if (_visibleFraction >= .25 && ModalRoute.of(context)?.isCurrent == true) {
      _analytics.impression(widget.target);
    }
  }

  @override
  void dispose() {
    _analytics.homeVisit.removeListener(_onHomeVisit);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VisibilityDetector(
    key: ValueKey('usage-exposure-${widget.target}'),
    onVisibilityChanged: (info) {
      _visibleFraction = info.visibleFraction;
      _record();
    },
    child: widget.child,
  );
}

final analyticsRouteObserver = RouteObserver<PageRoute<dynamic>>();

/// Restores the underlying screen after a detail route is popped. Inactive tabs
/// remain mounted but must never record views or impressions.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({
    super.key,
    required this.name,
    required this.child,
    this.active = true,
  });
  final String name;
  final Widget child;
  final bool active;
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with RouteAware {
  PageRoute<dynamic>? _route;
  void _view() {
    if (widget.active && _route?.isCurrent == true) {
      AppAnalytics.instance.view(widget.name);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _route) {
      analyticsRouteObserver.unsubscribe(this);
      _route = route;
      analyticsRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didUpdateWidget(AnalyticsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((!oldWidget.active && widget.active) || oldWidget.name != widget.name) {
      _view();
    }
  }

  @override
  void didPush() => _view();
  @override
  void didPopNext() => _view();
  @override
  void dispose() {
    analyticsRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

String _analysisWire(String value) =>
    value.replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

enum AnalysisMode {
  label,
  menu,
  bulkLabel;

  String get wire => _analysisWire(name);
}

enum AnalysisStage {
  preflight,
  adOffer,
  adLoad,
  adShow,
  imagePrepare,
  upload,
  ocr,
  masterLookup,
  aiResearch,
  candidates,
  candidateConfirm,
  backLabel,
  saving,
  mapRegistration,
  timelinePost,
  result,
  waitingRetry;

  String get wire => _analysisWire(name);
}

enum AnalysisReason {
  completed,
  userCancel,
  navigation,
  retake,
  modeSwitch,
  superseded,
  background,
  inactive,
  resumed,
  interrupted,
  stillWaiting,
  network,
  timeout,
  server,
  invalidResponse,
  noCandidates,
  emptyResult,
  faceDetected,
  notSake,
  quotaDaily,
  savedLimit,
  rateLimited,
  analysisBusy,
  permissionDenied,
  imagePrepareFailed,
  sessionExpired,
  storage,
  accountChanged,
  adDeclined,
  adLoaded,
  adLoadFailed,
  adLoadTimeout,
  adVisible,
  adRewarded,
  adDismissed,
  adClosedNoReward,
  adShowFailed,
  unknownError;

  String get wire => _analysisWire(name);
}

/// One analysis ID, with ordered stages and enumerated reasons only.
/// Diagnostic errors can recover; success wins over earlier errors in reports.
class AnalysisTrace {
  AnalysisTrace._(
    this._analytics,
    this.mode,
    this.flowId,
    this._identity,
    this._startedAt,
  ) : _isTest = _analytics._isTest;
  final AppAnalytics _analytics;
  final AnalysisMode mode;
  final String flowId;
  final UsageIdentity _identity;
  final DateTime _startedAt;
  bool _isTest;
  int _elapsedOffset = 0;
  final Stopwatch _clock = Stopwatch()..start();
  int _sequence = 0, _stageAt = 0, _lastHeartbeat = 0;
  AnalysisStage _stage = AnalysisStage.preflight;
  bool _phaseActive = false, _closed = false;
  AnalysisStage get stage => _stage;
  bool get closed => _closed;
  String get target =>
      mode == AnalysisMode.menu ? 'menu_analysis' : 'label_analysis';
  String get screen => mode == AnalysisMode.menu ? 'menu' : 'scan';
  int get elapsedMs =>
      (_elapsedOffset + _clock.elapsedMilliseconds).clamp(0, 86400000);
  void _emit(
    String target,
    String kind, {
    AnalysisStage? stage,
    AnalysisReason? reason,
    int? httpStatus,
    String? labelVariant,
  }) {
    _analytics.event(
      screen,
      target,
      kind: kind,
      flowId: flowId,
      analysis: this,
      stage: stage,
      reason: reason,
      httpStatus: httpStatus,
      labelVariant: labelVariant,
    );
  }

  void move(AnalysisStage next) {
    if (_closed || (_phaseActive && next == _stage)) {
      return;
    }
    if (_phaseActive) {
      _emit('analysis_step', 'success', stage: _stage);
    }
    _stage = next;
    _stageAt = _clock.elapsedMilliseconds;
    _phaseActive = true;
    _emit('analysis_step', 'start');
  }

  void note(
    AnalysisReason reason, {
    AnalysisStage? at,
    String kind = 'progress',
    int? httpStatus,
  }) {
    _emit(
      'analysis_step',
      kind,
      stage: at,
      reason: reason,
      httpStatus: httpStatus,
    );
  }

  void error(AnalysisReason reason, {int? httpStatus}) {
    if (_closed) {
      return;
    }
    _emit('analysis_step', 'failure', reason: reason, httpStatus: httpStatus);
    _phaseActive = false;
    move(AnalysisStage.waitingRetry);
  }

  void fail(AnalysisReason reason, {int? httpStatus}) {
    if (_closed) {
      return;
    }
    _emit('analysis_step', 'failure', reason: reason, httpStatus: httpStatus);
    _end('failure', reason, httpStatus: httpStatus);
  }

  void succeed({String? labelVariant}) {
    if (_closed) {
      return;
    }
    if (_phaseActive) {
      _emit('analysis_step', 'success');
    }
    _stage = AnalysisStage.result;
    _end('success', AnalysisReason.completed, labelVariant: labelVariant);
  }

  void cancel(AnalysisReason reason) {
    if (_closed) {
      return;
    }
    if (_phaseActive) {
      _emit('analysis_step', 'cancel', reason: reason);
    }
    _end('cancel', reason);
  }

  void _end(
    String kind,
    AnalysisReason reason, {
    int? httpStatus,
    String? labelVariant,
  }) {
    _closed = true;
    _phaseActive = false;
    _analytics._analyses.remove(flowId);
    _emit(
      target,
      kind,
      reason: reason,
      httpStatus: httpStatus,
      labelVariant: labelVariant,
    );
  }

  void _heartbeat() {
    if (_closed) {
      return;
    }
    final elapsed = _clock.elapsedMilliseconds;
    if (elapsed - _stageAt >= 30000 && elapsed - _lastHeartbeat >= 30000) {
      _lastHeartbeat = elapsed;
      note(AnalysisReason.stillWaiting);
    }
  }

  Map<String, dynamic> _snapshot() => {
    'flowId': flowId,
    'mode': mode.wire,
    'stage': stage.wire,
    'sequence': _sequence,
    'startedAt': _startedAt.toUtc().toIso8601String(),
    'identityType': _identity.type,
    'isTest': _isTest,
    if (_identity.accountContext != null)
      'accountContext': _identity.accountContext,
  };
}
