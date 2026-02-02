import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/theme.dart';

/// A card widget displaying a task summary
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onClaim;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onClaim,
  });

  Color get _difficultyColor {
    switch (task.difficulty) {
      case TaskDifficulty.easy: return KibblyTheme.difficultyEasy;
      case TaskDifficulty.medium: return KibblyTheme.difficultyMedium;
      case TaskDifficulty.hard: return KibblyTheme.difficultyHard;
      case TaskDifficulty.epic: return KibblyTheme.difficultyEpic;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(KibblyTheme.spacingMd),
          child: Row(
            children: [
              // Category emoji
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _difficultyColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                ),
                child: Center(
                  child: Text(
                    task.timeSlotEmoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: KibblyTheme.spacingMd),
              // Title & details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${task.difficultyStars}  •  ${task.points} pts',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              // Claim button or status
              if (task.status == TaskStatus.available && onClaim != null)
                ElevatedButton(
                  onPressed: onClaim,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text("I'll do it!"),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
