import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(provider != null, 'No AppStateProvider found in context');
    return provider!.notifier!;
  }
}

List<MealEntry> _createDemoMeals() => [
      MealEntry(
        id: 'm1',
        categoryTime: 'SARAPAN · 07.15',
        title: 'Oatmeal & Telur Rebus',
        totalCalories: 450,
        portionInfo: '1 porsi · 250g',
        estimateInfo: 'Pencatatan mandiri',
        proteinG: 25,
        carbsG: 50,
        fatG: 12,
        ingredients: [
          Ingredient(name: 'Oatmeal', detail: '50g', calories: 150),
          Ingredient(name: 'Telur Rebus', detail: '2 butir', calories: 140),
          Ingredient(name: 'Susu Low Fat', detail: '200ml', calories: 160),
        ],
      ),
      MealEntry(
        id: 'm2',
        categoryTime: 'SIANG · 12.30',
        title: 'Nasi Merah & Dada Ayam Grill',
        totalCalories: 600,
        portionInfo: '1 porsi · 350g',
        estimateInfo: 'Pencatatan mandiri',
        proteinG: 45,
        carbsG: 65,
        fatG: 10,
        ingredients: [
          Ingredient(name: 'Nasi Merah', detail: '150g', calories: 170),
          Ingredient(name: 'Dada Ayam Grill', detail: '150g', calories: 250),
          Ingredient(name: 'Sayur Bayam & Brokoli', detail: '100g', calories: 80),
          Ingredient(name: 'Minyak Zaitun', detail: '1 sdt', calories: 100),
        ],
      ),
    ];

