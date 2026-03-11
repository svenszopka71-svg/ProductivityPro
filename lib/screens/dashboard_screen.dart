import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final todayTasks = ref.watch(todayTasksProvider);
    final projects = ref.watch(activeProjectsProvider);
    final progress = ref.watch(progressProvider);
    final completedCount = tasks.where((t) => t.isCompleted).length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context).animate().fadeIn(duration: 300.ms),
                    const Gap(24),
                    _buildProgressCard(progress, completedCount, tasks.length).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                    const Gap(20),
                    if (todayTasks.isNotEmpty) ...[
                      Text('Heute fällig', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)).animate().fadeIn(delay: 150.ms),
                      const Gap(12),
                      ...todayTasks.asMap().entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8), child: _TaskCard(task: e.value).animate().fadeIn(delay: Duration(milliseconds: 180 + e.key * 50)))),
                    ],
                    const Gap(20),
                    Text('Aktive Projekte', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)).animate().fadeIn(delay: 200.ms),
                    const Gap(12),
                    ...projects.asMap().entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8), child: _ProjectCard(project: e.value).animate().fadeIn(delay: Duration(milliseconds: 230 + e.key * 50)))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Guten Morgen' : hour < 17 ? 'Guten Tag' : 'Guten Abend';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(greeting + ' 👋', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.mutedText)),
        const Gap(4),
        Text('ProductivityPro', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }

  Widget _buildProgressCard(double progress, int completed, int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary.withOpacity(0.2), AppTheme.primary.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              children: [
                Center(
                  child: SizedBox(
                    width: 70,
                    height: 70,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: AppTheme.border,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
                    ),
                  ),
                ),
                Center(child: Text('${(progress * 100).round()}%', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white))),
              ],
            ),
          ),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Fortschritt', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                const Gap(4),
                Text('$completed von $total Aufgaben erledigt', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.mutedText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
      child: Row(
        children: [
          Container(width: 8, height: 40, decoration: BoxDecoration(color: task.priorityColor, borderRadius: BorderRadius.circular(4))),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white, decoration: task.isCompleted ? TextDecoration.lineThrough : null)),
                if (task.deadline != null) Text(_formatDeadline(task.deadline!), style: GoogleFonts.inter(fontSize: 11, color: task.isOverdue ? AppTheme.tertiary : AppTheme.mutedText)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: task.priorityColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
            child: Text(task.priorityLabel, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: task.priorityColor)),
          ),
        ],
      ),
    );
  }

  String _formatDeadline(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(now);
    if (diff.isNegative) return 'Überfällig';
    if (diff.inDays == 0) return 'Heute';
    if (diff.inDays == 1) return 'Morgen';
    return '${diff.inDays} Tage';
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectModel project;
  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: project.color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: Icon(project.icon, color: project.color, size: 20),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(project.name, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                Text(project.statusLabel, style: GoogleFonts.inter(fontSize: 11, color: AppTheme.mutedText)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppTheme.mutedText, size: 20),
        ],
      ),
    );
  }
}