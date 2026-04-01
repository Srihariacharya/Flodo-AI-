class Task {
  final int? id;
  final String title;
  final String description;
  final String dueDate;
  final String status;
  final int? blockedBy;
  final String? blockedByTitle;
  final bool isBlocked;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedBy,
    this.blockedByTitle,
    this.isBlocked = false,
    this.createdAt,
    this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: json['due_date'] ?? '',
      status: json['status'] ?? 'To-Do',
      blockedBy: json['blocked_by'],
      blockedByTitle: json['blocked_by_title'],
      isBlocked: json['is_blocked'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'due_date': dueDate,
      'status': status,
    };
    if (blockedBy != null) {
      map['blocked_by'] = blockedBy;
    }
    return map;
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? dueDate,
    String? status,
    int? blockedBy,
    String? blockedByTitle,
    bool? isBlocked,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedBy: blockedBy ?? this.blockedBy,
      blockedByTitle: blockedByTitle ?? this.blockedByTitle,
      isBlocked: isBlocked ?? this.isBlocked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
