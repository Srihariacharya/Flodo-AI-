import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DraftProvider extends ChangeNotifier {
  static const String _draftKey = 'task_draft';

  String _title = '';
  String _description = '';
  String _dueDate = '';
  String _status = 'To-Do';
  int? _blockedBy;
  bool _hasDraft = false;

  // Getters
  String get title => _title;
  String get description => _description;
  String get dueDate => _dueDate;
  String get status => _status;
  int? get blockedBy => _blockedBy;
  bool get hasDraft => _hasDraft;

  /// Update draft fields in memory
  void updateDraft({
    String? title,
    String? description,
    String? dueDate,
    String? status,
    int? blockedBy,
  }) {
    if (title != null) _title = title;
    if (description != null) _description = description;
    if (dueDate != null) _dueDate = dueDate;
    if (status != null) _status = status;
    _blockedBy = blockedBy;
  }

  /// Save current draft to SharedPreferences
  Future<void> saveDraft() async {
    // Only save if there's meaningful content
    if (_title.isEmpty && _description.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final draftData = json.encode({
      'title': _title,
      'description': _description,
      'due_date': _dueDate,
      'status': _status,
      'blocked_by': _blockedBy,
    });
    await prefs.setString(_draftKey, draftData);
    _hasDraft = true;
    notifyListeners();
  }

  /// Load draft from SharedPreferences
  Future<void> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final draftString = prefs.getString(_draftKey);

    if (draftString != null) {
      try {
        final data = json.decode(draftString);
        _title = data['title'] ?? '';
        _description = data['description'] ?? '';
        _dueDate = data['due_date'] ?? '';
        _status = data['status'] ?? 'To-Do';
        _blockedBy = data['blocked_by'];
        _hasDraft = _title.isNotEmpty || _description.isNotEmpty;
        notifyListeners();
      } catch (e) {
        _hasDraft = false;
      }
    }
  }

  /// Clear the draft
  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
    _title = '';
    _description = '';
    _dueDate = '';
    _status = 'To-Do';
    _blockedBy = null;
    _hasDraft = false;
    notifyListeners();
  }
}
