import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';

const _uuid = Uuid();

final _sampleProjects = [
  ProjectModel(
    id: 'p1',
    name: 'App Entwicklung',
    description: 'Neue Mobile App entwickeln',
    status: ProjectStatus.active,
    color: const Color(0xFF0A84FF),
    icon: Icons.mobile_friendly_rounded,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    taskIds: ['t1', 't2', 't3'],
  ),
  ProjectModel(
    id: 'p2',
    name: 'Marketing Kampagne',
    description: 'Q1 Marketing Strategie',
    status: ProjectStatus.active,
    color: const Color(0xFF30D158),
    icon: Icons.campaign_rounded,
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    taskIds: ['t4', 't5'],
  ),
  ProjectModel(
    id: 'p3',
    name: 'Büro Umzug',
    description: 'Neues Büro einrichten',
    status: ProjectStatus.paused,
    color: const Color(0xFFFFD60A),
    icon: Icons.home_rounded,
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
    taskIds: ['t6'],
  ),
];

final _sampleTasks = [
  TaskModel(
    id: 't1',
    title: 'UI Design erstellen',
    description: 'Mockups für alle Screens',
    priority: Priority.high,
    status: TaskStatus.inProgress,
    deadline: DateTime.now().add(const Duration(days: 2)),
    projectId: 'p1',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  TaskModel(
    id: 't2',
    title: 'API Integration',
    description: 'Backend verbinden',
    priority: Priority.high,
    status: TaskStatus.pending,
    deadline: DateTime.now().add(const Duration(days: 5)),
    projectId: 'p1',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  TaskModel(
    id: 't3',
    title: 'Unit Tests schreiben',
    priority: Priority.medium,
    status: TaskStatus.pending,
    projectId: 'p1',
    createdAt: DateTime.now(),
  ),
  TaskModel(
    id: 't4',
    title: 'Social Media Posts',
    priority: Priority.medium,
    status: TaskStatus.completed,
    deadline: DateTime.now().add(const Duration(days: 1)),
    projectId: 'p2',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    isCompleted: true,
  ),
  TaskModel(
    id: 't5',
    title: 'Newsletter versenden',
    priority: Priority.low,
    status: TaskStatus.pending,
    projectId: 'p2',
    createdAt: DateTime.now(),
  ),
  TaskModel(
    id: 't7',
    title: 'Meeting vorbereiten',
    priority: Priority.high,
    status: TaskStatus.pending,
    deadline: DateTime.now(),
    createdAt: DateTime.now().subtract(const Duration(hours: 5)),
  ),
  TaskModel(
    id: 't8',
    title: 'Dokumentation lesen',
    priority: Priority.low,
    status: TaskStatus.pending,
    createdAt: DateTime.now(),
  ),
];

class TasksNotifier extends StateNotifier<List<TaskModel>> {
  TasksNotifier() : super(_sampleTasks);

  void addTask(TaskModel task) {
    state = [task, ...state];
  }

  void updateTask(TaskModel task) {
    state = [
      for (final t in state)
        if (t.id == task.id) task else t,
    ];
  }

  void toggleTask(String id) {
    state = [
      for (final t in state)
        if (t.id == id) t.copyWith(isCompleted: !t.isCompleted) else t,
    ];
  }

  void deleteTask(String id) {
    state = state.where((t) => t.id != id).toList();
  }
}

final tasksProvider = StateNotifierProvider<TasksNotifier, List<TaskModel>>((ref) {
  return TasksNotifier();
});

class ProjectsNotifier extends StateNotifier<List<ProjectModel>> {
  ProjectsNotifier() : super(_sampleProjects);

  void addProject(ProjectModel project) {
    state = [project, ...state];
  }

  void updateProject(ProjectModel project) {
    state = [
      for (final p in state)
        if (p.id == project.id) project else p,
    ];
  }

  void deleteProject(String id) {
    state = state.where((p) => p.id != id).toList();
  }
}

final projectsProvider = StateNotifierProvider<ProjectsNotifier, List<ProjectModel>>((ref) {
  return ProjectsNotifier();
});

final todayTasksProvider = Provider<List<TaskModel>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((t) => t.isToday && !t.isCompleted).toList();
});

final completedTasksProvider = Provider<List<TaskModel>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((t) => t.isCompleted).toList();
});

final pendingTasksProvider = Provider<List<TaskModel>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((t) => !t.isCompleted).toList();
});

final activeProjectsProvider = Provider<List<ProjectModel>>((ref) {
  final projects = ref.watch(projectsProvider);
  return projects.where((p) => p.status == ProjectStatus.active).toList();
});

final progressProvider = Provider<double>((ref) {
  final tasks = ref.watch(tasksProvider);
  if (tasks.isEmpty) return 0;
  final completed = tasks.where((t) => t.isCompleted).length;
  return completed / tasks.length;
});

final tasksForDateProvider = Provider.family<List<TaskModel>, DateTime>((ref, date) {
  final tasks = ref.watch(tasksProvider);
  return tasks.where((t) =>
    t.deadline != null &&
    t.deadline!.year == date.year &&
    t.deadline!.month == date.month &&
    t.deadline!.day == date.day
  ).toList();
});