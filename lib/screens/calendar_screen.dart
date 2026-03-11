import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});
  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _selectedDate;
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _weekStart = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksForDateProvider(_selectedDate));
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Kalender'), actions: [
        IconButton(icon: const Icon(Icons.today_rounded), onPressed: () => setState(() {
          _selectedDate = DateTime.now();
          _weekStart = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
        })),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(icon: const Icon(Icons.chevron_left_rounded, color: Colors.white), 
              onPressed: () => setState(() { _weekStart = _weekStart.subtract(const Duration(days: 7)); _selectedDate = _weekStart; })),
            Text(DateFormat('d. MMM').format(_weekStart) + ' - ' + DateFormat('d. MMM yyyy').format(_weekStart.add(const Duration(days: 6))),
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            IconButton(icon: const Icon(Icons.chevron_right_rounded, color: Colors.white),
              onPressed: () => setState(() { _weekStart = _weekStart.add(const Duration(days: 7)); _selectedDate = _weekStart; })),
          ]),
        ),
        SizedBox(
          height: 80,
          child: Row(children: List.generate(7, (i) {
            final date = _weekStart.add(Duration(days: i));
            final isSel = date.day == _selectedDate.day && date.month == _selectedDate.month && date.year == _selectedDate.year;
            final isToday = date.day == DateTime.now().day && date.month == DateTime.now().month && date.year == DateTime.now().year;
            final taskCount = ref.watch(tasksForDateProvider(date)).length;
            return Expanded(child: GestureDetector(
              onTap: () => setState(() => _selectedDate = date),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: isSel ? AppTheme.primary : AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: isToday && !isSel ? Border.all(color: AppTheme.primary, width: 2) : null,
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(DateFormat('E').format(date).substring(0, 2), style: GoogleFonts.inter(fontSize: 11, color: isSel ? Colors.white70 : AppTheme.mutedText)),
                  const Gap(4),
                  Text(date.day.toString(), style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                  if (taskCount > 0)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: isSel ? Colors.white : AppTheme.secondary, shape: BoxShape.circle),
                    ),
                ]),
              ),
            ));
          })),
        ).animate().fadeIn(delay: 100.ms),
        const Gap(16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Text(DateFormat('EEEE, d. MMMM').format(_selectedDate), style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            const Spacer(),
            Text(tasks.length.toString() + ' Aufgaben', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.mutedText)),
          ]),
        ).animate().fadeIn(delay: 150.ms),
        const Gap(12),
        Expanded(
          child: tasks.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.event_available_rounded, size: 48, color: AppTheme.mutedText),
                const Gap(12),
                Text('Keine Aufgaben für diesen Tag', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.mutedText)),
              ]))
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: tasks.length,
                itemBuilder: (ctx, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(children: [
                      Container(
                        width: 4,
                        height: 35,
                        decoration: BoxDecoration(color: tasks[i].priorityColor, borderRadius: BorderRadius.circular(2)),
                      ),
                      const Gap(12),
                      Expanded(child: Text(tasks[i].title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))),
                      if (tasks[i].isCompleted)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: AppTheme.secondary, shape: BoxShape.circle),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                        )
                      else
                        Icon(Icons.circle_outlined, color: tasks[i].priorityColor, size: 20),
                    ]),
                  ).animate().fadeIn(delay: Duration(milliseconds: 200 + i * 50)),
                ),
              ),
        ),
      ]),
    );
  }
}