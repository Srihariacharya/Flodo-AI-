import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/task.dart';

class TaskService {
  /// Fetch all tasks with optional search and status filter
  Future<List<Task>> getTasks({String? search, String? status}) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (status != null && status != 'All') {
      queryParams['status'] = status;
    }

    final uri = Uri.parse(ApiConfig.tasksUrl).replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Task.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load tasks: ${response.statusCode}');
    }
  }

  /// Get a single task by ID
  Future<Task> getTask(int id) async {
    final response = await http.get(Uri.parse(ApiConfig.taskUrl(id)));

    if (response.statusCode == 200) {
      return Task.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load task: ${response.statusCode}');
    }
  }

  /// Create a new task (backend has 2s simulated delay)
  Future<Task> createTask(Task task) async {
    final response = await http.post(
      Uri.parse(ApiConfig.tasksUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(task.toJson()),
    );

    if (response.statusCode == 201) {
      return Task.fromJson(json.decode(response.body));
    } else {
      final error = json.decode(response.body);
      throw Exception(error['detail'] ?? 'Failed to create task');
    }
  }

  /// Update an existing task (backend has 2s simulated delay)
  Future<Task> updateTask(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse(ApiConfig.taskUrl(id)),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return Task.fromJson(json.decode(response.body));
    } else {
      final error = json.decode(response.body);
      throw Exception(error['detail'] ?? 'Failed to update task');
    }
  }

  /// Delete a task
  Future<void> deleteTask(int id) async {
    final response = await http.delete(Uri.parse(ApiConfig.taskUrl(id)));

    if (response.statusCode != 204) {
      throw Exception('Failed to delete task: ${response.statusCode}');
    }
  }
}
