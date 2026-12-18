import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/gemini_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class GeminiRecommendationCard extends StatefulWidget {
  const GeminiRecommendationCard({super.key});

  @override
  State<GeminiRecommendationCard> createState() =>
      _GeminiRecommendationCardState();
}

class _GeminiRecommendationCardState extends State<GeminiRecommendationCard> {
  bool _isLoading = false;
  String? _recommendationText;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Pre-fetch or load recommendation if needed
  }

  Future<void> _fetchRecommendation(
    UserProfile user,
    List<WorkoutItem> workouts,
  ) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await GeminiService.fetchWorkoutRecommendations(
        user: user,
        recentWorkouts: workouts,
      );
      if (mounted) {
        setState(() {
          _recommendationText = result;
        });
      }
    } on GeminiApiException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error.message;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final user = state.userProfile;
    final workouts = state.filteredWorkouts;
    final bool isApiKeySet = GeminiService.isApiKeyConfigured;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentOrangeLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.psychology_outlined,
                      color: AppColors.accentOrange,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rekomendasi Olahraga AI',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkCharcoal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Berdasarkan profil & data fisik',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (_recommendationText != null && !_isLoading)
                IconButton(
                  onPressed: () => _fetchRecommendation(user, workouts),
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  tooltip: 'Perbarui Rekomendasi',
                ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 16),

          // Content Area
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Center(
                child: Column(
                  children: [
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.accentOrange,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Menyusun rekomendasi latihan dengan Gemini AI...',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (_errorMessage != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.red,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _fetchRecommendation(user, workouts),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            )
          else if (_recommendationText == null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dapatkan program latihan harian yang disesuaikan dengan profil tubuh (${user.heightCm} cm, ${user.weightKg} kg, target: ${user.tujuan}).',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.darkCharcoal,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _fetchRecommendation(user, workouts),
                    icon: const Icon(
                      Icons.auto_awesome,
                      size: 18,
                      color: AppColors.accentOrange,
                    ),
                    label: Text(
                      isApiKeySet
                          ? 'Generate Rekomendasi Latihan'
                          : 'Aktifkan Rekomendasi Gemini AI',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkCharcoal,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: AppColors.cardBorder,
                        width: 1.2,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardSubtleBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _recommendationText!,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.darkCharcoal,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _fetchRecommendation(user, workouts),
                      icon: const Icon(
                        Icons.refresh,
                        size: 16,
                        color: AppColors.accentOrange,
                      ),
                      label: const Text(
                        'Muat Ulang',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
