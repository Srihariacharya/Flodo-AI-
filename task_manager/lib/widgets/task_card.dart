import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/constants.dart';
import 'highlighted_text.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final String searchQuery;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final int index;

  const TaskCard({
    super.key,
    required this.task,
    required this.searchQuery,
    required this.onTap,
    required this.onDelete,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isBlocked = task.isBlocked;
    final statusColor = isBlocked
        ? AppColors.statusBlocked
        : TaskStatus.getColor(task.status);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: isBlocked
                    ? AppColors.surface.withOpacity(0.5)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isBlocked
                      ? AppColors.statusBlocked.withOpacity(0.3)
                      : statusColor.withOpacity(0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withOpacity(isBlocked ? 0.05 : 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row: status indicator + title + delete
                    Row(
                      children: [
                        // Status dot
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: statusColor,
                            boxShadow: [
                              BoxShadow(
                                color: statusColor.withOpacity(0.5),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Title
                        Expanded(
                          child: HighlightedText(
                            text: task.title,
                            highlight: searchQuery,
                            style: TextStyle(
                              color: isBlocked
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              decoration: task.status == 'Done'
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: AppColors.textMuted,
                            ),
                          ),
                        ),

                        // Blocked icon
                        if (isBlocked)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.lock_rounded,
                              size: 18,
                              color: AppColors.statusBlocked,
                            ),
                          ),

                        // Delete button
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: onDelete,
                          splashRadius: 20,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Description
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Text(
                        task.description,
                        style: TextStyle(
                          color: isBlocked
                              ? AppColors.textMuted.withOpacity(0.6)
                              : AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Bottom row: due date + status chip + blocked by
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Row(
                        children: [
                          // Due date
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: isBlocked
                                ? AppColors.textMuted.withOpacity(0.5)
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            task.dueDate,
                            style: TextStyle(
                              color: isBlocked
                                  ? AppColors.textMuted.withOpacity(0.5)
                                  : AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Status chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isBlocked
                                      ? Icons.block_rounded
                                      : TaskStatus.getIcon(task.status),
                                  size: 12,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isBlocked ? 'Blocked' : task.status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Spacer(),

                          // Blocked by info
                          if (task.blockedByTitle != null)
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.statusBlocked.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.link_rounded,
                                      size: 12,
                                      color: AppColors.statusBlocked,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        task.blockedByTitle!,
                                        style: const TextStyle(
                                          color: AppColors.statusBlocked,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
