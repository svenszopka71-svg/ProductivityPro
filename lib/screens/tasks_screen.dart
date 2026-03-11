import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

final taskFilterProvider = StateProvider<String>((ref) => 'alle');

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final allTasks = ref.watch(tasksProvider);
    
    List<TaskModel> tasks;
    switch (filter) {
      case 'heute': tasks = allTasks.where((t) => t.isToday).toList(); break;
      case 'erledigt': tasks = allTasks.where((t) => t.isCompleted).toList(); break;
      default: tasks = allTasks;
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Aufgaben'), actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.filter_list_rounded, color: Colors.white),
          onSelected: (v) => ref.read(taskFilterProvider.notifier).state = v,
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'alle', child: Text('Alle')),
            const PopupMenuItem(value: 'heute', child: Text('Heute')),
            const PopupMenuItem(value: 'erledigt', child: Text('Erledigt')),
          ],
        ),
      ]),
      body: tasks.isEmpty 
        ? Center(child: Text('Keine Aufgaben', style: GoogleFonts.inter(color: AppTheme.mutedText)))
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: tasks.length,
            itemBuilder: (ctx, i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TaskItem(task: tasks[i], onToggle: () => ref.read(tasksProvider.notifier).toggleTask(tasks[i].id))
                  .animate().fadeIn(delay: Duration(milliseconds: i * 50)),
            ),
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context, ref),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    Priority priority = Priority.medium;
    
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
              const Gap(20),
              Text('Neue Aufgabe', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
              const Gap(16),
              TextField(controller: titleCtrl, style: GoogleFonts.inter(color: Colors.white), decoration: const InputDecoration(hintText: 'Aufgabentitel')),
              const Gap(16),
              Row(children: Priority.values.map((p) {
                final isSel = priority == p;
                return Expanded(child: GestureDetector(
                  onTap: () => setState(() => priority = p),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSel ? (p == Priority.high ? AppTheme.tertiary : p == Priority.medium ? AppTheme.amber : AppTheme.secondary) : AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(8), border: Border.all(color: isSel ? Colors.transparent : AppTheme.border),
                    ),
                    child: Center(child: Text(p == Priority.high ? 'Hoch' : p == Priority.medium ? 'Mittel' : 'Niedrig', 
                      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: isSel ? Colors.white : AppTheme.mutedText))),
                  ),
                ));
              }).toList()),
              const Gap(20),
              SizedBox(width: double.infinity, child: FilledButton(
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty) {
                    ref.read(tasksProvider.notifier).addTask(TaskModel(id: const Uuid().v4(), title: titleCtrl.text, priority: priority, createdAt: DateTime.now()));
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Erstellen'),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskItem extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  const _TaskItem({required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: task.isCompleted ? AppTheme.secondary.withOpacity(0.3) : AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle, color: task.isCompleted ? AppTheme.secondary : Colors.transparent,
                border: Border.all(color: task.isCompleted ? AppTheme.secondary : AppTheme.mutedText, width: 2),
              ),
              child: task.isCompleted ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
            ),
            const Gap(14),
            Expanded(child: Text(task.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, 
              color: task.isCompleted ? AppTheme.mutedText : Colors.white, decoration: task.isCompleted ? TextDecoration.lineThrough : null))),
            Container(width: 4, height: 40, decoration: BoxDecoration(color: task.priorityColor, borderRadius: BorderRadius.circular(2))),
          ],
        ),
      ),
    );
  }
}