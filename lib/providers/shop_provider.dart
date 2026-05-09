import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../features/auth/viewmodels/auth_viewmodel.dart';

class ShopItem {
  final String id;
  final String name;
  final String slot; // 'Ocular', 'Integumentary', 'Circulatory', 'Neural Link', 'Organ'
  final int cost;
  final String description;
  final String icon;

  const ShopItem({
    required this.id,
    required this.name,
    required this.slot,
    required this.cost,
    required this.description,
    required this.icon,
  });
}

final defaultShopItems = [
  const ShopItem(id: 'kiroshi', name: 'Kiroshi Focus Array', slot: 'Ocular', cost: 350, description: 'Grants +10% XP bonus on all reading and study habits.', icon: '👁️'),
  const ShopItem(id: 'subdermal', name: 'Subdermal Armor v1', slot: 'Integumentary', cost: 500, description: 'Protects streaks from being broken for 1 day per week.', icon: '🛡️'),
  const ShopItem(id: 'adrenaline', name: 'Adrenaline Booster', slot: 'Circulatory', cost: 650, description: 'Grants 2x N-Credits for 2 hours after activated (24h cooldown).', icon: '💉'),
  const ShopItem(id: 'synaccelerator', name: 'Synaptic Accelerator', slot: 'Neural Link', cost: 800, description: 'Halves the time needed to complete mental habits.', icon: '⚡'),
  const ShopItem(id: 'nanite', name: 'Nanite Bio-Healer', slot: 'Organ', cost: 1000, description: 'Restores a broken streak up to 3 days retrospectively.', icon: '🩺'),
];

class ShopState {
  final List<ShopItem> items;
  final String? errorMessage;

  const ShopState({
    this.items = const [],
    this.errorMessage,
  });

  ShopState copyWith({
    List<ShopItem>? items,
    String? errorMessage,
  }) {
    return ShopState(
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ShopViewModel extends StateNotifier<ShopState> {
  final Ref _ref;

  ShopViewModel(this._ref) : super(ShopState(items: defaultShopItems));

  bool purchaseAugment(String itemId) {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      state = state.copyWith(errorMessage: 'User not logged in');
      return false;
    }

    final item = state.items.firstWhere((i) => i.id == itemId);
    if (user.credits < item.cost) {
      state = state.copyWith(errorMessage: 'Insufficient N-Credits');
      return false;
    }

    if (user.activeAugments.contains(itemId)) {
      state = state.copyWith(errorMessage: 'Augment already installed');
      return false;
    }

    final updatedUser = user.installAugment(itemId, item.cost);
    _ref.read(authViewModelProvider.notifier).updateUser(updatedUser);
    
    state = state.copyWith(errorMessage: null);
    return true;
  }
}

final shopViewModelProvider = StateNotifierProvider<ShopViewModel, ShopState>((ref) {
  return ShopViewModel(ref);
});
