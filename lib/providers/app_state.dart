import "dart:convert";

import "package:flutter/foundation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../models/weekly_plan.dart";
import "../services/deepseek_service.dart";

enum WellnessGoal { loseFat, buildMuscle, maintainWeight, boostEnergy }

extension WellnessGoalLabel on WellnessGoal {
  String get label {
    switch (this) {
      case WellnessGoal.loseFat:
        return "Lose Fat";
      case WellnessGoal.buildMuscle:
        return "Build Muscle";
      case WellnessGoal.maintainWeight:
        return "Maintain Weight";
      case WellnessGoal.boostEnergy:
        return "Boost Energy";
    }
  }

  static WellnessGoal fromStorage(String? value) {
    return WellnessGoal.values.firstWhere(
      (goal) => goal.name == value,
      orElse: () => WellnessGoal.maintainWeight,
    );
  }
}

class AppState extends ChangeNotifier {
  AppState({DeepSeekService? adviceService})
      : _adviceService = adviceService ?? DeepSeekService();

  final DeepSeekService _adviceService;
  SharedPreferences? _preferences;

  String name = "";
  double? weightKg;
  double? heightCm;
  String activityLevel = "Moderately active";
  WellnessGoal goal = WellnessGoal.maintainWeight;
  WeeklyPlan weeklyPlan = WeeklyPlan.defaultPlan();
  String? advice;
  bool isLoading = true;
  bool isAdviceLoading = false;
  String? adviceError;

  Future<void> load() async {
    _preferences = await SharedPreferences.getInstance();
    name = _preferences?.getString("profile.name") ?? "";
    weightKg = _preferences?.getDouble("profile.weightKg");
    heightCm = _preferences?.getDouble("profile.heightCm");
    activityLevel =
        _preferences?.getString("profile.activityLevel") ?? "Moderately active";
    goal = WellnessGoalLabel.fromStorage(_preferences?.getString("goal"));

    final planJson = _preferences?.getString("weeklyPlan");
    if (planJson != null) {
      try {
        weeklyPlan = WeeklyPlan.fromJson(
          Map<String, dynamic>.from(jsonDecode(planJson) as Map),
        );
      } catch (_) {
        weeklyPlan = WeeklyPlan.defaultPlan();
      }
    }
    advice = _preferences?.getString("advice");
    isLoading = false;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String nextName,
    required double? nextWeightKg,
    required double? nextHeightCm,
    required String nextActivityLevel,
  }) async {
    name = nextName.trim();
    weightKg = nextWeightKg;
    heightCm = nextHeightCm;
    activityLevel = nextActivityLevel;
    await _saveProfile();
    notifyListeners();
  }

  Future<void> setGoal(WellnessGoal nextGoal) async {
    goal = nextGoal;
    await _preferences?.setString("goal", goal.name);
    notifyListeners();
  }

  Future<void> setDayType(int index, DayType type) async {
    final days = [...weeklyPlan.days];
    days[index] = days[index].copyWith(type: type);
    weeklyPlan = weeklyPlan.copyWith(days: days);
    await _savePlan();
    notifyListeners();
  }

  Future<void> getAdvice() async {
    isAdviceLoading = true;
    adviceError = null;
    notifyListeners();
    try {
      advice = await _adviceService.getAdvice(
        goal: goal.label,
        profile: {
          "name": name,
          "weightKg": weightKg,
          "heightCm": heightCm,
          "activityLevel": activityLevel,
        },
        weeklyPlan: weeklyPlan.days
            .map((day) => {"day": day.day, "type": day.type.label})
            .toList(),
      );
      await _preferences?.setString("advice", advice ?? "");
    } catch (error) {
      adviceError = error.toString().replaceFirst("Exception: ", "");
    } finally {
      isAdviceLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveProfile() async {
    await _preferences?.setString("profile.name", name);
    await _preferences?.setString("profile.activityLevel", activityLevel);
    if (weightKg == null) {
      await _preferences?.remove("profile.weightKg");
    } else {
      await _preferences?.setDouble("profile.weightKg", weightKg!);
    }
    if (heightCm == null) {
      await _preferences?.remove("profile.heightCm");
    } else {
      await _preferences?.setDouble("profile.heightCm", heightCm!);
    }
  }

  Future<void> _savePlan() async {
    await _preferences?.setString("weeklyPlan", jsonEncode(weeklyPlan.toJson()));
  }
}