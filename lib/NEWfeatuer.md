# NeuroHabit: Synaptic Tech Tree & Neuro-Augment Shop (Feature Specification)

## 🌌 Feature Overview
To fully capitalize on the **Cyberpunk/Neon theme** and the existing **gamification elements** (Leveling & XP) of NeuroHabit, we propose introducing the **Synaptic Tech Tree & Neuro-Augment Shop**. 

Instead of just accumulating XP and watching a level number rise, users will earn **Synaptic Credits (N-Credits)** for completing habits, maintaining streaks, and conquering weekly challenges. They can spend these credits in a virtual **Neuro-Augment Shop** to "install" high-tech neural implants, or invest them in a branched **Synaptic Tech Tree** representing different real-world self-improvement domains. Unlocking these nodes provides tangible app perks, theme customizations, and enhanced AI coaching.

---

## 🪙 1. The Neuro-Economy (N-Credits)
We introduce **N-Credits (Neuro-Credits)** as the primary spendable currency of the NeuroHabit system.

### Earning Mechanism
* **Habit Completion:** `+10 N-Credits`
* **Daily Streak Maintained:** `+5 N-Credits` per active streak day (capped at `+50` daily)
* **Level Up:** `+100 N-Credits` per level gained
* **Weekly Challenge Victory:** `+150 N-Credits`
* **Perfect Day (100% Tasks Completed):** `+50 N-Credits` bonus

---

## 🧬 2. The Synaptic Tech Tree
The Tech Tree is a visual representation of the user’s self-improvement journey, categorized into four core neural paths:

```mermaid
graph TD
    Root[Synaptic Core Level 1] --> C[Cortex Matrix]
    Root --> B[Bio-Soma Core]
    Root --> Z[Zen Neural Link]
    Root --> S[Social Synapse]

    subgraph Cortex Matrix (Mental focus & learning)
        C --> C1[Focus Buffer v1.0]
        C1 --> C2[Memory Matrix]
        C2 --> C3[Cognitive Overdrive]
    end

    subgraph Bio-Soma Core (Health & fitness)
        B --> B1[Myo-Fiber Stim]
        B1 --> B2[Kineti-Core]
        B2 --> B3[Bio-Soma Overload]
    end

    subgraph Zen Neural Link (Mindfulness & sleep)
        Z --> Z1[Serotonin Tuner]
        Z1 --> Z2[Delta Wave Sync]
        Z2 --> Z3[Transcendent Core]
    end

    subgraph Social Synapse (Connections & productivity)
        S --> S1[Empathy Filter]
        S1 --> S2[Charisma Array]
        S2 --> S3[Hivemind Processor]
    end
```

### Path Descriptions & Node Perks
1. **Cortex Matrix (Intellectual & Professional)**
   * *Focus Buffer v1.0:* Decreases distraction score. Unlocks custom "Focus Mode" timer aesthetics.
   * *Memory Matrix:* Habits in this path grant `+15%` more XP.
   * *Cognitive Overdrive:* Unlocks the premium "Deep Tech" app font and visual scheme.
2. **Bio-Soma Core (Physical Fitness & Health)**
   * *Myo-Fiber Stim:* Unlocks physical activity streaks widgets on the dashboard.
   * *Kineti-Core:* Reduces streak decay. Gives you a 12-hour grace period before a streak resets.
   * *Bio-Soma Overload:* Unlocks custom glowing fitness badges and neon widgets.
3. **Zen Neural Link (Mental Wellness & Rest)**
   * *Serotonin Tuner:* Unlocks the customized "Nocturnal Glow" ambient background.
   * *Delta Wave Sync:* Unlocks specialized breathing guides with reactive neon haptics.
   * *Transcendent Core:* Enables deep sleep tracking integration and custom sleep AI suggestions.
