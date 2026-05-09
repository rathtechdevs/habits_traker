import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_state.dart';
import '../services/ai_service.dart';

class AIProviderViewModel extends StateNotifier<AIState> {
  final AIService _aiService = AIService();

  AIProviderViewModel() : super(const AIState()) {
    initializeCore();
  }

  Future<void> initializeCore() async {
    state = state.copyWith(status: NeuroCoreStatus.checking, isLoading: true, errorMessage: null);

    // 1. Detect whether local Ollama engine is active
    final connected = await _aiService.checkOllamaConnection();
    if (!connected) {
      state = state.copyWith(
        status: NeuroCoreStatus.offline,
        isLoading: false,
        errorMessage: 'Ollama is not running. Launch Ollama application.',
      );
      return;
    }

    // 2. Verify 'phi' model is pulled and available
    state = state.copyWith(status: NeuroCoreStatus.loadingModel);
    final modelAvailable = await _aiService.verifyModelAvailable(state.activeModel);
    
    if (!modelAvailable) {
      state = state.copyWith(
        status: NeuroCoreStatus.offline,
        isLoading: false,
        errorMessage: "Model '${state.activeModel}' not detected. Run 'ollama pull ${state.activeModel}' in powershell.",
      );
      return;
    }

    // 3. Warm up the model silently in VRAM/RAM
    state = state.copyWith(status: NeuroCoreStatus.warmingUp);
    final warmedUp = await _aiService.warmupModel(state.activeModel);

    if (warmedUp) {
      state = state.copyWith(status: NeuroCoreStatus.online, isLoading: false);
    } else {
      state = state.copyWith(
        status: NeuroCoreStatus.offline,
        isLoading: false,
        errorMessage: 'Thermal warmup failed. Please try again.',
      );
    }
  }

  Future<void> retry() async {
    await initializeCore();
  }
}

final aiProvider = StateNotifierProvider<AIProviderViewModel, AIState>((ref) {
  return AIProviderViewModel();
});
