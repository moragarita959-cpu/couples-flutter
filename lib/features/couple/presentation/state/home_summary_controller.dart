import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../countdown/domain/entities/countdown_event.dart';
import '../../../countdown/domain/usecases/get_events.dart';
import '../../../distance/domain/usecases/disable_distance.dart';
import '../../../distance/domain/usecases/enable_distance.dart';
import '../../../distance/domain/usecases/get_distance_info.dart';
import '../../../poke/domain/usecases/get_last_poke.dart';
import '../../../poke/domain/usecases/get_poke_events.dart';
import '../../../poke/domain/usecases/send_poke.dart';
import '../../domain/usecases/evaluate_interaction_quality.dart';
import 'home_summary_vm.dart';

class HomeSummaryController extends StateNotifier<HomeSummaryVm> {
  HomeSummaryController(
    this._getEvents,
    this._getDistanceInfo,
    this._enableDistance,
    this._disableDistance,
    this._getLastPoke,
    this._getPokeEvents,
    this._sendPoke,
    this._chatRepository,
    this._evaluateInteractionQuality,
    this._getCountdownLoveDays,
    this._resolveCurrentUserId,
    this._resolveCoupleIdentity,
  ) : super(const HomeSummaryVm.initial()) {
    load();
  }

  final GetEvents _getEvents;
  final GetDistanceInfo _getDistanceInfo;
  final EnableDistance _enableDistance;
  final DisableDistance _disableDistance;
  final GetLastPoke _getLastPoke;
  final GetPokeEvents _getPokeEvents;
  final SendPoke _sendPoke;
  final ChatRepository _chatRepository;
  final EvaluateInteractionQuality _evaluateInteractionQuality;
  final int Function() _getCountdownLoveDays;
  final String? Function() _resolveCurrentUserId;
  final String Function() _resolveCoupleIdentity;

  static final DateTime _fallbackLoveStart = DateTime(2024, 1, 1);

  Future<void> load() async {
    try {
      final events = await _getEvents();
      final distanceInfo = await _getDistanceInfo();
      final lastPoke = await _getLastPoke();
      final currentUserId = _resolveCurrentUserId();
      final chatMessages = currentUserId == null || currentUserId.isEmpty
          ? const <ChatMessage>[]
          : await _chatRepository.getMessages(currentUserId: currentUserId);
      final chatStats = currentUserId == null || currentUserId.isEmpty
          ? null
          : await _chatRepository.getChatStats(currentUserId: currentUserId);
      final pokeEvents = await _getPokeEvents();

      final now = DateTime.now();
      final interactionSummary = _evaluateInteractionQuality(
        now: now,
        chatMessages: chatMessages,
        pokeEvents: pokeEvents,
      );
      final loveDays = _resolveLoveDays(now);
      final nextEvent = _pickNearestEvent(events, now);

      state = state.copyWith(
        today: now,
        coupleIdentity: _resolveCoupleIdentity(),
        loveDays: loveDays,
        todayInteractionCount: interactionSummary.todayInteractionCount,
        todayPokeCount: interactionSummary.todayPokeCount,
        todayQuality: interactionSummary.todayQuality,
        todayIsEffective: interactionSummary.todayIsEffective,
        effectiveStreakDays: interactionSummary.effectiveStreakDays,
        achievedMilestone: interactionSummary.achievedMilestone,
        nextMilestone: interactionSummary.nextMilestone,
        recent7DaysMeInitiativeCount:
            interactionSummary.recent7DaysMeInitiativeCount,
        recent7DaysPartnerInitiativeCount:
            interactionSummary.recent7DaysPartnerInitiativeCount,
        meActiveRatio: chatStats?.meInitiativeRatio ?? 0,
        partnerActiveRatio: chatStats?.partnerInitiativeRatio ?? 0,
        recent7DaysDominantTimeBucket:
            interactionSummary.recent7DaysDominantTimeBucket,
        recent7DaysInteractionCount:
            interactionSummary.recent7DaysInteractionCount,
        totalChatCharacterCount: chatStats?.totalCharacterCount ?? 0,
        isDistanceEnabled: distanceInfo.isEnabled,
        distanceKm: _parseDistanceKm(distanceInfo.distanceText),
        lastPokeTime: lastPoke?.createdAt,
        nextEvent: nextEvent,
        isPoking: false,
        justPoked: false,
        errorMessage: null,
      );
    } catch (_) {
      state = state.copyWith(
        errorMessage: '\u9996\u9875\u6570\u636e\u52a0\u8f7d\u5931\u8d25',
      );
    }
  }

