import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/habit_viewmodel.dart';
import '../../../models/habit_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/neon_button.dart';
import '../../../widgets/neon_text_field.dart';

class CreateHabitScreen extends ConsumerStatefulWidget {
  final HabitModel? habit; // For editing existing habit

  const CreateHabitScreen({super.key, this.habit});

  @override
  ConsumerState<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends ConsumerState<CreateHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  List<int> _selectedDays = [];
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  HabitDifficulty _difficulty = HabitDifficulty.medium;
  String _selectedIcon = '💪';
  Color _selectedColor = AppTheme.primaryColor;
  
  bool _isLoading = false;

  // Available icons
  final List<String> _availableIcons = [
    '💪', '📚', '🏃', '🧘', '💧', '🥗', '😴', '🎯',
    '🎨', '🎵', '💻', '✍️', '🧹', '🌱', '🔥', '⭐',
  ];

  // Available colors
  final List<Color> _availableColors = [
    AppTheme.primaryColor,
    AppTheme.secondaryColor,
    AppTheme.accentColor,
    AppTheme.successColor,
    AppTheme.warningColor,
    Colors.blue,
    Colors.green,
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.habit != null) {
      _initializeFromHabit(widget.habit!);
    }
  }

  void _initializeFromHabit(HabitModel habit) {
    _titleController.text = habit.title;
    _descriptionController.text = habit.description ?? '';
    _selectedDays = List.from(habit.selectedDays);
    _reminderTime = habit.reminderTime;
    _difficulty = habit.difficulty;
    _selectedIcon = habit.icon ?? '💪';
    _selectedColor = habit.color;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveHabit() async {
    if (!_formKey.currentState!.validate() || _selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one day'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (widget.habit != null) {
        // Update existing habit
        final updatedHabit = widget.habit!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty 
              ? null 
              : _descriptionController.text.trim(),
          selectedDays: _selectedDays,
          reminderTime: _reminderTime,
          difficulty: _difficulty,
          icon: _selectedIcon,
          color: _selectedColor,
          updatedAt: DateTime.now(),
        );
        
        await ref.read(habitViewModelProvider.notifier).updateHabit(updatedHabit);
      } else {
        // Create new habit
        await ref.read(habitViewModelProvider.notifier).createHabit(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty 
              ? null 
              : _descriptionController.text.trim(),
          selectedDays: _selectedDays,
          reminderTime: _reminderTime,
          difficulty: _difficulty,
          icon: _selectedIcon,
          color: _selectedColor,
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.habit != null 
                ? SuccessMessages.habitUpdated 
                : SuccessMessages.habitCreated),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final habitState = ref.watch(habitViewModelProvider);

    // Listen for errors
    ref.listen<HabitViewModelState>(habitViewModelProvider, (previous, next) {
      if (next.state == HabitState.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        ref.read(habitViewModelProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit != null ? 'Edit Habit' : 'Create Habit'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.backgroundGradient,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Basic Information
                  _buildSectionTitle('Basic Information'),
                  const SizedBox(height: 16),
                  
                  NeonTextField(
                    controller: _titleController,
                    labelText: 'Habit Title',
                    hintText: 'e.g., Morning Meditation',
                    validator: Validators.validateHabitTitle,
                  ),
                  const SizedBox(height: 16),
                  
                  NeonTextField(
                    controller: _descriptionController,
                    labelText: 'Description (Optional)',
                    hintText: 'Add a description to remind yourself why this habit matters',
                    maxLines: 3,
                    validator: Validators.validateHabitDescription,
                  ),
                  const SizedBox(height: 24),
                  
                  // Difficulty Selection
                  _buildSectionTitle('Difficulty Level'),
                  const SizedBox(height: 16),
                  _buildDifficultySelector(),
                  const SizedBox(height: 24),
                  
                  // Day Selection
                  _buildSectionTitle('Schedule'),
                  const SizedBox(height: 16),
                  _buildDaySelector(),
                  const SizedBox(height: 24),
                  
                  // Reminder Time
                  _buildSectionTitle('Reminder Time'),
                  const SizedBox(height: 16),
                  _buildTimeSelector(),
                  const SizedBox(height: 24),
                  
                  // Icon Selection
                  _buildSectionTitle('Icon'),
                  const SizedBox(height: 16),
                  _buildIconSelector(),
                  const SizedBox(height: 24),
                  
                  // Color Selection
                  _buildSectionTitle('Color'),
                  const SizedBox(height: 16),
                  _buildColorSelector(),
                  const SizedBox(height: 32),
                  
                  // Save Button
                  NeonButton(
                    text: widget.habit != null ? 'Update Habit' : 'Create Habit',
                    onPressed: _isLoading ? null : _saveHabit,
                    isLoading: _isLoading,
                    fullWidth: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: AppTheme.primaryTextColor,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDifficultySelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: HabitDifficulty.values.map((difficulty) {
          final isSelected = _difficulty == difficulty;
          return RadioListTile<HabitDifficulty>(
            title: Text(
              difficulty.displayName,
              style: TextStyle(
                color: isSelected ? AppTheme.primaryColor : AppTheme.primaryTextColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            subtitle: Text(
              '+${difficulty.xpValue} XP per completion',
              style: TextStyle(
                color: AppTheme.secondaryTextColor,
                fontSize: 12,
              ),
            ),
            value: difficulty,
            groupValue: _difficulty,
            onChanged: (value) {
              if (value != null) {
                setState(() => _difficulty = value);
              }
            },
            activeColor: AppTheme.primaryColor,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDaySelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select days for this habit',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.shortDays.asMap().entries.map((entry) {
              final index = entry.key + 1; // Convert to 1-7 (Monday-Sunday)
              final day = entry.value;
              final isSelected = _selectedDays.contains(index);
              
              return FilterChip(
                label: Text(day),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedDays.add(index);
                    } else {
                      _selectedDays.remove(index);
                    }
                  });
                },
                backgroundColor: AppTheme.surfaceColor,
                selectedColor: AppTheme.primaryColor.withOpacity(0.3),
                checkmarkColor: AppTheme.primaryColor,
                labelStyle: TextStyle(
                  color: isSelected ? AppTheme.primaryColor : AppTheme.primaryTextColor,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: const Icon(
          Icons.access_time,
          color: AppTheme.primaryColor,
        ),
        title: Text(
          'Reminder Time',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
        subtitle: Text(
          _reminderTime.format(context),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.secondaryTextColor,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: AppTheme.secondaryTextColor,
        ),
        onTap: () async {
          final TimeOfDay? picked = await showTimePicker(
            context: context,
            initialTime: _reminderTime,
          );
          if (picked != null) {
            setState(() => _reminderTime = picked);
          }
        },
      ),
    );
  }

  Widget _buildIconSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose an icon',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _availableIcons.map((icon) {
              final isSelected = _selectedIcon == icon;
              return GestureDetector(
                onTap: () => setState(() => _selectedIcon = icon),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected ? _selectedColor.withOpacity(0.3) : AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? _selectedColor : AppTheme.primaryColor.withOpacity(0.2),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose a color',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _availableColors.map((color) {
              final isSelected = _selectedColor == color;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = color),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppTheme.backgroundColor : Colors.transparent,
                      width: isSelected ? 3 : 0,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check,
                          color: AppTheme.backgroundColor,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
