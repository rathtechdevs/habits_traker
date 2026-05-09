import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/user_model.dart';
import '../../../providers/tech_tree_provider.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../../core/theme/app_theme.dart';

class TechTreeScreen extends ConsumerWidget {
  const TechTreeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final techTreeState = ref.watch(techTreeViewModelProvider);
    final techTreeNotifier = ref.read(techTreeViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text(
          'SYNAPTIC TECH TREE',
          style: TextStyle(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primaryColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.toll, color: AppTheme.primaryColor, size: 18),
                const SizedBox(width: 6),
                Text(
                  '${user?.credits ?? 0} N-CRED',
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CHOOSE YOUR EVOLUTION PATH',
              style: TextStyle(
                color: AppTheme.secondaryTextColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2),
            const SizedBox(height: 16),
            _buildBranchSection(
              context,
              ref,
              title: '🧠 Cortex Matrix (Intellect)',
              color: const Color(0xFF00FFFF),
              category: 'cortex',
              nodes: techTreeState.nodes.where((n) => n.category == 'cortex').toList(),
              user: user,
              techTreeNotifier: techTreeNotifier,
            ),
            const SizedBox(height: 24),
            _buildBranchSection(
              context,
              ref,
              title: '💪 Bio-Soma Core (Fitness)',
              color: const Color(0xFFFF00FF),
              category: 'biosoma',
              nodes: techTreeState.nodes.where((n) => n.category == 'biosoma').toList(),
              user: user,
              techTreeNotifier: techTreeNotifier,
            ),
            const SizedBox(height: 24),
            _buildBranchSection(
              context,
              ref,
              title: '🧘 Zen Neural Link (Mental)',
              color: const Color(0xFF00FF41),
              category: 'zen',
              nodes: techTreeState.nodes.where((n) => n.category == 'zen').toList(),
              user: user,
              techTreeNotifier: techTreeNotifier,
            ),
            const SizedBox(height: 24),
            _buildBranchSection(
              context,
              ref,
              title: '🤝 Social Synapse (Productivity)',
              color: const Color(0xFFFFCC00),
              category: 'social',
              nodes: techTreeState.nodes.where((n) => n.category == 'social').toList(),
              user: user,
              techTreeNotifier: techTreeNotifier,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchSection(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required Color color,
    required String category,
    required List<TechTreeNode> nodes,
    required UserModel? user,
    required TechTreeViewModel techTreeNotifier,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 24,
              color: color,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: nodes.length,
          itemBuilder: (context, index) {
            final node = nodes[index];
            final isUnlocked = user?.unlockedNodes.contains(node.id) ?? false;
            final isParentUnlocked = node.parentId == null || (user?.unlockedNodes.contains(node.parentId) ?? false);
            final isLockReady = !isUnlocked && isParentUnlocked;
            final isLocked = !isUnlocked && !isParentUnlocked;

            return _buildNodeCard(
              context,
              node: node,
              color: color,
              isUnlocked: isUnlocked,
              isLockReady: isLockReady,
              isLocked: isLocked,
              user: user,
              techTreeNotifier: techTreeNotifier,
            );
          },
        ),
      ],
    );
  }

  Widget _buildNodeCard(
    BuildContext context, {
    required TechTreeNode node,
    required Color color,
    required bool isUnlocked,
    required bool isLockReady,
    required bool isLocked,
    required UserModel? user,
    required TechTreeViewModel techTreeNotifier,
  }) {
    Color cardBorderColor = Colors.white10;
    if (isUnlocked) cardBorderColor = color;
    if (isLockReady) cardBorderColor = color.withOpacity(0.4);

    return InkWell(
      onTap: () {
        _showNodeDetails(
          context,
          node: node,
          color: color,
          isUnlocked: isUnlocked,
          isLockReady: isLockReady,
          isLocked: isLocked,
          user: user,
          techTreeNotifier: techTreeNotifier,
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUnlocked ? color.withOpacity(0.05) : const Color(0xFF151515),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor, width: isUnlocked ? 2 : 1),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(
              opacity: isLocked ? 0.3 : 1.0,
              child: Text(
                node.icon,
                style: const TextStyle(fontSize: 28),
              ),
            ),
            const SizedBox(height: 8),
            Opacity(
              opacity: isLocked ? 0.3 : 1.0,
              child: Text(
                node.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.primaryTextColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 6),
            if (isUnlocked)
              Text(
                'UNLOCKED',
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              )
            else if (isLockReady)
              Text(
                '${node.cost} CRED',
                style: const TextStyle(
                  color: AppTheme.secondaryTextColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              const Icon(Icons.lock, color: Colors.white24, size: 14),
          ],
        ),
      ).animate(target: isUnlocked ? 1 : 0).shimmer(color: color.withOpacity(0.3)),
    );
  }

  void _showNodeDetails(
    BuildContext context, {
    required TechTreeNode node,
    required Color color,
    required bool isUnlocked,
    required bool isLockReady,
    required bool isLocked,
    required UserModel? user,
    required TechTreeViewModel techTreeNotifier,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF121212),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: color, width: 2),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    node.icon,
                    style: const TextStyle(fontSize: 36),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          node.title,
                          style: const TextStyle(
                            color: AppTheme.primaryTextColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          node.category.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                node.description,
                style: const TextStyle(
                  color: AppTheme.secondaryTextColor,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (isUnlocked)
                    const Text(
                      'STATUS: EVOLVED',
                      style: TextStyle(
                        color: AppTheme.primaryTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else if (isLocked)
                    const Row(
                      children: [
                        Icon(Icons.lock, color: AppTheme.errorColor, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'REQUIRES PREVIOUS NODE',
                          style: TextStyle(
                            color: AppTheme.errorColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      'COST: ${node.cost} N-CREDITS',
                      style: const TextStyle(
                        color: AppTheme.primaryTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (isLockReady)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        final success = techTreeNotifier.unlockNode(node.id);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: success ? color : AppTheme.errorColor,
                            content: Text(
                              success
                                  ? 'SYNAPTIC LINK ESTABLISHED: ${node.title} UNLOCKED!'
                                  : 'ERROR: INSUFFICIENT N-CREDITS!',
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'INITIALIZE LINK',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
