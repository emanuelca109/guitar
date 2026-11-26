import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/lessons_data.dart';
import '../../services/storage_service.dart';
import 'lesson_detail_screen.dart';

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _levelTabs = [
    {'level': 1, 'name': 'Principiante', 'icon': Icons.looks_one},
    {'level': 2, 'name': 'Básico', 'icon': Icons.looks_two},
    {'level': 3, 'name': 'Intermedio', 'icon': Icons.looks_3},
    {'level': 4, 'name': 'Avanzado', 'icon': Icons.looks_4},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Curso de Guitarra'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primaryOrange,
          labelColor: AppColors.primaryOrange,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: _levelTabs.map((tab) {
            return Tab(
              text: 'Nivel ${tab['level']}: ${tab['name']}',
              icon: Icon(tab['icon'] as IconData, size: 18),
            );
          }).toList(),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: StorageService().progressNotifier,
        builder: (context, progress, _) {
          final totalLessons = LessonsData.lessons.length;
          final completedCount = progress.completedLessons.length;
          final percent = totalLessons > 0 ? (completedCount / totalLessons).clamp(0.0, 1.0) : 0.0;

          return Column(
            children: [
              // Course Progress Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                color: AppColors.surfaceElevated,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Progreso General del Curso',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                              ),
                              Text(
                                '${(percent * 100).toInt()}%',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.gold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: percent,
                              minHeight: 8,
                              backgroundColor: AppColors.cardBorder,
                              valueColor: const AlwaysStoppedAnimation(AppColors.primaryOrange),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Text(
                        '$completedCount / $totalLessons',
                        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              // TabBar Views for each level
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [1, 2, 3, 4].map((lvl) {
                    final levelLessons = LessonsData.lessons.where((l) => l.levelNumber == lvl).toList();

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      physics: const BouncingScrollPhysics(),
                      itemCount: levelLessons.length,
                      itemBuilder: (context, index) {
                        final lesson = levelLessons[index];
                        final isCompleted = progress.completedLessons.contains(lesson.id);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isCompleted ? AppColors.success.withOpacity(0.5) : AppColors.cardBorder,
                              width: isCompleted ? 1.5 : 1,
                            ),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LessonDetailScreen(lesson: lesson),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                children: [
                                  // Lesson Icon or Checkmark
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: isCompleted
                                          ? AppColors.success.withOpacity(0.15)
                                          : AppColors.primaryOrange.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isCompleted ? Icons.check_circle : lesson.icon,
                                      color: isCompleted ? AppColors.success : AppColors.primaryOrange,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Lesson info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          lesson.title,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          lesson.subtitle,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.timer_outlined, size: 14, color: AppColors.textMuted),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${lesson.durationMinutes} min',
                                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                            ),
                                            const SizedBox(width: 12),
                                            const Icon(Icons.star, size: 14, color: AppColors.gold),
                                            const SizedBox(width: 4),
                                            Text(
                                              '+${lesson.xpReward} XP',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.gold,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  const Icon(
                                    Icons.chevron_right,
                                    color: AppColors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

