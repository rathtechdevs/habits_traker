import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../viewmodels/analytics_viewmodel.dart';
import '../viewmodels/behavior_analysis_viewmodel.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../widgets/neon_button.dart';
import 'tech_tree_screen.dart';
import 'shop_screen.dart';
import '../../social/views/cyber_dueling_screen.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen>
    with TickerProviderStateMixin {
  late final AnimationController _animationController;
  late final TabController _tabController;
  String _activeFilter = 'Week';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.longAnimation,
      vsync: this,
    );
    _tabController = TabController(length: 3, vsync: this);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analyticsState = ref.watch(analyticsViewModelProvider);
    final performanceSummary = ref.watch(performanceSummaryProvider);
    final weeklyChartData = ref.watch(weeklyChartDataProvider);
    final monthlyChartData = ref.watch(monthlyChartDataProvider);
    final yearlyChartData = ref.watch(yearlyChartDataProvider);
    final achievementsProgress = ref.watch(achievementsProgressProvider);
    final motivationalInsights = ref.watch(motivationalInsightsProvider);

    // Listen for errors
    ref.listen<AnalyticsViewModelState>(analyticsViewModelProvider, (previous, next) {
      if (next.state == AnalyticsState.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        ref.read(analyticsViewModelProvider.notifier).clearError();
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.backgroundGradient,
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => ref.read(analyticsViewModelProvider.notifier).refresh(),
            color: AppTheme.primaryColor,
            child: Column(
              children: [
                // Header
                _buildHeader(),
                const SizedBox(height: 16),
                
                // Tab Bar
                _buildTabBar(),
                const SizedBox(height: 16),
                
                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(performanceSummary, motivationalInsights),
                      _buildChartsTab(weeklyChartData, monthlyChartData, yearlyChartData),
                      _buildAchievementsTab(achievementsProgress),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Statistics',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: AppTheme.primaryTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate(controller: _animationController).fadeIn(),
                    const SizedBox(height: 8),
                    Text(
                      'Track progress & unlock upgrades',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.secondaryTextColor,
                      ),
                    ).animate(controller: _animationController).fadeIn(
                      delay: const Duration(milliseconds: 200),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.account_tree_outlined, color: Color(0xFF00FFFF), size: 28),
                    tooltip: 'Synaptic Tech Tree',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const TechTreeScreen()),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined, color: Color(0xFFFF00FF), size: 28),
                    tooltip: 'Neuro-Augment Shop',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const ShopScreen()),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppTheme.primaryGradient,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        labelColor: AppTheme.backgroundColor,
        unselectedLabelColor: AppTheme.secondaryTextColor,
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Charts'),
          Tab(text: 'Achievements'),
        ],
      ),
    ).animate(controller: _animationController).fadeIn(
      delay: const Duration(milliseconds: 400),
    );
  }

  Widget _buildOverviewTab(Map<String, dynamic> summary, List<String> insights) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Discipline Score
          _buildDisciplineScore((summary['disciplineScore'] as num?)?.toDouble() ?? 0.0),
          const SizedBox(height: 24),
          
          // Neural Mesh Duel Launcher
          _buildDuelLauncherBanner(),
          const SizedBox(height: 24),
          
          // Stats Grid
          _buildStatsGrid(summary),
          const SizedBox(height: 24),

          // FRIDAY Behavior Recon Card
          _buildBehaviorAnalysisCard(),
          const SizedBox(height: 24),
          
          // Motivational Message
          _buildMotivationalCard(summary['motivationalMessage'] ?? '', insights),
          const SizedBox(height: 24),
          
          // Performance Highlights
          _buildPerformanceHighlights(summary),
        ],
      ),
    );
  }

  Widget _buildDuelLauncherBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B0C2B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.vaporwavePrimary.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.vaporwavePrimary.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white10,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.radar, color: AppTheme.vaporwavePrimary, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NEURAL MESH DUELING',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Challenge active neural nodes & double N-Credits',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CyberDuelingScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.vaporwavePrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('ENGAGE', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11)),
          ),
        ],
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 3.seconds);
  }

  Widget _buildBehaviorAnalysisCard() {
    final behaviorState = ref.watch(behaviorAnalysisViewModelProvider);

    if (behaviorState.isLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardColor.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.vaporwaveSecondary.withOpacity(0.15)),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AppTheme.vaporwaveSecondary),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B0C2B), // Deep glassmorphic purple
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.vaporwaveSecondary.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.vaporwaveSecondary.withOpacity(0.05),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology, color: AppTheme.vaporwavePrimary, size: 24),
              const SizedBox(width: 10),
              Text(
                'FRIDAY BEHAVIOR RECON',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh, color: AppTheme.vaporwaveSecondary, size: 18),
                onPressed: () => ref.read(behaviorAnalysisViewModelProvider.notifier).analyzeBehavior(),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),
          
          // Metrics Row
          Row(
            children: [
              // Procrastination Index
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PROCRASTINATION',
                      style: TextStyle(color: AppTheme.secondaryTextColor, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: behaviorState.procrastinationIndex,
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.vaporwavePrimary),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(behaviorState.procrastinationIndex * 100).toInt()}% Delay Rate',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              // Burnout Risk
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'BURNOUT RISK',
                      style: TextStyle(color: AppTheme.secondaryTextColor, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: behaviorState.burnoutRisk,
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.vaporwaveSecondary),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(behaviorState.burnoutRisk * 100).toInt()}% Risk Score',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Peak and Weak indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.wb_sunny_outlined, color: Colors.amber, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Peak Window: ${behaviorState.peakPerformanceHour.toString().padLeft(2, '0')}:00',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.bolt, color: AppTheme.errorColor, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Weak Energy: ${behaviorState.weakDay}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),

          // AI Recommendations list
          const Text(
            'ADAPTIVE INTELLIGENCE INSIGHTS',
            style: TextStyle(color: AppTheme.vaporwaveSecondary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          ...behaviorState.recommendations.map((rec) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('⚡ ', style: TextStyle(color: AppTheme.vaporwavePrimary, fontSize: 12)),
                Expanded(
                  child: Text(
                    rec,
                    style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }


  Widget _buildDisciplineScore(double score) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Discipline Score',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 16),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 120,
                width: 120,
                child: CircularProgressIndicator(
                  value: score / 100.0,
                  strokeWidth: 8,
                  backgroundColor: AppTheme.surfaceColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    score >= 80 ? AppTheme.successColor :
                    score >= 60 ? AppTheme.accentColor :
                    score >= 40 ? AppTheme.warningColor :
                    AppTheme.errorColor,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${score.toInt()}',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: AppTheme.primaryTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'out of 100',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ).animate(controller: _animationController).scale(
      duration: AppConstants.mediumAnimation,
      delay: const Duration(milliseconds: 600),
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> summary) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          'Current Streak',
          '${summary['currentStreak'] ?? 0}',
          Icons.local_fire_department,
          AppTheme.secondaryColor,
        ),
        _buildStatCard(
          'Best Streak',
          '${summary['bestStreak'] ?? 0}',
          Icons.emoji_events,
          AppTheme.warningColor,
        ),
        _buildStatCard(
          'Completion Rate',
          '${((summary['completionRate'] ?? 0.0) * 100).toInt()}%',
          Icons.trending_up,
          AppTheme.successColor,
        ),
        _buildStatCard(
          'Total XP',
          '${summary['totalXpEarned'] ?? 0}',
          Icons.star,
          AppTheme.accentColor,
        ),
        _buildStatCard(
          'Active Habits',
          '${summary['activeHabits'] ?? 0}',
          Icons.psychology,
          AppTheme.primaryColor,
        ),
        _buildStatCard(
          'Level',
          '${summary['currentLevel'] ?? 1}',
          Icons.military_tech,
          AppTheme.errorColor,
        ),
      ],
    ).animate(controller: _animationController).fadeIn(
      delay: const Duration(milliseconds: 800),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalCard(String message, List<String> insights) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.secondaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb,
                color: AppTheme.secondaryColor,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'AI Insights',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.secondaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.primaryTextColor,
              fontStyle: FontStyle.italic,
            ),
          ),
          if (insights.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...insights.map((insight) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.arrow_right,
                    color: AppTheme.accentColor,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      insight,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.secondaryTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ],
      ),
    ).animate(controller: _animationController).fadeIn(
      delay: const Duration(milliseconds: 1000),
    );
  }

  Widget _buildPerformanceHighlights(Map<String, dynamic> summary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance Highlights',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildHighlightRow(
            'Best Performance Day',
            summary['bestDay'] ?? 'No data',
            Icons.calendar_today,
            AppTheme.primaryColor,
          ),
          const SizedBox(height: 12),
          _buildHighlightRow(
            'Current Trend',
            _formatTrend(summary['trend'] ?? 'stable'),
            _getTrendIcon(summary['trend'] ?? 'stable'),
            _getTrendColor(summary['trend'] ?? 'stable'),
          ),
          const SizedBox(height: 12),
          _buildHighlightRow(
            'Tasks Completed',
            '${summary['totalTasksCompleted'] ?? 0}',
            Icons.check_circle,
            AppTheme.successColor,
          ),
        ],
      ),
    ).animate(controller: _animationController).fadeIn(
      delay: const Duration(milliseconds: 1200),
    );
  }

  Widget _buildHighlightRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Text(
          '$label:',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.secondaryTextColor,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildChartsTab(
    List<Map<String, dynamic>> weeklyData,
    List<Map<String, dynamic>> monthlyData,
    List<Map<String, dynamic>> yearlyData,
  ) {
    List<Map<String, dynamic>> dataToUse;
    double maxY;
    Color barColor;
    String title;

    if (_activeFilter == 'Year') {
      dataToUse = yearlyData;
      maxY = 30;
      barColor = AppTheme.accentColor;
      title = 'Yearly Completion';
    } else if (_activeFilter == 'Month') {
      dataToUse = monthlyData;
      maxY = 10;
      barColor = AppTheme.secondaryColor;
      title = 'Monthly Progress';
    } else {
      dataToUse = weeklyData;
      maxY = 10;
      barColor = AppTheme.primaryColor;
      title = 'Weekly Progress';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildFilterButtons(),
          _buildProgressChart(title, dataToUse, maxY, barColor),
          const SizedBox(height: 24),
          _buildMonthlyChartPlaceholder(),
        ],
      ),
    );
  }

  Widget _buildFilterButtons() {
    final filters = ['Week', 'Month', 'Year'];
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: filters.map((filter) {
          final isSelected = _activeFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _activeFilter = filter),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(colors: AppTheme.primaryGradient)
                    : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? AppTheme.backgroundColor : AppTheme.primaryTextColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProgressChart(String title, List<Map<String, dynamic>> data, double maxY, Color barColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: barColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: AppTheme.surfaceColor,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = data[group.x.toInt()];
                      return BarTooltipItem(
                        '${item['day']}\nCompleted: ${item['completed']}',
                        const TextStyle(color: AppTheme.primaryTextColor),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < data.length) {
                          if (data.length > 15 && idx % 5 != 0) {
                            return const Text('');
                          }
                          return Text(
                            data[idx]['day'],
                            style: const TextStyle(
                              color: AppTheme.secondaryTextColor,
                              fontSize: 10,
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            color: AppTheme.secondaryTextColor,
                            fontSize: 11,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: data.asMap().entries.map((entry) {
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: (entry.value['completed'] as num?)?.toDouble() ?? 0.0,
                        color: barColor,
                        width: data.length > 15 ? 6 : 16,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChartPlaceholder() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.secondaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Overview',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.analytics,
                    size: 48,
                    color: AppTheme.secondaryColor.withOpacity(0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Advanced charts coming soon',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsTab(Map<String, dynamic> achievements) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Achievement Progress
          _buildAchievementProgress(achievements),
          const SizedBox(height: 24),
          
          // Achievement List
          _buildAchievementList(achievements),
        ],
      ),
    );
  }

  Widget _buildAchievementProgress(Map<String, dynamic> achievements) {
    final totalAchievements = achievements.values.where((v) => v is bool).length;
    final unlockedAchievements = achievements.values.where((v) => v is bool && v).length;
    final progress = totalAchievements > 0 ? unlockedAchievements / totalAchievements : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.warningColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Achievement Progress',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.primaryTextColor,
                ),
              ),
              Text(
                '$unlockedAchievements/$totalAchievements',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.warningColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.warningColor, AppTheme.accentColor],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementList(Map<String, dynamic> achievements) {
    final achievementItems = [
      {'id': 'firstHabit', 'name': 'First Habit', 'icon': Icons.star, 'description': 'Create your first habit'},
      {'id': 'weekStreak', 'name': 'Week Warrior', 'icon': Icons.local_fire_department, 'description': 'Maintain a 7-day streak'},
      {'id': 'monthStreak', 'name': 'Monthly Master', 'icon': Icons.emoji_events, 'description': 'Maintain a 30-day streak'},
      {'id': 'hundredStreak', 'name': 'Legendary', 'icon': Icons.military_tech, 'description': 'Maintain a 100-day streak'},
      {'id': 'level10', 'name': 'Rising Star', 'icon': Icons.trending_up, 'description': 'Reach level 10'},
      {'id': 'level25', 'name': 'Habit Expert', 'icon': Icons.psychology, 'description': 'Reach level 25'},
      {'id': 'level50', 'name': 'Grand Master', 'icon': Icons.workspace_premium, 'description': 'Reach level 50'},
      {'id': 'xp1000', 'name': 'XP Collector', 'icon': Icons.star, 'description': 'Earn 1000 total XP'},
      {'id': 'xp5000', 'name': 'XP Hunter', 'icon': Icons.star, 'description': 'Earn 5000 total XP'},
      {'id': 'xp10000', 'name': 'XP Legend', 'icon': Icons.star, 'description': 'Earn 10000 total XP'},
    ];

    return Column(
      children: achievementItems.map((achievement) {
        final isUnlocked = achievements[achievement['id']] as bool? ?? false;
        return _buildAchievementCard(
          achievement['name'] as String,
          achievement['icon'] as IconData,
          achievement['description'] as String,
          isUnlocked,
        );
      }).toList(),
    );
  }

  Widget _buildAchievementCard(String name, IconData icon, String description, bool isUnlocked) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked 
            ? AppTheme.successColor.withOpacity(0.1)
            : AppTheme.cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnlocked 
              ? AppTheme.successColor.withOpacity(0.3)
              : AppTheme.disabledTextColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isUnlocked 
                  ? AppTheme.successColor.withOpacity(0.2)
                  : AppTheme.disabledTextColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isUnlocked 
                  ? AppTheme.successColor
                  : AppTheme.disabledTextColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isUnlocked 
                        ? AppTheme.primaryTextColor
                        : AppTheme.disabledTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isUnlocked 
                        ? AppTheme.secondaryTextColor
                        : AppTheme.disabledTextColor,
                  ),
                ),
              ],
            ),
          ),
          if (isUnlocked)
            const Icon(
              Icons.check_circle,
              color: AppTheme.successColor,
              size: 24,
            ),
        ],
      ),
    );
  }

  String _formatTrend(String trend) {
    switch (trend) {
      case 'improving':
        return 'Improving ↗️';
      case 'declining':
        return 'Declining ↘️';
      default:
        return 'Stable ➡️';
    }
  }

  IconData _getTrendIcon(String trend) {
    switch (trend) {
      case 'improving':
        return Icons.trending_up;
      case 'declining':
        return Icons.trending_down;
      default:
        return Icons.trending_flat;
    }
  }

  Color _getTrendColor(String trend) {
    switch (trend) {
      case 'improving':
        return AppTheme.successColor;
      case 'declining':
        return AppTheme.errorColor;
      default:
        return AppTheme.warningColor;
    }
  }
}
