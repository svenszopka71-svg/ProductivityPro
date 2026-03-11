import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

class ProjectsScreen extends ConsumerWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final tasks = ref.watch(tasksProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Projekte')),
      body: projects.isEmpty
        ? Center(child: Text('Keine Projekte', style: GoogleFonts.inter(color: AppTheme.mutedText)))
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: projects.length,
            itemBuilder: (ctx, i) {
              final p = projects[i];
              final pTasks = tasks.where((t) => t.projectId == p.id).toList();
              final done = pTasks.where((t) => t.isCompleted).length;
              final progress = pTasks.isEmpty ? 0.0 : done / pTasks.length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppTheme.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: p.color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                          child: Icon(p.icon, color: p.color, size: 24)),
                        const Gap(14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                          Text('${pTasks.length} Aufgaben', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.mutedText)),
                        ])),
                      ]),
                      const Gap(14),
                      ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: progress, minHeight: 6, backgroundColor: AppTheme.border, valueColor: AlwaysStoppedAnimation(p.color))),
                      const Gap(8),
                      Text('$done/${pTasks.length} erledigt', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: p.color)),
                    ],
                  ),
                ).animate().fadeIn(delay: Duration(milliseconds: i * 80)),
              );
            },
          ),
      floatingActionButton: FloatingActionButton(onPressed: () => _showAddProjectDialog(context, ref), child: const Icon(Icons.add_rounded)),
    );
  }

  void _showAddProjectDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    int selColor = 0;
    IconData selIcon = Icons.folder_rounded;
    
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
            const Gap(20),
            Text('Neues Projekt', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
            const Gap(16),
            TextField(controller: nameCtrl, style: GoogleFonts.inter(color: Colors.white), decoration: const InputDecoration(hintText: 'Projektname')),
            const Gap(16),
            Text('Farbe', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
            const Gap(8),
            Row(children: List.generate(AppTheme.projectColors.length, (i) => GestureDetector(
              onTap: () => setState(() => selColor = i),
              child: Container(margin: const EdgeInsets.only(right: 8), width: 36, height: 36, decoration: BoxDecoration(
                color: AppTheme.projectColors[i], shape: BoxShape.circle,
                border: Border.all(color: selColor == i ? Colors.white : Colors.transparent, width: 2)),
                child: selColor == i ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null)))),
            const Gap(16),
            Text('Icon', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
            const Gap(8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _IconOption(icon: Icons.folder_rounded, isSelected: selIcon == Icons.folder_rounded, color: AppTheme.projectColors[selColor], onTap: () => setState(() => selIcon = Icons.folder_rounded)),
              _IconOption(icon: Icons.mobile_friendly_rounded, isSelected: selIcon == Icons.mobile_friendly_rounded, color: AppTheme.projectColors[selColor], onTap: () => setState(() => selIcon = Icons.mobile_friendly_rounded)),
              _IconOption(icon: Icons.campaign_rounded, isSelected: selIcon == Icons.campaign_rounded, color: AppTheme.projectColors[selColor], onTap: () => setState(() => selIcon = Icons.campaign_rounded)),
              _IconOption(icon: Icons.home_rounded, isSelected: selIcon == Icons.home_rounded, color: AppTheme.projectColors[selColor], onTap: () => setState(() => selIcon = Icons.home_rounded)),
              _IconOption(icon: Icons.work_rounded, isSelected: selIcon == Icons.work_rounded, color: AppTheme.projectColors[selColor], onTap: () => setState(() => selIcon = Icons.work_rounded)),
              _IconOption(icon: Icons.school_rounded, isSelected: selIcon == Icons.school_rounded, color: AppTheme.projectColors[selColor], onTap: () => setState(() => selIcon = Icons.school_rounded)),
            ]),
            const Gap(24),
            SizedBox(width: double.infinity, child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.projectColors[selColor]),
              onPressed: () {
                if (nameCtrl.text.isNotEmpty) {
                  ref.read(projectsProvider.notifier).addProject(ProjectModel(
                    id: const Uuid().v4(), name: nameCtrl.text, color: AppTheme.projectColors[selColor], icon: selIcon, createdAt: DateTime.now()));
                  Navigator.pop(ctx);
                }
              }, child: const Text('Erstellen'))),
          ]),
        ),
      ),
    );
  }
}

class _IconOption extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;
  const _IconOption({required this.icon, required this.isSelected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? color : AppTheme.border),
        ),
        child: Icon(icon, color: isSelected ? color : AppTheme.mutedText, size: 22),
      ),
    );
  }
}