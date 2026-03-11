import 'package:flutter/material.dart';

enum Priority { low, medium, high }

enum TaskStatus { pending, inProgress, completed }

class TaskModel {
  final String id;
  final String title;
  final String description;
  final Priority priority;
  final TaskStatus status;
  final DateTime? deadline;
  final String? projectId;
  final DateTime createdAt;
  final bool isCompleted;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.status = TaskStatus.pending,
    this.deadline,
    this.projectId,
    required this.createdAt,
    this.isCompleted = false,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    Priority? priority,
    TaskStatus? status,
    DateTime? deadline,
    String? projectId,
    DateTime? createdAt,
    bool? isCompleted,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      deadline: deadline ?? this.deadline,
      projectId: projectId ?? this.projectId,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Color get priorityColor {
    switch (priority) {
      case Priority.high:
        return const Color(0xFFFF453A);
      case Priority.medium:
        return const Color(0xFFFFD60A);
      case Priority.low:
        return const Color(0xFF30D158);
    }
  }

  String get priorityLabel {
    switch (priority) {
      case Priority.high:
        return 'Hoch';
      case Priority.medium:
        return 'Mittel';
      case Priority.low:
        return 'Niedrig';
    }
  }

  bool get isOverdue {
    if (deadline == null) return false;
    return DateTime.now().isAfter(deadline!) && !isCompleted;
  }

  bool get isToday {
    if (deadline == null) return false;
    final now = DateTime.now();
    return deadline!.year == now.year &&
        deadline!.month == now.month &&
        deadline!.day == now.day;
  }
}

enum ProjectStatus { active, paused, completed }

class ProjectModel {
  final String id;
  final String name;
  final String description;
  final ProjectStatus status;
  final Color color;
  final IconData icon;
  final DateTime createdAt;
  final List<String> taskIds;

  ProjectModel({
    required this.id,
    required this.name,
    this.description = '',
    this.status = ProjectStatus.active,
    required this.color,
    required this.icon,
    required this.createdAt,
    this.taskIds = const [],
  });

  ProjectModel copyWith({
    String? id,
    String? name,
    String? description,
    ProjectStatus? status,
    Color? color,
    IconData? icon,
    DateTime? createdAt,
    List<String>? taskIds,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      status: status ?? this.status,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
      taskIds: taskIds ?? this.taskIds,
    );
  }

  String get statusLabel {
    switch (status) {
      case ProjectStatus.active:
        return 'Aktiv';
      case ProjectStatus.paused:
        return 'Pausiert';
      case ProjectStatus.completed:
        return 'Abgeschlossen';
    }
  }
}