  Future<void> toggleDistance() async {
    try {
      final info = state.isDistanceEnabled
          ? await _disableDistance()
          : await _enableDistance();

      state = state.copyWith(
        isDistanceEnabled: info.isEnabled,
        distanceKm: _parseDistanceKm(info.distanceText),
        errorMessage: null,
      );
    } catch (_) {
      state = state.copyWith(
        errorMessage: '\u8ddd\u79bb\u72b6\u6001\u66f4\u65b0\u5931\u8d25',
      );
    }
  }

  Future<void> sendPoke() async {
    state = state.copyWith(
      isPoking: true,
      justPoked: false,
      errorMessage: null,
    );

    try {
      final event = await _sendPoke();
      final now = DateTime.now();
      final currentUserId = _resolveCurrentUserId();
      final chatMessages = currentUserId == null || currentUserId.isEmpty
          ? const <ChatMessage>[]
          : await _chatRepository.getMessages(currentUserId: currentUserId);
      final chatStats = currentUserId == null || currentUserId.isEmpty
          ? null
          : await _chatRepository.getChatStats(currentUserId: currentUserId);
      final pokeEvents = await _getPokeEvents();
      final interactionSummary = _evaluateInteractionQuality(
        now: now,
        chatMessages: chatMessages,
        pokeEvents: pokeEvents,
      );

      state = state.copyWith(
        today: now,
        isPoking: false,
        justPoked: true,
        lastPokeTime: event.createdAt,
        todayInteractionCount: interactionSummary.todayInteractionCount,
        todayPokeCount: interactionSummary.todayPokeCount,
        todayQuality: interactionSummary.todayQuality,
        todayIsEffective: interactionSummary.todayIsEffective,
        effectiveStreakDays: interactionSummary.effectiveStreakDays,
        achievedMilestone: interactionSummary.achievedMilestone,
        nextMilestone: interactionSummary.nextMilestone,
        recent7DaysMeInitiativeCount:
            interactionSummary.recent7DaysMeInitiativeCount,
        recent7DaysPartnerInitiativeCount:
            interactionSummary.recent7DaysPartnerInitiativeCount,
        meActiveRatio: chatStats?.meInitiativeRatio ?? state.meActiveRatio,
        partnerActiveRatio:
            chatStats?.partnerInitiativeRatio ?? state.partnerActiveRatio,
        recent7DaysDominantTimeBucket:
            interactionSummary.recent7DaysDominantTimeBucket,
        recent7DaysInteractionCount:
            interactionSummary.recent7DaysInteractionCount,
        totalChatCharacterCount:
            chatStats?.totalCharacterCount ?? state.totalChatCharacterCount,
        errorMessage: null,
      );

      await Future<void>.delayed(const Duration(milliseconds: 900));
      state = state.copyWith(justPoked: false, errorMessage: null);
    } catch (_) {
      state = state.copyWith(
        isPoking: false,
        justPoked: false,
        errorMessage:
            '\u6233\u4e00\u4e0b\u5931\u8d25\uff0c\u8bf7\u7a0d\u540e\u518d\u8bd5',
      );
    }
  }

  int _resolveLoveDays(DateTime now) {
    final fromCountdown = _getCountdownLoveDays();
    if (fromCountdown > 0) {
      return fromCountdown;
    }
    final today = DateTime(now.year, now.month, now.day);
    return today.difference(_fallbackLoveStart).inDays;
  }

  CountdownEvent? _pickNearestEvent(List<CountdownEvent> events, DateTime now) {
    if (events.isEmpty) {
      return null;
    }

    final today = _dateOnly(now);
    final sorted = List<CountdownEvent>.from(events)
      ..sort((a, b) {
        final ad = _dateOnly(a.date).difference(today).inDays;
        final bd = _dateOnly(b.date).difference(today).inDays;
        return ad.compareTo(bd);
      });

    for (final event in sorted) {
      final diff = _dateOnly(event.date).difference(today).inDays;
      if (diff >= 0) {
        return event;
      }
    }
    return sorted.first;
  }

  double? _parseDistanceKm(String? rawText) {
    if (rawText == null || rawText.trim().isEmpty) {
      return null;
    }
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(rawText);
    if (match == null) {
      return null;
    }
    return double.tryParse(match.group(1)!);
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }
}
