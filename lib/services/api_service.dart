import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:firebase_analytics/firebase_analytics.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.32:8000';

  //static const String baseUrl = 'http://127.0.0.1:8000';

  final Dio _dio = Dio(BaseOptions(baseUrl: baseUrl));
  final _storage = const FlutterSecureStorage();

  // ── Auth ──
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String role,
    String? name,
  ) async {
    final res = await _dio.post(
      '/auth/register',
      data: {'email': email, 'password': password, 'role': role, 'name': name},
    );
    await _storage.write(key: 'token', value: res.data['access_token']);
    return res.data;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    await _storage.write(key: 'token', value: res.data['access_token']);
    return res.data;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'token');
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  // ── Quiz ──
  Future<List<dynamic>> getQuestions(
    String domaine, {
    String? sousdomaine,
  }) async {
    final res = await _dio.get(
      '/quiz/questions',
      queryParameters: {
        'domaine': domaine,
        if (sousdomaine != null) 'sous_domaine': sousdomaine,
      },
    );
    return res.data;
  }

  Future<String?> getRole() async {
    final token = await getToken();
    if (token == null) return null;
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final payload = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    return payload['role'];
  }

  // Récupérer l'user_id depuis le JWT
  Future<int?> getUserId() async {
    final token = await getToken();
    if (token == null) return null;
    final parts = token.split('.');
    final payload = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    return int.tryParse(payload['sub'].toString());
  }

  // Stats utilisateur
  Future<Map<String, dynamic>> getStats(int userId) async {
    final res = await _dio.get('/quiz/stats/$userId');
    return res.data;
  }

  // Sous-domaines
  Future<List<String>> getSousdomaines(String domaine) async {
    final res = await _dio.get(
      '/quiz/sousdomaines',
      queryParameters: {'domaine': domaine},
    );
    return List<String>.from(res.data);
  }

  // Classement
  Future<List<dynamic>> getLeaderboard() async {
    final res = await _dio.get('/quiz/leaderboard');
    return res.data;
  }

  // Sauvegarder résultat avec token
  Future<void> saveResult(String domaine, int score, int total) async {
    final token = await getToken();
    await _dio.post(
      '/quiz/results',
      data: {'domaine': domaine, 'score': score, 'total': total},
      queryParameters: {'token': token},
    );
  }

  // Ajouter une quizz (enseignant)
  Future<void> addQuestion({
    required String domaine,
    required String sousdomaine,
    required String question,
    required String optionA,
    required String optionB,
    required String optionC,
    required String optionD,
    required String reponseCorrecte,
    required String explication,
  }) async {
    final token = await getToken();
    await _dio.post(
      '/quiz/questions/add',
      queryParameters: {
        'token': token,
        'domaine': domaine,
        'sous_domaine': sousdomaine,
        'question': question,
        'option_a': optionA,
        'option_b': optionB,
        'option_c': optionC,
        'option_d': optionD,
        'reponse_correcte': reponseCorrecte,
        'explication': explication,
      },
    );
  }

  Future<List<dynamic>> getTeacherQuestions() async {
    final token = await getToken();
    final res = await _dio.get(
      '/quiz/questions/teacher',
      queryParameters: {'token': token},
    );
    return res.data;
  }

  Future<void> updateQuestion({
    required int id,
    required String question,
    required String optionA,
    required String optionB,
    required String optionC,
    required String optionD,
    required String reponseCorrecte,
    required String explication,
  }) async {
    final token = await getToken();
    await _dio.put(
      '/quiz/questions/$id',
      queryParameters: {
        'token': token,
        'question': question,
        'option_a': optionA,
        'option_b': optionB,
        'option_c': optionC,
        'option_d': optionD,
        'reponse_correcte': reponseCorrecte,
        'explication': explication,
      },
    );
  }

  Future<void> deleteQuestion(int id) async {
    final token = await getToken();
    await _dio.delete('/quiz/questions/$id', queryParameters: {'token': token});
  }

  Future<Map<String, dynamic>> getMe() async {
    final token = await getToken();
    final res = await _dio.get('/auth/me', queryParameters: {'token': token});
    return res.data;
  }

  Future<String> analyzeResults({
    required String domaine,
    required List<Map<String, dynamic>> erreurs,
  }) async {
    final res = await _dio.post(
      '/ai/analyze',
      data: {'domaine': domaine, 'erreurs': erreurs},
    );
    return res.data['analyse'];
  }

  Future<void> setFirstLogin() async {
    await _storage.write(key: 'first_login', value: 'true');
  }

  Future<bool> isFirstLogin() async {
    final val = await _storage.read(key: 'first_login');
    return val == 'true';
  }

  Future<void> clearFirstLogin() async {
    await _storage.delete(key: 'first_login');
  }

  Future<void> setReturningLogin() async {
    await _storage.write(key: 'returning_login', value: 'true');
  }

  Future<bool> isReturningLogin() async {
    final val = await _storage.read(key: 'returning_login');
    return val == 'true';
  }

  Future<void> clearReturningLogin() async {
    await _storage.delete(key: 'returning_login');
  }

  final _analytics = FirebaseAnalytics.instance;

  // Inscription
  Future<void> logRegister(String role) async {
    await _analytics.logSignUp(signUpMethod: role);
  }

  // Connexion
  Future<void> logLogin() async {
    await _analytics.logLogin(loginMethod: 'email');
  }

  // Quiz terminé
  Future<void> logQuizCompleted(String domaine, int score, int total) async {
    await _analytics.logEvent(
      name: 'quiz_completed',
      parameters: {
        'domaine': domaine,
        'score': score,
        'total': total,
        'pct': (score / total * 100).round(),
      },
    );
  }

  // Analyse IA consultée
  Future<void> logAIAnalysis(String domaine) async {
    await _analytics.logEvent(
      name: 'ai_analysis_viewed',
      parameters: {'domaine': domaine},
    );
  }

  Future<int> getTeacherDomainesCount() async {
    final token = await getToken();
    final res = await _dio.get(
      '/quiz/questions/teacher/domaines',
      queryParameters: {'token': token},
    );
    return res.data['count'];
  }
}
