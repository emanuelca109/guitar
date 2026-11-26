import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/chords_data.dart';
import '../../data/lessons_data.dart';
import '../../services/storage_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditNameDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Editar Nombre del Estudiante'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Tu nombre o apodo',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final newName = controller.text.trim();
                if (newName.isNotEmpty) {
                  StorageService().updateStudentName(newName);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('¿Reiniciar Progreso?'),
          content: const Text(
            'Se restablecerán a cero tus lecciones completadas, acordes dominados, XP y estadísticas. Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                StorageService().resetAll();
                Navigator.pop(ctx);
              },
              child: const Text('Sí, reiniciar', style: TextStyle(color: AppColors.error)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil y Progreso'),
      ),
      body: ValueListenableBuilder(
        valueListenable: StorageService().progressNotifier,
        builder: (context, progress, child) {
          final totalLessons = LessonsData.lessons.length;
          final totalChords = ChordsData.chords.length;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Avatar & Name Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AppColors.primaryOrange, AppColors.gold],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryOrange.withOpacity(0.4),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.person, color: Colors.black, size: 42),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      progress.studentName,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 18, color: AppColors.textMuted),
                                    onPressed: () => _showEditNameDialog(context, progress.studentName),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryOrange.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Nivel: ${progress.level}',
                                  style: const TextStyle(
                                    color: AppColors.primaryOrange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${progress.xp} XP acumulados',
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Statistics Grid (4 Key Metrics)
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Racha Diaria',
                        '${progress.streakDays} días',
                        Icons.local_fire_department,
                        AppColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Práctica Total',
                        '${progress.totalPracticeMinutes} min',
                        Icons.timer,
                        AppColors.gold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Lecciones',
                        '${progress.completedLessons.length} / $totalLessons',
                        Icons.menu_book,
                        AppColors.info,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Acordes',
                        '${progress.learnedChords.length} / $totalChords',
                        Icons.music_note,
                        AppColors.success,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Badges & Achievements
                const Text(
                  'Insignias Desbloqueadas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildBadgeItem('bienvenida', 'Bienvenido a GuitarLab', Icons.handshake, progress),
                    _buildBadgeItem('primera_cuerda', 'Maestro de Cuerdas', Icons.music_note, progress),
                    _buildBadgeItem('primer_acorde', 'Primer Acorde', Icons.stars, progress),
                    _buildBadgeItem('afinador_pro', 'Afinador Pro', Icons.tune, progress),
                    _buildBadgeItem('maestro_ritmo', 'Pulso de Metrónomo', Icons.speed, progress),
                    _buildBadgeItem('racha_3', 'Racha de 3 Días', Icons.local_fire_department, progress),
                    _buildBadgeItem('diez_acordes', '10 Acordes Dominados', Icons.auto_awesome, progress),
                    _buildBadgeItem('cambio_veloz', 'Dedos Rápidos', Icons.flash_on, progress),
                  ],
                ),

                const SizedBox(height: 32),

                // Reset option
                Center(
                  child: TextButton.icon(
                    onPressed: () => _confirmReset(context),
                    icon: const Icon(Icons.delete_forever, color: AppColors.error, size: 18),
                    label: const Text(
                      'Restablecer datos de progreso local',
                      style: TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeItem(String id, String label, IconData icon, dynamic progress) {
    final isUnlocked = progress.unlockedBadges.contains(id);

    return Container(
      width: 104,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isUnlocked ? AppColors.surfaceElevated : AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUnlocked ? AppColors.gold.withOpacity(0.5) : AppColors.cardBorder.withOpacity(0.4),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: isUnlocked ? AppColors.gold.withOpacity(0.2) : Colors.black26,
            child: Icon(
              icon,
              color: isUnlocked ? AppColors.gold : AppColors.textMuted,
              size: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isUnlocked ? Colors.white : AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

