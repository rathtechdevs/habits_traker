enum NeuroCoreStatus { checking, online, offline, loadingModel, warmingUp }

class AIState {
  final NeuroCoreStatus status;
  final String? errorMessage;
  final bool isLoading;
  final String activeModel;

  const AIState({
    this.status = NeuroCoreStatus.checking,
    this.errorMessage,
    this.isLoading = false,
    this.activeModel = 'phi',
  });

  AIState copyWith({
    NeuroCoreStatus? status,
    String? errorMessage,
    bool? isLoading,
    String? activeModel,
  }) {
    return AIState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
      activeModel: activeModel ?? this.activeModel,
    );
  }
}
