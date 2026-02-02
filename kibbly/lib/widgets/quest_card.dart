import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/task.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';

/// Game-styled quest card — replaces the basic TaskCard for the home dashboard.
/// Features: difficulty color coding, points badge, claim/complete states,
/// shimmer on epic unclaimed tasks, and tactile press feedback.
class QuestCard extends StatefulWidget {
  final Task task;
  final String? currentUserId;
  final VoidCallback? onTap;
  final VoidCallback? onClaim;
  final VoidCallback? onComplete;

  const QuestCard({
    super.key,
    required this.task,
    this.currentUserId,
    this.onTap,
    this.onClaim,
    this.onComplete,
  });

  @override
  State<QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends State<QuestCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  bool _isPressed = false;

  bool get _isEpicUnclaimed =>
      widget.task.difficulty == TaskDifficulty.epic &&
      widget.task.status == TaskStatus.available;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (_isEpicUnclaimed) {
      _shimmerController.repeat();
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  Color get _difficultyColor {
    switch (widget.task.difficulty) {
      case TaskDifficulty.easy:
        return const Color(0xFF6BCB77); // Green
      case TaskDifficulty.medium:
        return const Color(0xFF4ECDC4); // Blue-teal
      case TaskDifficulty.hard:
        return const Color(0xFF9D97FF); // Purple
      case TaskDifficulty.epic:
        return const Color(0xFFFFD93D); // Gold
    }
  }

  Color get _difficultyBg {
    switch (widget.task.difficulty) {
      case TaskDifficulty.easy:
        return const Color(0xFFE8F8EC);
      case TaskDifficulty.medium:
        return const Color(0xFFE3F7F5);
      case TaskDifficulty.hard:
        return const Color(0xFFF0EEFF);
      case TaskDifficulty.epic:
        return const Color(0xFFFFF8E1);
    }
  }

  String get _categoryEmoji {
    return AppConstants.categoryEmojis[widget.task.category.name] ?? '🏠';
  }

  bool get _isClaimedByMe =>
      widget.task.claimedById == widget.currentUserId;

  bool get _isClaimedByOther =>
      widget.task.isClaimed && !_isClaimedByMe;

  bool get _isCompleted => widget.task.isCompleted;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: AppConstants.animFast,
        transform: Matrix4.identity()
          ..scale(_isPressed ? 0.97 : 1.0),
        child: _buildCard(),
      ),
    );
  }

  Widget _buildCard() {
    final task = widget.task;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: KibblyTheme.spacingMd,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: _isCompleted
            ? KibblyTheme.background
            : Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        border: Border.all(
          color: _isCompleted
              ? KibblyTheme.divider
              : _difficultyColor.withOpacity(0.4),
          width: _isEpicUnclaimed ? 2 : 1.5,
        ),
        boxShadow: _isCompleted
            ? []
            : [
                BoxShadow(
                  color: _difficultyColor.withOpacity(
                    _isEpicUnclaimed ? 0.2 : 0.08,
                  ),
                  blurRadius: _isEpicUnclaimed ? 16 : 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // ─── Left: Category icon with difficulty bg ───
                _buildCategoryIcon(),
                const SizedBox(width: 12),

                // ─── Center: Title + difficulty stars ───
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _isCompleted
                              ? KibblyTheme.textLight
                              : KibblyTheme.textPrimary,
                          decoration: _isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Difficulty stars
                          Text(
                            task.difficultyStars,
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                          // Status chip
                          _buildStatusChip(),
                        ],
                      ),
                    ],
                  ),
                ),

                // ─── Right: Points + Action ───
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Points badge
                    _buildPointsBadge(),
                    const SizedBox(height: 6),
                    // Action button
                    _buildActionButton(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: _isCompleted
            ? KibblyTheme.divider.withOpacity(0.5)
            : _difficultyBg,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
      ),
      child: Center(
        child: Text(
          _categoryEmoji,
          style: TextStyle(
            fontSize: 22,
            color: _isCompleted ? Colors.grey : null,
          ),
        ),
      ),
    );
  }

  Widget _buildPointsBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _isCompleted
            ? KibblyTheme.divider
            : _difficultyColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '🪙',
            style: TextStyle(
              fontSize: 12,
              color: _isCompleted ? Colors.grey : null,
            ),
          ),
          const SizedBox(width: 3),
          Text(
            '${widget.task.points}',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: _isCompleted
                  ? KibblyTheme.textLight
                  : _difficultyColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip() {
    if (_isCompleted) {
      return _chip('Completed ✓', KibblyTheme.success);
    }
    if (_isClaimedByMe) {
      return _chip('In Progress', KibblyTheme.primary);
    }
    if (_isClaimedByOther) {
      return _chip('Taken', KibblyTheme.textLight);
    }
    return _chip('Available', _difficultyColor);
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    if (_isCompleted) {
      return const SizedBox(width: 80, height: 28);
    }

    if (_isClaimedByMe) {
      return SizedBox(
        height: 28,
        child: ElevatedButton(
          onPressed: widget.onComplete,
          style: ElevatedButton.styleFrom(
            backgroundColor: KibblyTheme.accentGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: Size.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          child: const Text('Done! ✓'),
        ),
      );
    }

    if (_isClaimedByOther) {
      return const SizedBox(width: 80, height: 28);
    }

    // Available — claim button
    return SizedBox(
      height: 28,
      child: ElevatedButton(
        onPressed: widget.onClaim,
        style: ElevatedButton.styleFrom(
          backgroundColor: _difficultyColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: Size.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
          ),
          elevation: _isEpicUnclaimed ? 4 : 1,
          shadowColor: _difficultyColor.withOpacity(0.5),
          textStyle: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        child: Text(
          _isEpicUnclaimed ? 'Accept Quest! ⚔️' : 'Accept!',
        ),
      ),
    );
  }
}
