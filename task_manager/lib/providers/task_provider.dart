import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _service = TaskService();

  List<Task> _tasks = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  String _searchQuery = '';
  String _statusFilter = 'All';

  // Getters
  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;

  /// Filtered tasks based on search query and status filter (client-side for debounced search)
  List<Task> get filteredTasks {
    List<Task> result = List.from(_tasks);

    // Filter by status
    if (_statusFilter != 'All') {
      result = result.where((t) => t.status == _statusFilter).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((t) => t.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return result;
  }

  /// Set search query (used by debounced search)
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Set status filter
  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  /// Fetch all tasks from backend
  Future<void> fetchTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _service.getTasks();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new task
  Future<bool> createTask(Task task) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      final newTask = await _service.createTask(task);
      _tasks.insert(0, newTask);
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Update an existing task
  Future<bool> updateTask(int id, Map<String, dynamic> data) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      final updatedTask = await _service.updateTask(id, data);
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index] = updatedTask;
      }
      // Refresh to update blocked status of other tasks
      await fetchTasks();
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Delete a task
  Future<bool> deleteTask(int id) async {
    try {
      await _service.deleteTask(id);
      _tasks.removeWhere((t) => t.id == id);
      // Refresh to update blocked status
      await fetchTasks();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
