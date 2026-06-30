import 'package:shared_preferences/shared_preferences.dart';

class GameStorage {
  Future<void> saveScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    int totalScore = prefs.getInt('totalScore') ?? 0;
    await prefs.setInt('totalScore', totalScore + score);
  }

  Future<void> saveHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    int highScore = prefs.getInt('highScore') ?? 0;
    if (score > highScore) {
      await prefs.setInt('highScore', score);
    }
  }

  Future<void> saveAchievement(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> achievements = prefs.getStringList('achievements') ?? [];
    if (!achievements.contains(id)) {
      achievements.add(id);
      await prefs.setStringList('achievements', achievements);
    }
  }
}
