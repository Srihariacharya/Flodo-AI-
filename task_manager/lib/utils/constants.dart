import 'package:flutter/material.dart';

class AppColors {
  // Primary palette
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF4A42DB);

  // Accent
  static const Color accent = Color(0xFF00D9FF);
  static const Color accentLight = Color(0xFF67EAFF);

  // Background
  static const Color background = Color(0xFF0F0E17);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceLight = Color(0xFF232340);
  static const Color cardBg = Color(0xFF16213E);

  // Text
  static const Color textPrimary = Color(0xFFEEEEEE);
  static const Color textSecondary = Color(0xFFB0B0C0);
  static const Color textMuted = Color(0xFF6B6B80);

  // Status colors
  static const Color statusTodo = Color(0xFFFFA726);
  static const Color statusInProgress = Color(0xFF42A5F5);
  static const Color statusDone = Color(0xFF66BB6A);
  static const Color statusBlocked = Color(0xFF78909C);

  // Misc
  static const Color error = Color(0xFFEF5350);
  static const Color divider = Color(0xFF2A2A40);
  static const Color shimmer = Color(0xFF2A2A3E);
}

class AppStrings {
  static const String appName = 'TaskFlow';
  static const String createTask = 'Create Task';
  static const String editTask = 'Edit Task';
  static const String deleteTask = 'Delete Task';
  static const String searchHint = 'Search tasks by title...';
  static const String allStatuses = 'All';
  static const String noTasks = 'No tasks yet. Tap + to create one!';
  static const String noResults = 'No tasks match your search.';
  static const String saving = 'Saving...';
  static const String confirmDelete = 'Are you sure you want to delete this task?';
  static const String draftRestored = 'Draft restored from your previous session';
}

class TaskStatus {
  static const String todo = 'To-Do';
  static const String inProgress = 'In Progress';
  static const String done = 'Done';

  static const List<String> all = [todo, inProgress, done];
  static const List<String> allWithFilter = ['All', todo, inProgress, done];

  static Color getColor(String status) {
    switch (status) {
      case todo:
        return AppColors.statusTodo;
      case inProgress:
        return AppColors.statusInProgress;
      case done:
        return AppColors.statusDone;
      default:
        return AppColors.textMuted;
    }
  }

  static IconData getIcon(String status) {
    switch (status) {
      case todo:
        return Icons.radio_button_unchecked;
      case inProgress:
        return Icons.timelapse_rounded;
      case done:
        return Icons.check_circle_rounded;
      default:
        return Icons.help_outline;
    }
  }
}
