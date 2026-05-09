import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../tasks/viewmodels/task_viewmodel.dart';
import '../../../services/speech_service.dart';

enum DuelState { idle, scanning, found, active, completed }

class OpponentModel {
  final String name;
  final int level;
  final double progress;
  final String avatarAsset;

  const OpponentModel({
    required this.name,
    required this.level,
    this.progress = 0.0,
    required this.avatarAsset,
  });

  OpponentModel copyWith({
    String? name,
    int? level,
    double? progress,
    String? avatarAsset,
  }) {
    return OpponentModel(
      name: name ?? this.name,
      level: level ?? this.level,
      progress: progress ?? this.progress,
      avatarAsset: avatarAsset ?? this.avatarAsset,
    );
  }
}

class CyberDuelState {
  final DuelState duelState;
  final int wager;
  final OpponentModel? opponent;
  final double playerProgress;
  final String? resultMessage;

  const CyberDuelState({
    this.duelState = DuelState.idle,
    this.wager = 50,
    this.opponent,
    this.playerProgress = 0.0,
    this.resultMessage,
  });

  CyberDuelState copyWith({
    DuelState? duelState,
    int? wager,
    OpponentModel? opponent,
    double? playerProgress,
    String? resultMessage,
  }) {
    return CyberDuelState(
      duelState: duelState ?? this.duelState,
      wager: wager ?? this.wager,
      opponent: opponent ?? this.opponent,
      playerProgress: playerProgress ?? this.playerProgress,
      resultMessage: resultMessage ?? this.resultMessage,
    );
  }
}

class CyberDuelingViewModel extends StateNotifier<CyberDuelState> {
  final Ref _ref;
  Timer? _opponentProgressTimer;

  CyberDuelingViewModel(this._ref) : super(const CyberDuelState());

  void setWager(int amount) {
    if (state.duelState != DuelState.idle) return;
    state = state.copyWith(wager: amount);
  }

  void startScanning() {
    state = state.copyWith(duelState: DuelState.scanning, resultMessage: null);
    SpeechService().speak("Scanning local mesh network for active neural nodes...");

    // Simulate scanning for 3.5 seconds before finding a competitor
    Future.delayed(const Duration(milliseconds: 3500), () {
      final opponents = [
        const OpponentModel(name: "CYBER_SHADOW_99", level: 14, avatarAsset: "shadow"),
        const OpponentModel(name: "NEURAL_RAIDER", level: 9, avatarAsset: "raider"),
        const OpponentModel(name: "VECTOR_KID", level: 12, avatarAsset: "vector"),
      ]..shuffle();

      state = state.copyWith(
        duelState: DuelState.found,
        opponent: opponents.first,
      );

      SpeechService().speak("Neural link established with opponent: ${opponents.first.name}. Place your wager to engage.");
    });
  }

  void startDuel() {
    final user = _ref.read(currentUserProvider);
    if (user == null || user.credits < state.wager) {
      SpeechService().speak("Insufficient synaptic credits to place this wager.");
      return;
    }

    // Deduct wager initially
    _ref.read(authViewModelProvider.notifier).updateUser(
      user.copyWith(credits: user.credits - state.wager),
    );

    state = state.copyWith(duelState: DuelState.active, playerProgress: 0.0);
    SpeechService().speak("Duel engaged! Complete your daily checklist to push your synaptic progress.");

    // Simulate real-time rival completion progress increments in the background
    _opponentProgressTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (state.duelState != DuelState.active || state.opponent == null) {
        timer.cancel();
        return;
      }

      final nextProgress = state.opponent!.progress + 0.2;
      
      if (nextProgress >= 1.0) {
        timer.cancel();
        _resolveDuel(playerWon: false);
      } else {
        state = state.copyWith(
          opponent: state.opponent!.copyWith(progress: nextProgress),
        );
        // FRIDAY dynamic coaching comment
        if (nextProgress > state.playerProgress) {
          SpeechService().speak("Rival ${state.opponent!.name} is pulling ahead. Complete your tasks immediately!");
        }
      }
    });
  }

  void updatePlayerProgress(double progress) {
    if (state.duelState != DuelState.active) return;

    state = state.copyWith(playerProgress: progress);

    if (progress >= 1.0) {
      _opponentProgressTimer?.cancel();
      _resolveDuel(playerWon: true);
    }
  }

  void _resolveDuel({required bool playerWon}) {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;

    if (playerWon) {
      final reward = state.wager * 2;
      _ref.read(authViewModelProvider.notifier).updateUser(
        user.copyWith(credits: user.credits + reward),
      );
      state = state.copyWith(
        duelState: DuelState.completed,
        resultMessage: "VICTORY! You completed your habits first. Awarded +$reward N-Credits!",
      );
      SpeechService().speak("Discipline duel won! Wager doubled. Excellent performance.");
    } else {
      state = state.copyWith(
        duelState: DuelState.completed,
        resultMessage: "DEFEAT! ${state.opponent?.name} outpaced your discipline today.",
      );
      SpeechService().speak("Discipline duel lost. Your wager has been collected by the rival.");
    }
  }

  void resetDuel() {
    _opponentProgressTimer?.cancel();
    state = const CyberDuelState();
  }

  @override
  void dispose() {
    _opponentProgressTimer?.cancel();
    super.dispose();
  }
}

final cyberDuelingViewModelProvider =
    StateNotifierProvider<CyberDuelingViewModel, CyberDuelState>((ref) {
      return CyberDuelingViewModel(ref);
    });