4. **Social Synapse (Relationships & Habit Sharing)**
   * *Empathy Filter:* Custom emotes and social sharing templates in futuristic styling.
   * *Charisma Array:* Double XP on weekends for all completed social habits.
   * *Hivemind Processor:* Unlocks local network peer-to-peer habit dueling.

---

## 🛒 3. The Neuro-Augment Shop
A fully interactive store front where users exchange N-Credits for premium cybernetic implants that grant active and passive boosts.

| Augment Name | Cyberware Slot | N-Credit Cost | Passive / Active Benefit | Visual Reward |
| :--- | :---: | :---: | :--- | :--- |
| **Kiroshi Focus Array** | Ocular Implant | `350` | `+10%` XP on all reading and study habits | Holographic ocular overlay on the dashboard avatar |
| **Subdermal Armor v1** | Integumentary | `500` | Protects streaks from being broken for 1 day per week | Sleek metallic border animations on cards |
| **Adrenaline Booster** | Circulatory | `650` | Grants `2x N-Credits` for 2 hours after activated (24h cooldown) | Pulsing neon red card background during booster |
| **Synaptic Accelerator** | Neural Link | `800` | Halves the time needed to complete mental habits | Cyber-breeze micro-animations on completed checkboxes |
| **Nanite Bio-Healer** | Organ | `1000` | Restores a broken streak up to 3 days retrospectively | Full gold-cyan cybernetic screen border effects |

---

## 🛠️ 4. Technical Architecture & Modifications

### A. Model Updates
We will add `credits`, `unlockedNodes`, `activeAugments`, and `boosterExpiresAt` to `UserModel`:

```dart
// lib/models/user_model.dart (Proposed Extension)
class UserModel {
  // Existing fields...
  final int credits;
  final List<String> unlockedNodes;
  final List<String> activeAugments;
  final DateTime? boosterExpiresAt;

  // New CopyWith & serialization logic to support N-Credits and Augments...
}
```

### B. State Management (Riverpod)
We will introduce `ShopViewModel` and `TechTreeViewModel` providers:

```dart
// lib/providers/shop_provider.dart (Proposed)
final shopViewModelProvider = StateNotifierProvider<ShopViewModel, ShopState>((ref) {
  return ShopViewModel(ref);
});

// lib/providers/tech_tree_provider.dart (Proposed)
final techTreeViewModelProvider = StateNotifierProvider<TechTreeViewModel, TechTreeState>((ref) {
  return TechTreeViewModel(ref);
});
```

### C. Visual Upgrades & Custom Theme Variants
Unlocking rewards via the Shop/Tech Tree updates `AppTheme` parameters. We will expand `AppTheme` to support multiple theme profiles loaded from `UserModel.preferences`:
* **Cyberpunk Classic** (Current Cyan/Magenta/Dark Blue)
* **Vaporwave Dream** (Violet/Pink/Teal)
* **The Matrix Core** (Neon Green/Black/Dark Green)
* **Solar Flare** (Orange/Gold/Deep Charcoal)

---

## 🤖 5. AI Service Integration
Our mock/real `AIService` will be upgraded to incorporate the Tech Tree status:
1. **Tech Tree Recommendations:** `generateHabitRecommendation` will suggest habits specifically aligned with the next unlockable node on the user’s chosen path (e.g., "Complete 2 fitness habits to unlock the Myo-Fiber Stim node!").
2. **Augment Suggestions:** `generateDailySuggestion` will advise when to activate boosters (e.g., "You have 3 habits pending. Activating your Adrenaline Booster now will yield an extra 30 N-Credits!").

---

## 🚀 6. Next Steps
1. **Database Schema:** Update Firestore models (or mock services) to track credits and active augment arrays.
2. **Tech Tree Screen:** Create `lib/features/stats/views/tech_tree_screen.dart` featuring a custom-drawn canvas or animated grid representing the synapse pathways.
3. **Augment Shop Screen:** Create `lib/features/stats/views/shop_screen.dart` utilizing horizontal sliding cards with glassmorphism overlays to purchase augments.
