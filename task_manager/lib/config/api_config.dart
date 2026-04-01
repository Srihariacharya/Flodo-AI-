class ApiConfig {
  // Change this to your backend URL
  // For Android emulator use: http://10.0.2.2:8000
  // For physical device use your computer's IP: http://192.168.x.x:8000
  // For Windows/web: http://localhost:8000
  static const String baseUrl = 'http://10.0.2.2:8000';
  static const String tasksEndpoint = '/api/tasks';

  static String get tasksUrl => '$baseUrl$tasksEndpoint';
  static String taskUrl(int id) => '$baseUrl$tasksEndpoint/$id';
}
