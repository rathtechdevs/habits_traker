import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../features/auth/viewmodels/auth_viewmodel.dart';

class TechTreeNode {
  final String id;
  final String title;
  final String description;
  final int cost;
  final String category; // 'cortex', 'biosoma', 'zen', 'social'
  final String icon;
  final String? parentId;

  const TechTreeNode({
    required this.id,
    required this.title,
    required this.description,
    required this.cost,
    required this.category,
    required this.icon,
    this.parentId,
  });
}

final defaultNodes = [
  const TechTreeNode(id: 'C1', title: 'Focus Buffer v1.0', description: 'Decreases distraction score. Unlocks focus timer styles.', cost: 150, category: 'cortex', icon: '🧠'),
  const TechTreeNode(id: 'C2', title: 'Memory Matrix', description: 'Mental habits grant +15% more XP.', cost: 300, category: 'cortex', icon: '💾', parentId: 'C1'),
  const TechTreeNode(id: 'C3', title: 'Cognitive Overdrive', description: 'Unlocks Deep Tech app theme font and style.', cost: 500, category: 'cortex', icon: '⚡', parentId: 'C2'),
  
  const TechTreeNode(id: 'B1', title: 'Myo-Fiber Stim', description: 'Unlocks physical activity widgets on dashboard.', cost: 150, category: 'biosoma', icon: '💪'),
  const TechTreeNode(id: 'B2', title: 'Kineti-Core', description: 'Provides streak decay protection.', cost: 300, category: 'biosoma', icon: '🔋', parentId: 'B1'),
  const TechTreeNode(id: 'B3', title: 'Bio-Soma Overload', description: 'Unlocks custom glowing fitness badges and widgets.', cost: 500, category: 'biosoma', icon: '🔥', parentId: 'B2'),
  
  const TechTreeNode(id: 'Z1', title: 'Serotonin Tuner', description: 'Unlocks Nocturnal Glow ambient background.', cost: 150, category: 'zen', icon: '🧘'),
  const TechTreeNode(id: 'Z2', title: 'Delta Wave Sync', description: 'Unlocks breathing guides with reactive neon haptics.', cost: 300, category: 'zen', icon: '🌊', parentId: 'Z1'),
  const TechTreeNode(id: 'Z3', title: 'Transcendent Core', description: 'Enables deep sleep tracking integration.', cost: 500, category: 'zen', icon: '🌌', parentId: 'Z2'),
  
  const TechTreeNode(id: 'S1', title: 'Empathy Filter', description: 'Custom emotes and social sharing templates.', cost: 150, category: 'social', icon: '🤝'),
  const TechTreeNode(id: 'S2', title: 'Charisma Array', description: 'Double XP on weekends.', cost: 300, category: 'social', icon: '✨', parentId: 'S1'),
  const TechTreeNode(id: 'S3', title: 'Hivemind Processor', description: 'Unlocks local network habit dueling.', cost: 500, category: 'social', icon: '🐝', parentId: 'S2'),
];

class TechTreeState {
  final List<TechTreeNode> nodes;
  final String? errorMessage;

  const TechTreeState({
    this.nodes = const [],
    this.errorMessage,
  });

  TechTreeState copyWith({
    List<TechTreeNode>? nodes,
    String? errorMessage,
  }) {
    return TechTreeState(
      nodes: nodes ?? this.nodes,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class TechTreeViewModel extends StateNotifier<TechTreeState> {
  final Ref _ref;

  TechTreeViewModel(this._ref) : super(TechTreeState(nodes: defaultNodes));

  bool unlockNode(String nodeId) {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      state = state.copyWith(errorMessage: 'User not logged in');
      return false;
    }

    final node = state.nodes.firstWhere((n) => n.id == nodeId);
    if (user.credits < node.cost) {
      state = state.copyWith(errorMessage: 'Insufficient N-Credits');
      return false;
    }

    if (node.parentId != null && !user.unlockedNodes.contains(node.parentId)) {
      state = state.copyWith(errorMessage: 'Parent node is locked');
      return false;
    }

    final updatedUser = user.unlockNode(nodeId, node.cost);
    _ref.read(authViewModelProvider.notifier).updateUser(updatedUser);
    
    state = state.copyWith(errorMessage: null);
    return true;
  }
}

final techTreeViewModelProvider = StateNotifierProvider<TechTreeViewModel, TechTreeState>((ref) {
  return TechTreeViewModel(ref);
});