MealEntry _createCurrentMeal() => MealEntry(
      id: 'm1',
      categoryTime: 'SARAPAN · 07.15',
      title: 'Menu Harian',
      totalCalories: 550,
      portionInfo: '1 porsi',
      estimateInfo: 'Pencatatan mandiri',
      proteinG: 30,
      carbsG: 60,
      fatG: 18,
      ingredients: [
        Ingredient(name: 'Makanan Utama', detail: '1 porsi', calories: 550),
      ],
    );

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = false;
  bool _isGuestMode = false;
  String? _authError;

  UserProfile _userProfile = UserProfile(
    name: 'Pengguna',
    email: '',
    weightKg: 68,
    heightCm: 172,
    targetKcal: 2600,
    targetProteinG: 130,
  );

  int _caloriesConsumed = 0;
  int _proteinConsumed = 0;
  int _exerciseMinutes = 0;

  WorkoutCategory _selectedWorkoutFilter = WorkoutCategory.semua;

  final Map<String, int> _weeklyCalories = {
    'Sen': 0,
    'Sel': 0,
    'Rab': 0,
    'Kam': 0,
    'Jum': 0,
    'Sab': 0,
    'Min': 0,
  };

  final List<WorkoutItem> _workouts = [];

  final List<MealEntry> _meals = _createDemoMeals();

  MealEntry _currentMeal = _createCurrentMeal();

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get isGuestMode => _isGuestMode;
  String? get authError => _authError;
  UserProfile get userProfile => _userProfile;
  int get caloriesConsumed => _caloriesConsumed;
  int get proteinConsumed => _proteinConsumed;
  int get exerciseMinutes => _exerciseMinutes;
  int get remainingCalories => (_userProfile.targetKcal - _caloriesConsumed).clamp(0, 99999);
  WorkoutCategory get selectedWorkoutFilter => _selectedWorkoutFilter;
  Map<String, int> get weeklyCalories => _weeklyCalories;
  List<MealEntry> get meals => _meals;
  MealEntry get currentMeal => _meals.isNotEmpty ? _meals.first : _currentMeal;

  List<WorkoutItem> get filteredWorkouts {
    if (_selectedWorkoutFilter == WorkoutCategory.semua) {
      return _workouts;
    }
    return _workouts.where((w) => w.category == _selectedWorkoutFilter).toList();
  }

  Map<String, dynamic> _recordFromResponse(Map<String, dynamic> response) {
    final data = response['data'];
    return data is Map ? Map<String, dynamic>.from(data) : response;
  }

  int? _recordId(dynamic record) {
    if (record is! Map) return null;
    final id = int.tryParse(record['id']?.toString() ?? '');
    return id != null && id > 0 ? id : null;
  }

  double? _parseGrams(String value) {
    final match = RegExp(r'(\d+(?:[.,]\d+)?)\s*g(?:ram)?\b', caseSensitive: false).firstMatch(value);
    final grams = double.tryParse(match?.group(1)?.replaceAll(',', '.') ?? '');
    return grams != null && grams > 0 && grams <= 999999.99 ? grams : null;
  }

  double _gramsFrom(String value, {double fallback = 100.0}) {
    return _parseGrams(value) ?? fallback;
  }

  double _per100g(double amount, double grams) {
    return double.parse((amount * 100 / grams).toStringAsFixed(2));
  }

  Future<int> _ensureFood({
    required String name,
    required double caloriesPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatPer100g,
    List<dynamic>? catalog,
  }) async {
    final normalizedName = name.trim().toLowerCase();
    final foods = catalog ?? await ApiService.getFoods();
    for (final food in foods) {
      if (food is Map && food['nama']?.toString().trim().toLowerCase() == normalizedName) {
        final id = _recordId(food);
        if (id != null) return id;
      }
    }

    final response = await ApiService.createFood(
      nama: name.trim(),
      kaloriPer100g: caloriesPer100g,
      proteinPer100g: proteinPer100g,
      karboPer100g: carbsPer100g,
      lemakPer100g: fatPer100g,
    );
    final id = _recordId(_recordFromResponse(response));
    if (id == null) {
      throw ApiException('Backend tidak mengembalikan ID makanan yang valid.', 502);
    }
    catalog?.add(_recordFromResponse(response));
    return id;
  }

  Future<int> _ensureExercise({
    required String name,
    required WorkoutCategory category,
  }) async {
    final normalizedName = name.trim().toLowerCase();
    final exercises = await ApiService.getExercises();
    for (final exercise in exercises) {
      if (exercise is Map && exercise['nama']?.toString().trim().toLowerCase() == normalizedName) {
        final id = _recordId(exercise);
        if (id != null) return id;
      }
    }

    final categoryName = switch (category) {
      WorkoutCategory.kardio => 'cardio',
      WorkoutCategory.core => 'core',
      _ => 'strength',
    };
    final metValue = switch (category) {
      WorkoutCategory.kardio => 7.0,
      WorkoutCategory.core => 3.8,
      _ => 5.0,
    };
    final response = await ApiService.createExercise(
      nama: name.trim(),
      kategori: categoryName,
      ototUtama: 'umum',
      metValue: metValue,
    );
    final id = _recordId(_recordFromResponse(response));
    if (id == null) {
      throw ApiException('Backend tidak mengembalikan ID latihan yang valid.', 502);
    }
    return id;
  }

  AppState() {
    _recalculateTotals();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final token = await ApiService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      try {
        final userJson = await ApiService.getMe();
        _userProfile = UserProfile.fromJson(userJson, defaultWeight: _userProfile.weightKg);
        _isLoggedIn = true;
        _isGuestMode = false;
        await refreshDataFromApi();
      } catch (_) {
        await ApiService.clearTokens();
      }
    }
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    _authError = null;
    notifyListeners();

    try {
      await ApiService.login(email, password);
      final userJson = await ApiService.getMe();
      _userProfile = UserProfile.fromJson(userJson, defaultWeight: _userProfile.weightKg);
      _isLoggedIn = true;
      _isGuestMode = false;
      await refreshDataFromApi();
      return null;
    } on ApiException catch (e) {
      _authError = e.message;
      return e.message;
    } catch (e) {
      _authError = 'Gagal terhubung ke server backend API.';
      return _authError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> register(
    String nama,
    String email,
    String password, {
    String jenisKelamin = 'L',
    String tujuan = 'maintain',
    int targetKalori = 2200,
    double targetProtein = 120.0,
    double targetKarbo = 250.0,
    double targetLemak = 70.0,
  }) async {
    _isLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final displayName = nama.trim().isNotEmpty ? nama.trim() : email.split('@').first;
      await ApiService.register(
        nama: displayName,
        email: email,
        password: password,
        jenisKelamin: jenisKelamin,
        tujuan: tujuan,
        targetKalori: targetKalori,
        targetProtein: targetProtein,
        targetKarbo: targetKarbo,
        targetLemak: targetLemak,
      );
      final userJson = await ApiService.getMe();
      _userProfile = UserProfile.fromJson(userJson, defaultWeight: _userProfile.weightKg);
      _isLoggedIn = true;
      _isGuestMode = false;
      await refreshDataFromApi();
      return null;
    } on ApiException catch (e) {
      _authError = e.message;
      return e.message;
    } catch (e) {
      _authError = 'Gagal mendaftar ke server backend API.';
      return _authError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void loginAsGuest() {
    _isLoggedIn = true;
    _isGuestMode = true;
    _userProfile = UserProfile(
      name: 'Pengguna',
      email: 'tamu@fitjournal.local',
      weightKg: 68,
      heightCm: 172,
      targetKcal: 2600,
      targetProteinG: 130,
    );
    notifyListeners();
  }

  Future<void> logout() async {
    if (!_isGuestMode) {
      await ApiService.logout();
    }
    _isLoggedIn = false;
    _isGuestMode = false;
    _workouts.clear();
    _exerciseMinutes = 0;
    _meals
      ..clear()
      ..addAll(_createDemoMeals());
    _currentMeal = _createCurrentMeal();
    _recalculateTotals();
    notifyListeners();
  }

  Future<void> refreshDataFromApi() async {
    if (_isGuestMode) return;
    try {
      try {
        final userJson = await ApiService.getMe();
        _userProfile = UserProfile.fromJson(userJson, defaultWeight: _userProfile.weightKg);
      } catch (e) {
        debugPrint('Failed to refresh user profile: $e');
      }

      try {
        final weightLogs = await ApiService.getBodyWeightLogs();
        if (weightLogs.isNotEmpty) {
          final lastLog = weightLogs.last;
          if (lastLog is Map && lastLog['berat_kg'] != null) {
            final wVal = double.tryParse(lastLog['berat_kg'].toString());
            if (wVal != null) {
              _userProfile = _userProfile.copyWith(weightKg: wVal.round());
            }
          }
        }
      } catch (e) {
        debugPrint('Failed to refresh body weight logs: $e');
      }

      final workoutLogs = await ApiService.getWorkoutLogs();
      final workoutLogItems = await ApiService.getWorkoutLogItems();
      final exercises = await ApiService.getExercises();
      final exercisesById = <int, Map<String, dynamic>>{};
      for (final exercise in exercises) {
        if (exercise is Map) {
          final exerciseId = _recordId(exercise);
          if (exerciseId != null) {
            exercisesById[exerciseId] = Map<String, dynamic>.from(exercise);
          }
        }
      }
      final workoutItemsByLogId = <int, List<Map<String, dynamic>>>{};
      for (final item in workoutLogItems) {
        if (item is! Map) continue;
        final workoutId = int.tryParse(item['workout_log_id']?.toString() ?? '');
        if (workoutId == null) continue;
        workoutItemsByLogId.putIfAbsent(workoutId, () => []).add(Map<String, dynamic>.from(item));
      }

      _workouts.clear();
      int totalMinutes = 0;
      for (var item in workoutLogs) {
        if (item is Map) {
          final workoutData = Map<String, dynamic>.from(item);
          final workoutId = _recordId(workoutData);
          final detailItems = workoutId == null ? <Map<String, dynamic>>[] : workoutItemsByLogId[workoutId] ?? [];
          if (detailItems.isNotEmpty) {
            final linkedExercises = detailItems
                .map((detail) => exercisesById[int.tryParse(detail['exercise_id']?.toString() ?? '') ?? -1])
                .whereType<Map<String, dynamic>>()
                .toList();
            if (workoutData['kategori'] == null && linkedExercises.isNotEmpty) {
              workoutData['kategori'] = linkedExercises.first['kategori'];
            }
            if (workoutData['catatan'] == null || workoutData['catatan'].toString().trim().isEmpty) {
              workoutData['catatan'] = linkedExercises.map((exercise) => exercise['nama']).whereType<String>().toSet().join(' + ');
            }
            if (!workoutData['catatan'].toString().contains(' - ')) {
              workoutData['rincian'] = detailItems
                  .map((detail) => '${detail['reps']} rep${detail['beban_kg'] == null ? '' : ' · ${detail['beban_kg']} kg'}')
                  .join(', ');
            }
          }
          final workoutItem = WorkoutItem.fromJson(workoutData);
          _workouts.add(workoutItem);
          final dur = int.tryParse(
                item['total_durasi_menit']?.toString() ?? item['durasi_menit']?.toString() ?? '0',
              ) ??
              0;
          totalMinutes += dur;
        }
      }
      _exerciseMinutes = totalMinutes;

      final nutritionLogs = await ApiService.getNutritionLogs();
      final nutritionItems = await ApiService.getNutritionLogItems();
      final foods = await ApiService.getFoods();
      final foodsById = <int, String>{};
      for (final food in foods) {
        if (food is Map) {
          final foodId = _recordId(food);
          if (foodId != null) foodsById[foodId] = food['nama']?.toString() ?? 'Makanan';
        }
      }

      final itemsByLogId = <int, List<Map<String, dynamic>>>{};
      for (final item in nutritionItems) {
        if (item is! Map) continue;
        final logId = int.tryParse(item['nutrition_log_id']?.toString() ?? '');
        if (logId == null) continue;
        itemsByLogId.putIfAbsent(logId, () => []).add(Map<String, dynamic>.from(item));
      }

      final today = DateTime.now().toIso8601String().split('T').first;
      final restoredMeals = <MealEntry>[];
      for (final log in nutritionLogs.reversed) {
        if (log is! Map) continue;
        final logId = _recordId(log);
        if (logId == null || log['tanggal']?.toString().split('T').first != today) continue;

        final items = itemsByLogId[logId] ?? [];
        final ingredients = <Ingredient>[];
        final itemIds = <int>[];
        final foodIds = <int>[];
        var totalCalories = 0.0;
        var totalProtein = 0.0;
        var totalCarbs = 0.0;
        var totalFat = 0.0;
        var totalGrams = 0.0;

        for (final item in items) {
          final foodId = int.tryParse(item['food_id']?.toString() ?? '');
          final grams = double.tryParse(item['jumlah_gram']?.toString() ?? '') ?? 0.0;
          final calories = double.tryParse(item['kalori']?.toString() ?? '') ?? 0.0;
          final protein = double.tryParse(item['protein_g']?.toString() ?? '') ?? 0.0;
          final carbs = double.tryParse(item['karbo_g']?.toString() ?? '') ?? 0.0;
          final fat = double.tryParse(item['lemak_g']?.toString() ?? '') ?? 0.0;
          final itemId = _recordId(item);
          if (itemId != null) itemIds.add(itemId);
          if (foodId != null) foodIds.add(foodId);
          totalGrams += grams;
          totalCalories += calories;
          totalProtein += protein;
          totalCarbs += carbs;
          totalFat += fat;
          ingredients.add(
            Ingredient(
              name: foodId == null ? 'Makanan' : foodsById[foodId] ?? 'Makanan #$foodId',
              detail: '${grams.toStringAsFixed(grams.truncateToDouble() == grams ? 0 : 2)}g',
              calories: calories.round(),
            ),
          );
        }

        final mealTime = log['waktu_makan']?.toString() ?? 'makanan';
        final ingredientNames = ingredients.map((item) => item.name).toSet().toList();
        final title = ingredientNames.isEmpty ? 'Catatan makanan' : ingredientNames.join(' + ');
        restoredMeals.add(
          MealEntry(
            id: logId.toString(),
            categoryTime: '${mealTime.toUpperCase()} · $today',
            title: title,
            totalCalories: totalCalories.round(),
            portionInfo: '${totalGrams.toStringAsFixed(totalGrams.truncateToDouble() == totalGrams ? 0 : 2)}g',
            estimateInfo: 'Tersimpan di server',
            proteinG: totalProtein.round(),
            carbsG: totalCarbs.round(),
            fatG: totalFat.round(),
            ingredients: ingredients,
            nutritionLogId: logId,
            nutritionLogItemIds: itemIds,
            foodIds: foodIds,
          ),
        );
      }
      _meals
        ..clear()
        ..addAll(restoredMeals);
      if (_meals.isNotEmpty) {
        _currentMeal = _meals.first;
      }
      _recalculateTotals();
    } catch (e) {
      debugPrint('Error fetching data from backend API: $e');
    }
    notifyListeners();
  }

  void setWorkoutFilter(WorkoutCategory category) {
    _selectedWorkoutFilter = category;
    notifyListeners();
  }

  void toggleCloudBackup(bool value) {
    _userProfile = _userProfile.copyWith(cloudBackupEnabled: value);
    notifyListeners();
  }

  void triggerBackupNow() {
    final now = DateTime.now();
    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final timeStr = '${now.day} ${monthNames[now.month - 1]}, ${now.hour.toString().padLeft(2, '0')}.${now.minute.toString().padLeft(2, '0')}';
    _userProfile = _userProfile.copyWith(lastBackup: timeStr);
    notifyListeners();
  }

  Future<String?> updateUserTargets({
    int? targetKcal,
    int? targetProteinG,
    int? targetCarbsG,
    int? targetFatG,
    int? weightKg,
    int? heightCm,
    String? jenisKelamin,
    String? tujuan,
  }) async {
    _userProfile = _userProfile.copyWith(
      targetKcal: targetKcal ?? _userProfile.targetKcal,
      targetProteinG: targetProteinG ?? _userProfile.targetProteinG,
      targetCarbsG: targetCarbsG ?? _userProfile.targetCarbsG,
      targetFatG: targetFatG ?? _userProfile.targetFatG,
      weightKg: weightKg ?? _userProfile.weightKg,
      heightCm: heightCm ?? _userProfile.heightCm,
      jenisKelamin: jenisKelamin ?? _userProfile.jenisKelamin,
      tujuan: tujuan ?? _userProfile.tujuan,
    );
    notifyListeners();

    if (!_isGuestMode && _userProfile.id != null) {
      try {
        final Map<String, dynamic> updateData = {};
        if (heightCm != null) updateData['tinggi_cm'] = heightCm;
        if (targetKcal != null) updateData['target_kalori'] = targetKcal;
        if (targetProteinG != null) updateData['target_protein'] = targetProteinG;
        if (targetCarbsG != null) updateData['target_karbo'] = targetCarbsG;
        if (targetFatG != null) updateData['target_lemak'] = targetFatG;
        if (jenisKelamin != null) updateData['jenis_kelamin'] = jenisKelamin;
        if (tujuan != null) updateData['tujuan'] = tujuan;
        
        if (updateData.isNotEmpty) {
          await ApiService.updateUserProfile(_userProfile.id!, updateData);
        }

        if (weightKg != null) {
          final today = DateTime.now().toIso8601String().split('T').first;
          await ApiService.logBodyWeight(_userProfile.id!, weightKg.toDouble(), today);
        }
      } catch (e) {
        debugPrint('Failed to sync profile update to server: $e');
        return e.toString();
      }
    }
    return null;
  }

  void updateUserSettings({String? unitSystem, String? workoutReminder, String? exportFormat}) {
    _userProfile = _userProfile.copyWith(
      unitSystem: unitSystem ?? _userProfile.unitSystem,
      workoutReminder: workoutReminder ?? _userProfile.workoutReminder,
      exportFormat: exportFormat ?? _userProfile.exportFormat,
    );
    notifyListeners();
  }

  Map<String, num> _parseWorkoutSet(String subtitle, String value, int durationMinutes) {
    final setMatch = RegExp(r'(\d+)\s*(?:set)?\s*[x×]\s*(\d+)', caseSensitive: false)
        .firstMatch(subtitle);
    final fallbackReps = RegExp(r'(\d+)\s*(?:rep|repetisi)', caseSensitive: false).firstMatch(value);
    final setCount = (int.tryParse(setMatch?.group(1) ?? '') ?? 1).clamp(1, 127);
    final reps = (int.tryParse(setMatch?.group(2) ?? fallbackReps?.group(1) ?? '') ?? 0)
        .clamp(0, 2147483647);
    final weightMatch = RegExp(r'(\d+(?:[.,]\d+)?)\s*kg', caseSensitive: false).firstMatch(value);
    final parsedWeight = double.tryParse(weightMatch?.group(1)?.replaceAll(',', '.') ?? '') ?? 0.0;
    final weight = double.parse(parsedWeight.clamp(0, 9999.99).toStringAsFixed(2));
    final setDuration = double.parse((durationMinutes / setCount).toStringAsFixed(2));
    return {
      'sets': setCount,
      'reps': reps,
      'weight': weight,
      'duration': setDuration,
    };
  }

  Future<String?> addWorkout({
    required String title,
    required String subtitle,
    required String value,
    required WorkoutCategory category,
    int durationMinutes = 15,
  }) async {
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}.${now.minute.toString().padLeft(2, '0')}';
    final todayStr = now.toIso8601String().split('T').first;

    Color catColor = const Color(0xFF386B49);
    if (category == WorkoutCategory.kardio) catColor = const Color(0xFFD89B33);
    if (category == WorkoutCategory.core) catColor = const Color(0xFF3B6B77);

    final newItem = WorkoutItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      time: timeStr,
      title: title,
      subtitle: subtitle,
      value: value,
      category: category,
      categoryColor: catColor,
      dateGroup: 'HARI INI',
    );

    _workouts.insert(0, newItem);
    _exerciseMinutes += durationMinutes;
    notifyListeners();

    if (!_isGuestMode && _userProfile.id != null) {
      try {
        final exerciseId = await _ensureExercise(name: title, category: category);
        final workoutResponse = await ApiService.createWorkoutLog(
          _userProfile.id!,
          todayStr,
          durationMinutes,
          totalKaloriTerbakar: (durationMinutes * 7.0),
          catatan:
              '$title - $subtitle [[category:${category.name}]] [[value:${Uri.encodeComponent(value)}]] [[time:$timeStr]]',
        );
        final workoutId = _recordId(_recordFromResponse(workoutResponse));
        if (workoutId == null) {
          throw ApiException('Backend tidak mengembalikan ID log latihan yang valid.', 502);
        }

        final parsedSet = _parseWorkoutSet(subtitle, value, durationMinutes);
        final setCount = parsedSet['sets']!.toInt();
        final regularSetDuration = parsedSet['duration']!.toDouble();
        for (var setNumber = 1; setNumber <= setCount; setNumber++) {
          final setDuration = setNumber == setCount
              ? double.parse(
                  (durationMinutes - regularSetDuration * (setCount - 1)).toStringAsFixed(2),
                )
              : regularSetDuration;
          await ApiService.createWorkoutLogItem(
            workoutLogId: workoutId,
            exerciseId: exerciseId,
            setKe: setNumber,
            reps: parsedSet['reps']!.toInt(),
            bebanKg: parsedSet['weight']!.toDouble(),
            durasiMenit: setDuration,
          );
        }
      } catch (e) {
        debugPrint('Failed to sync workout with backend: $e');
        return e.toString();
      }
    }
    return null;
  }

  void _recalculateTotals() {
    int kcal = 0;
    int prot = 0;
    for (var m in _meals) {
      kcal += m.totalCalories;
      prot += m.proteinG;
    }
    _caloriesConsumed = kcal;
    _proteinConsumed = prot;
    _weeklyCalories['Kam'] = _caloriesConsumed;
  }

  Future<void> _syncMealItems(MealEntry meal) async {
    final logId = meal.nutritionLogId;
    if (logId == null) return;

    final ingredients = meal.ingredients.isEmpty
        ? [Ingredient(name: meal.title, detail: meal.portionInfo, calories: meal.totalCalories)]
        : meal.ingredients;
    final caloriesTotal = ingredients.fold<int>(0, (total, item) => total + item.calories);
    final gramsByIngredient = ingredients.map((item) => _parseGrams(item.detail)).toList();
    final unknownIndexes = <int>[];
    var knownGrams = 0.0;
    for (var index = 0; index < gramsByIngredient.length; index++) {
      final grams = gramsByIngredient[index];
      if (grams == null) {
        unknownIndexes.add(index);
      } else {
        knownGrams += grams;
      }
    }
    if (unknownIndexes.isNotEmpty) {
      final totalPortionGrams = _parseGrams(meal.portionInfo) ?? knownGrams + unknownIndexes.length * 100.0;
      final remainingGrams = (totalPortionGrams - knownGrams).clamp(0.0, 999999.99).toDouble();
      final unknownCalories = unknownIndexes.fold<int>(
        0,
        (total, index) => total + ingredients[index].calories,
      );
      for (final index in unknownIndexes) {
        final portion = unknownCalories > 0
            ? remainingGrams * ingredients[index].calories / unknownCalories
            : remainingGrams / unknownIndexes.length;
        gramsByIngredient[index] = double.parse(portion.clamp(0.01, 999999.99).toStringAsFixed(2));
      }
    }

    final itemIds = <int>[];
    final foodIds = <int>[];
    final foodCatalog = await ApiService.getFoods();

    for (var index = 0; index < ingredients.length; index++) {
      final ingredient = ingredients[index];
      final grams = gramsByIngredient[index] ?? _gramsFrom(meal.portionInfo);
      final ratio = caloriesTotal > 0 ? ingredient.calories / caloriesTotal : 1 / ingredients.length;
      final protein = double.parse((meal.proteinG * ratio).toStringAsFixed(2));
      final carbs = double.parse((meal.carbsG * ratio).toStringAsFixed(2));
      final fat = double.parse((meal.fatG * ratio).toStringAsFixed(2));
      final foodId = await _ensureFood(
        name: ingredient.name,
        caloriesPer100g: _per100g(ingredient.calories.toDouble(), grams),
        proteinPer100g: _per100g(protein, grams),
        carbsPer100g: _per100g(carbs, grams),
        fatPer100g: _per100g(fat, grams),
        catalog: foodCatalog,
      );

      if (index < meal.nutritionLogItemIds.length) {
        final itemId = meal.nutritionLogItemIds[index];
        await ApiService.updateNutritionLogItem(
          id: itemId,
          foodId: foodId,
          jumlahGram: grams,
          kalori: ingredient.calories.toDouble(),
          proteinG: protein,
          carbsG: carbs,
          fatG: fat,
        );
        itemIds.add(itemId);
      } else {
        final response = await ApiService.createNutritionLogItem(
          logId,
          foodId,
          grams,
          ingredient.calories.toDouble(),
          protein,
          carbsG: carbs,
          fatG: fat,
        );
        final itemId = _recordId(_recordFromResponse(response));
        if (itemId == null) {
          throw ApiException('Backend tidak mengembalikan ID item nutrisi yang valid.', 502);
        }
        itemIds.add(itemId);
        meal.nutritionLogItemIds = [
          ...itemIds,
          ...meal.nutritionLogItemIds.skip(itemIds.length),
        ];
      }
      foodIds.add(foodId);
    }

    for (final itemId in meal.nutritionLogItemIds.skip(ingredients.length)) {
      await ApiService.deleteNutritionLogItem(itemId);
    }
    meal
      ..nutritionLogItemIds = itemIds
      ..foodIds = foodIds;
  }

  Future<String?> addMeal(MealEntry meal) async {
    _meals.insert(0, meal);
    _currentMeal = meal;
    _recalculateTotals();
    notifyListeners();

    if (!_isGuestMode && _userProfile.id != null) {
      try {
        String waktuMakan = 'sarapan';
        final lowerCat = meal.categoryTime.toLowerCase();
        if (lowerCat.contains('siang')) {
          waktuMakan = 'siang';
        } else if (lowerCat.contains('malam')) {
          waktuMakan = 'malam';
        } else if (lowerCat.contains('snack')) {
          waktuMakan = 'snack';
        }

        final todayStr = DateTime.now().toIso8601String().split('T').first;
        final response = await ApiService.createNutritionLog(
          _userProfile.id!,
          todayStr,
          waktuMakan,
        );
        final logId = _recordId(_recordFromResponse(response));
        if (logId == null) {
          throw ApiException('Backend tidak mengembalikan ID log nutrisi yang valid.', 502);
        }
        meal.nutritionLogId = logId;
        await _syncMealItems(meal);
      } catch (e) {
        debugPrint('Failed to sync nutrition log with backend: $e');
        return e.toString();
      }
    }
    return null;
  }

  Future<String?> updateMeal(MealEntry meal) async {
    final index = _meals.indexWhere((m) => m.id == meal.id);
    if (index != -1) {
      _meals[index] = meal;
    } else {
      _meals.insert(0, meal);
    }
    _currentMeal = meal;
    _recalculateTotals();
    notifyListeners();

    if (!_isGuestMode && meal.nutritionLogId != null) {
      try {
        await _syncMealItems(meal);
      } catch (e) {
        debugPrint('Failed to sync nutrition update with backend: $e');
        return e.toString();
      }
    }
    return null;
  }

  Future<void> deleteMeal(String id) async {
    MealEntry? meal;
    for (final entry in _meals) {
      if (entry.id == id) {
        meal = entry;
        break;
      }
    }
    if (meal != null && !_isGuestMode && meal.nutritionLogId != null) {
      await ApiService.deleteNutritionLog(meal.nutritionLogId!);
    }
    _meals.removeWhere((m) => m.id == id);
    _recalculateTotals();
    notifyListeners();
  }

  Future<String?> logMealAgain([MealEntry? meal]) async {
    final targetMeal = meal ?? currentMeal;
    final duplicated = MealEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      categoryTime: targetMeal.categoryTime,
      title: '${targetMeal.title} (Lagi)',
      totalCalories: targetMeal.totalCalories,
      portionInfo: targetMeal.portionInfo,
      estimateInfo: targetMeal.estimateInfo,
      proteinG: targetMeal.proteinG,
      carbsG: targetMeal.carbsG,
      fatG: targetMeal.fatG,
      ingredients: targetMeal.ingredients.map((i) => Ingredient(name: i.name, detail: i.detail, calories: i.calories)).toList(),
    );
    return addMeal(duplicated);
  }
}
