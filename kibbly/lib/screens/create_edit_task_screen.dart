import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../widgets/quest_card.dart';

/// Create or Edit Quest — game-styled form with live preview.
class CreateEditTaskScreen extends ConsumerStatefulWidget {
  final String? taskId;

  const CreateEditTaskScreen({super.key, this.taskId});

  @override
  ConsumerState<CreateEditTaskScreen> createState() =>
      _CreateEditTaskScreenState();
}

class _CreateEditTaskScreenState extends ConsumerState<CreateEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _minAgeController = TextEditingController();

  bool get _isEditing => widget.taskId != null;
  bool _isSaving = false;
  bool _initialized = false;

  // Form state
  TaskCategory _category = TaskCategory.general;
  TaskDifficulty _difficulty = TaskDifficulty.easy;
  TaskSchedule _schedule = TaskSchedule.oneTime;
  List<int> _customDays = [];
  TaskTimeSlot _timeSlot = TaskTimeSlot.anytime;
  String? _assigneeId;
  bool _requiresPhotoProof = false;
  DateTime? _deadline;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _minAgeController.dispose();
    super.dispose();
  }

  void _initFromTask(Task task) {
    if (_initialized) return;
    _initialized = true;
    _titleController.text = task.title;
    _descController.text = task.description ?? '';
    _minAgeController.text = task.minAge?.toString() ?? '';
    _category = task.category;
    _difficulty = task.difficulty;
    _schedule = task.schedule;
    _customDays = task.customDays ?? [];
    _timeSlot = task.timeSlot;
    _assigneeId = task.assigneeId;
    _requiresPhotoProof = task.requiresPhotoProof;
    _deadline = task.deadline;
  }

  int get _points => Task.pointsForDifficulty(_difficulty);

  @override
  Widget build(BuildContext context) {
    // If editing, load the task
    if (_isEditing) {
      final tasksAsync = ref.watch(familyTasksProvider);
      return tasksAsync.when(
        loading: () => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: KibblyTheme.primary),
          ),
        ),
        error: (e, _) => Scaffold(
          body: Center(child: Text('${AppStrings.of(context).error}: $e')),
        ),
        data: (tasks) {
          final task =
              tasks.where((t) => t.id == widget.taskId).firstOrNull;
          if (task == null) {
            return Scaffold(
              body: Center(child: Text(AppStrings.of(context).questNotFound)),
            );
          }
          _initFromTask(task);
          return _buildForm(context, task);
        },
      );
    }

    return _buildForm(context, null);
  }

  Widget _buildForm(BuildContext context, Task? existingTask) {
    final membersAsync = ref.watch(familyMembersProvider);
    final currentMember = ref.watch(currentMemberProvider).valueOrNull;

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Header ──────────────────────────────────────
          _buildHeader(),

          // ─── Form Content ────────────────────────────────
          SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    _buildSectionTitle(AppStrings.of(context).questName),
                    const SizedBox(height: 8),
                    _buildTitleInput(),
                    const SizedBox(height: 20),

                    // Description
                    _buildSectionTitle(AppStrings.of(context).descriptionOptional),
                    const SizedBox(height: 8),
                    _buildDescInput(),
                    const SizedBox(height: 20),

                    // Category
                    _buildSectionTitle(AppStrings.of(context).category),
                    const SizedBox(height: 8),
                    _buildCategoryPicker(),
                    const SizedBox(height: 20),

                    // Difficulty
                    _buildSectionTitle(AppStrings.of(context).difficulty),
                    const SizedBox(height: 8),
                    _buildDifficultyPicker(),
                    const SizedBox(height: 20),

                    // Schedule
                    _buildSectionTitle(AppStrings.of(context).schedule),
                    const SizedBox(height: 8),
                    _buildSchedulePicker(),
                    if (_schedule == TaskSchedule.custom) ...[
                      const SizedBox(height: 12),
                      _buildCustomDaysPicker(),
                    ],
                    const SizedBox(height: 20),

                    // Time Slot
                    _buildSectionTitle(AppStrings.of(context).timeSlot),
                    const SizedBox(height: 8),
                    _buildTimeSlotPicker(),
                    const SizedBox(height: 20),

                    // Assign to
                    _buildSectionTitle(AppStrings.of(context).assignTo),
                    const SizedBox(height: 8),
                    _buildAssigneePicker(membersAsync),
                    const SizedBox(height: 20),

                    // Options row
                    _buildOptionsRow(),
                    const SizedBox(height: 20),

                    // Deadline
                    _buildDeadlinePicker(),
                    const SizedBox(height: 20),

                    // Min age
                    _buildMinAgeInput(),
                    const SizedBox(height: 28),

                    // Preview
                    _buildSectionTitle(AppStrings.of(context).questPreview),
                    const SizedBox(height: 8),
                    _buildPreview(currentMember),
                    const SizedBox(height: 28),

                    // Submit button
                    _buildSubmitButton(existingTask, currentMember),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HEADER
  // ═══════════════════════════════════════════════════════════

  Widget _buildHeader() {
    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2D1B69),
              Color(0xFF4A42DB),
              Color(0xFF6C63FF),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(
                            KibblyTheme.radiusMd,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _isEditing ? AppStrings.of(context).editQuestTitle : AppStrings.of(context).forgeNewQuest,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // FORM FIELDS
  // ═══════════════════════════════════════════════════════════

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Nunito',
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: KibblyTheme.textPrimary,
      ),
    );
  }

  Widget _buildTitleInput() {
    return TextFormField(
      controller: _titleController,
      maxLength: 60,
      validator: (v) {
        final s = AppStrings.of(context);
        if (v == null || v.trim().isEmpty) return s.questNeedsName;
        if (v.trim().length < 3) return s.nameMinThreeChars;
        return null;
      },
      decoration: InputDecoration(
        hintText: AppStrings.of(context).questNameHint,
        hintStyle: const TextStyle(color: KibblyTheme.textLight),
        counterStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 11,
          color: KibblyTheme.textLight,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          borderSide: BorderSide(color: KibblyTheme.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          borderSide: BorderSide(color: KibblyTheme.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          borderSide: const BorderSide(color: KibblyTheme.primary, width: 2),
        ),
      ),
      style: const TextStyle(
        fontFamily: 'Nunito',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildDescInput() {
    return TextFormField(
      controller: _descController,
      maxLines: 3,
      maxLength: 300,
      decoration: InputDecoration(
        hintText: AppStrings.of(context).descriptionHint,
        hintStyle: const TextStyle(color: KibblyTheme.textLight),
        counterStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 11,
          color: KibblyTheme.textLight,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          borderSide: BorderSide(color: KibblyTheme.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          borderSide: BorderSide(color: KibblyTheme.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          borderSide: const BorderSide(color: KibblyTheme.primary, width: 2),
        ),
      ),
      style: const TextStyle(
        fontFamily: 'Nunito',
        fontSize: 14,
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildCategoryPicker() {
    final catNames = AppStrings.of(context).categoryNames;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TaskCategory.values.map((cat) {
        final emoji = AppConstants.categoryEmojis[cat.name] ?? '🏠';
        final label = catNames[cat.name] ?? (cat.name[0].toUpperCase() + cat.name.substring(1));
        final color =
            KibblyTheme.categoryColors[cat.name] ?? KibblyTheme.textLight;
        final isSelected = _category == cat;

        return GestureDetector(
          onTap: () => setState(() => _category = cat),
          child: AnimatedContainer(
            duration: AppConstants.animFast,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.15) : Colors.white,
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              border: Border.all(
                color: isSelected ? color : KibblyTheme.divider,
                width: isSelected ? 2 : 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? color : KibblyTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDifficultyPicker() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(color: KibblyTheme.divider),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: TaskDifficulty.values.map((d) {
              final isSelected = _difficulty == d;
              final color = _getDifficultyColor(d);
              final starCount = d.index + 1;

              return GestureDetector(
                onTap: () => setState(() => _difficulty = d),
                child: AnimatedContainer(
                  duration: AppConstants.animFast,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withOpacity(0.15) : null,
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusMd,
                    ),
                    border: isSelected
                        ? Border.all(color: color, width: 2)
                        : null,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          starCount,
                          (_) => const Text('⭐', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getDifficultyLabel(d),
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? color : KibblyTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _getDifficultyColor(_difficulty).withOpacity(0.1),
              borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🪙', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  AppStrings.of(context).points(_points),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _getDifficultyColor(_difficulty),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchedulePicker() {
    final s = AppStrings.of(context);
    final options = [
      (TaskSchedule.oneTime, s.oneTime),
      (TaskSchedule.daily, s.daily),
      (TaskSchedule.weekly, s.weekly),
      (TaskSchedule.custom, s.custom),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final (schedule, label) = opt;
        final isSelected = _schedule == schedule;

        return GestureDetector(
          onTap: () => setState(() {
            _schedule = schedule;
            if (schedule != TaskSchedule.custom) _customDays = [];
          }),
          child: AnimatedContainer(
            duration: AppConstants.animFast,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? KibblyTheme.primary.withOpacity(0.1)
                  : Colors.white,
              borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
              border: Border.all(
                color: isSelected ? KibblyTheme.primary : KibblyTheme.divider,
                width: isSelected ? 2 : 1.5,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? KibblyTheme.primary
                    : KibblyTheme.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCustomDaysPicker() {
    final dayLabels = AppStrings.of(context).dayLabelsShort;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(7, (i) {
        final day = i + 1;
        final isActive = _customDays.contains(day);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isActive) {
                _customDays.remove(day);
              } else {
                _customDays.add(day);
              }
            });
          },
          child: AnimatedContainer(
            duration: AppConstants.animFast,
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isActive ? KibblyTheme.primary : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive ? KibblyTheme.primary : KibblyTheme.divider,
                width: 2,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: KibblyTheme.primary.withOpacity(0.3),
                        blurRadius: 8,
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                dayLabels[i],
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isActive ? Colors.white : KibblyTheme.textSecondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTimeSlotPicker() {
    final s = AppStrings.of(context);
    final slots = [
      (TaskTimeSlot.morning, '🌅', s.morning),
      (TaskTimeSlot.afternoon, '☀️', s.afternoon),
      (TaskTimeSlot.evening, '🌙', s.evening),
      (TaskTimeSlot.anytime, '🕐', s.anytime),
    ];

    return Row(
      children: slots.map((s) {
        final (slot, emoji, label) = s;
        final isSelected = _timeSlot == slot;

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _timeSlot = slot),
            child: AnimatedContainer(
              duration: AppConstants.animFast,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? KibblyTheme.primary.withOpacity(0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                border: Border.all(
                  color:
                      isSelected ? KibblyTheme.primary : KibblyTheme.divider,
                  width: isSelected ? 2 : 1.5,
                ),
              ),
              child: Column(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? KibblyTheme.primary
                          : KibblyTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAssigneePicker(AsyncValue<List<Member>> membersAsync) {
    return membersAsync.when(
      loading: () => const SizedBox(height: 60),
      error: (_, __) => Text(AppStrings.of(context).couldNotLoadMembers),
      data: (members) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // "Open for anyone" option
              _buildAssigneeOption(
                null,
                '🌍',
                AppStrings.of(context).anyone,
                _assigneeId == null,
              ),
              const SizedBox(width: 10),
              ...members.map((m) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: _buildAssigneeOption(
                      m.id,
                      m.avatarUrl != null ? null : null,
                      m.displayName,
                      _assigneeId == m.id,
                      member: m,
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAssigneeOption(
    String? id,
    String? emoji,
    String label,
    bool isSelected, {
    Member? member,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _assigneeId = id),
      child: AnimatedContainer(
        duration: AppConstants.animFast,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? KibblyTheme.primary.withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          border: Border.all(
            color: isSelected ? KibblyTheme.primary : KibblyTheme.divider,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Column(
          children: [
            if (member != null)
              CircleAvatar(
                radius: 20,
                backgroundColor: KibblyTheme.primaryLight.withOpacity(0.2),
                backgroundImage: member.avatarUrl != null
                    ? NetworkImage(member.avatarUrl!)
                    : null,
                child: member.avatarUrl == null
                    ? Text(
                        member.displayName.isNotEmpty
                            ? member.displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: KibblyTheme.primary,
                        ),
                      )
                    : null,
              )
            else
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: KibblyTheme.accent.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    emoji ?? '?',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              label.length > 8 ? '${label.substring(0, 8)}…' : label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? KibblyTheme.primary
                    : KibblyTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionsRow() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(color: KibblyTheme.divider),
      ),
      child: Row(
        children: [
          const Text('📸', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppStrings.of(context).requirePhotoProof,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: KibblyTheme.textPrimary,
              ),
            ),
          ),
          Switch(
            value: _requiresPhotoProof,
            onChanged: (v) => setState(() => _requiresPhotoProof = v),
            activeColor: KibblyTheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildDeadlinePicker() {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _deadline ?? DateTime.now().add(const Duration(days: 1)),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (date != null) setState(() => _deadline = date);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
          border: Border.all(color: KibblyTheme.divider),
        ),
        child: Row(
          children: [
            const Text('⏰', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.of(context).deadlineOptional,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: KibblyTheme.textPrimary,
                    ),
                  ),
                  if (_deadline != null)
                    Text(
                      _formatDate(_deadline!),
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        color: KibblyTheme.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (_deadline != null)
              GestureDetector(
                onTap: () => setState(() => _deadline = null),
                child: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: KibblyTheme.textLight,
                ),
              )
            else
              const Icon(
                Icons.calendar_today_rounded,
                size: 20,
                color: KibblyTheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMinAgeInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(color: KibblyTheme.divider),
      ),
      child: Row(
        children: [
          const Text('👶', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppStrings.of(context).minimumAge,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: KibblyTheme.textPrimary,
              ),
            ),
          ),
          SizedBox(
            width: 60,
            child: TextFormField(
              controller: _minAgeController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '—',
                hintStyle: const TextStyle(color: KibblyTheme.textLight),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                filled: true,
                fillColor: KibblyTheme.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                  borderSide: BorderSide.none,
                ),
              ),
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PREVIEW
  // ═══════════════════════════════════════════════════════════

  Widget _buildPreview(Member? currentMember) {
    final previewTask = Task(
      id: 'preview',
      familyId: '',
      title: _titleController.text.isEmpty
          ? 'Quest Name'
          : _titleController.text,
      description: _descController.text.isEmpty ? null : _descController.text,
      category: _category,
      difficulty: _difficulty,
      points: _points,
      schedule: _schedule,
      timeSlot: _timeSlot,
      requiresPhotoProof: _requiresPhotoProof,
      createdById: currentMember?.userId ?? '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return Container(
      decoration: BoxDecoration(
        color: KibblyTheme.primary.withOpacity(0.03),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(
          color: KibblyTheme.primary.withOpacity(0.15),
          width: 1.5,
        ),
      ),
      child: QuestCard(
        task: previewTask,
        currentUserId: currentMember?.userId,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // SUBMIT
  // ═══════════════════════════════════════════════════════════

  Widget _buildSubmitButton(Task? existingTask, Member? currentMember) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isSaving
            ? null
            : () => _submit(existingTask, currentMember),
        style: ElevatedButton.styleFrom(
          backgroundColor: KibblyTheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
          ),
          elevation: 4,
          shadowColor: KibblyTheme.primary.withOpacity(0.4),
        ),
        child: _isSaving
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                _isEditing ? AppStrings.of(context).saveChanges : AppStrings.of(context).createQuestButton,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }

  Future<void> _submit(Task? existingTask, Member? currentMember) async {
    if (!_formKey.currentState!.validate()) return;
    if (currentMember == null) return;

    setState(() => _isSaving = true);

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      final familyAsync = ref.read(currentFamilyProvider);
      final familyId = familyAsync.valueOrNull?.id ?? '';

      final minAge = int.tryParse(_minAgeController.text);
      final now = DateTime.now();

      if (_isEditing && existingTask != null) {
        await firestoreService.updateTask(existingTask.id, {
          'title': _titleController.text.trim(),
          'description': _descController.text.trim().isEmpty
              ? null
              : _descController.text.trim(),
          'category': _category.name,
          'difficulty': _difficulty.name,
          'points': _points,
          'schedule': _schedule.name,
          'customDays': _schedule == TaskSchedule.custom ? _customDays : null,
          'timeSlot': _timeSlot.name,
          'assigneeId': _assigneeId,
          'requiresPhotoProof': _requiresPhotoProof,
          'minAge': minAge,
          'deadline':
              _deadline != null ? Timestamp.fromDate(_deadline!) : null,
          'updatedAt': Timestamp.fromDate(now),
        });
      } else {
        final task = Task(
          id: '',
          familyId: familyId,
          title: _titleController.text.trim(),
          description: _descController.text.trim().isEmpty
              ? null
              : _descController.text.trim(),
          category: _category,
          difficulty: _difficulty,
          points: _points,
          schedule: _schedule,
          customDays: _schedule == TaskSchedule.custom ? _customDays : null,
          timeSlot: _timeSlot,
          assigneeId: _assigneeId,
          requiresPhotoProof: _requiresPhotoProof,
          minAge: minAge,
          deadline: _deadline,
          createdById: currentMember.userId,
          createdAt: now,
          updatedAt: now,
        );
        await firestoreService.createTask(task);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? AppStrings.of(context).questUpdated : AppStrings.of(context).questCreatedSuccess,
            ),
            backgroundColor: KibblyTheme.accentGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
            ),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.of(context).failedToSaveQuest}: $e'),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ═══════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════

  String _getDifficultyLabel(TaskDifficulty d) {
    final s = AppStrings.of(context);
    switch (d) {
      case TaskDifficulty.easy: return s.easy;
      case TaskDifficulty.medium: return s.medium;
      case TaskDifficulty.hard: return s.hard;
      case TaskDifficulty.epic: return s.epic;
    }
  }

  Color _getDifficultyColor(TaskDifficulty difficulty) {
    switch (difficulty) {
      case TaskDifficulty.easy:
        return KibblyTheme.difficultyEasy;
      case TaskDifficulty.medium:
        return KibblyTheme.difficultyMedium;
      case TaskDifficulty.hard:
        return KibblyTheme.difficultyHard;
      case TaskDifficulty.epic:
        return KibblyTheme.difficultyEpic;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
