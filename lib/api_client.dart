import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class PickedUpload {
  PickedUpload({
    required this.name,
    required this.bytes,
  });

  final String name;
  final Uint8List bytes;
}

class UserProfile {
  UserProfile({
    required this.id,
    required this.email,
    required this.isActive,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int? ?? 0,
      email: json['email'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? false,
    );
  }

  final int id;
  final String email;
  final bool isActive;
}

class Lecture {
  Lecture({
    required this.id,
    required this.userId,
    required this.title,
    required this.courseName,
    required this.audioPath,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.transcript,
    this.summaryOriginal,
    this.summaryRussian,
    this.keyTerms = const <KeyTerm>[],
    this.errorMessage,
  });

  factory Lecture.fromJson(Map<String, dynamic> json) {
    return Lecture(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      audioPath: json['audioPath'] as String? ?? '',
      status: json['status'] as String? ?? '',
      transcript: json['transcript'] as String?,
      summaryOriginal: json['summaryOriginal'] as String?,
      summaryRussian: json['summaryRussian'] as String?,
      keyTerms: (json['keyTerms'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(KeyTerm.fromJson)
          .toList(),
      errorMessage: json['errorMessage'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
    );
  }

  final String id;
  final int userId;
  final String title;
  final String courseName;
  final String audioPath;
  final String status;
  final String? transcript;
  final String? summaryOriginal;
  final String? summaryRussian;
  final List<KeyTerm> keyTerms;
  final String? errorMessage;
  final String createdAt;
  final String updatedAt;
}

class KeyTerm {
  KeyTerm({
    required this.term,
    required this.originalExplanation,
    required this.russianExplanation,
  });

  factory KeyTerm.fromJson(Map<String, dynamic> json) {
    return KeyTerm(
      term: json['term'] as String? ?? '',
      originalExplanation: json['originalExplanation'] as String? ?? '',
      russianExplanation: json['russianExplanation'] as String? ?? '',
    );
  }

  final String term;
  final String originalExplanation;
  final String russianExplanation;
}

class LectureQuiz {
  LectureQuiz({
    required this.id,
    required this.lectureId,
    required this.type,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
    required this.difficulty,
    required this.createdAt,
  });

  factory LectureQuiz.fromJson(Map<String, dynamic> json) {
    return LectureQuiz(
      id: json['id'] as String? ?? '',
      lectureId: json['lectureId'] as String? ?? '',
      type: json['type'] as String? ?? '',
      question: json['question'] as String? ?? '',
      options: (json['options'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(),
      answer: json['answer'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  final String id;
  final String lectureId;
  final String type;
  final String question;
  final List<String> options;
  final String answer;
  final String explanation;
  final String difficulty;
  final String createdAt;
}

class LectureDetail {
  LectureDetail({
    required this.lecture,
    required this.quizzes,
  });

  factory LectureDetail.fromJson(Map<String, dynamic> json) {
    return LectureDetail(
      lecture: Lecture.fromJson(json['lecture'] as Map<String, dynamic>? ?? const {}),
      quizzes: (json['quizzes'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LectureQuiz.fromJson)
          .toList(),
    );
  }

  final Lecture lecture;
  final List<LectureQuiz> quizzes;
}

class ProcessLectureResult {
  ProcessLectureResult({
    required this.lecture,
    required this.quizzes,
  });

  factory ProcessLectureResult.fromJson(Map<String, dynamic> json) {
    return ProcessLectureResult(
      lecture: Lecture.fromJson(json['lecture'] as Map<String, dynamic>? ?? const {}),
      quizzes: (json['quizzes'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LectureQuiz.fromJson)
          .toList(),
    );
  }

  final Lecture lecture;
  final List<LectureQuiz> quizzes;
}

class QuizAttemptResult {
  QuizAttemptResult({
    required this.attemptId,
    required this.correct,
    required this.total,
    required this.score,
  });

  factory QuizAttemptResult.fromJson(Map<String, dynamic> json) {
    return QuizAttemptResult(
      attemptId: json['attemptId'] as String? ?? '',
      correct: json['correct'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
      score: json['score'] as int? ?? 0,
    );
  }

  final String attemptId;
  final int correct;
  final int total;
  final int score;
}

class StudyPlanItem {
  StudyPlanItem({
    required this.date,
    required this.task,
  });

  factory StudyPlanItem.fromJson(Map<String, dynamic> json) {
    return StudyPlanItem(
      date: json['date'] as String? ?? '',
      task: json['task'] as String? ?? '',
    );
  }

  final String date;
  final String task;
}

class StudyPlanResult {
  StudyPlanResult({
    required this.course,
    required this.examDate,
    required this.scope,
    required this.plan,
  });

  factory StudyPlanResult.fromJson(Map<String, dynamic> json) {
    return StudyPlanResult(
      course: json['course'] as String? ?? '',
      examDate: json['exam_date'] as String? ?? '',
      scope: json['scope'] as String? ?? '',
      plan: (json['plan'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(StudyPlanItem.fromJson)
          .toList(),
    );
  }

  final String course;
  final String examDate;
  final String scope;
  final List<StudyPlanItem> plan;
}

class SolveSessionState {
  SolveSessionState({
    required this.sessionId,
    required this.prompt,
    required this.stepIndex,
    required this.totalSteps,
    required this.isFinished,
    this.ok,
    this.feedback,
    this.hint,
    this.stepTitle,
    this.attempts = 0,
  });

  factory SolveSessionState.fromJson(Map<String, dynamic> json) {
    return SolveSessionState(
      sessionId: json['session_id'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      stepIndex: json['step_index'] as int? ?? 0,
      totalSteps: json['total_steps'] as int? ?? 0,
      isFinished: json['is_finished'] as bool? ?? false,
      ok: json['ok'] as bool?,
      feedback: json['feedback'] as String?,
      hint: json['hint'] as String?,
      stepTitle: json['step_title'] as String?,
      attempts: json['attempts'] as int? ?? 0,
    );
  }

  final String sessionId;
  final String prompt;
  final int stepIndex;
  final int totalSteps;
  final bool isFinished;
  final bool? ok;
  final String? feedback;
  final String? hint;
  final String? stepTitle;
  final int attempts;
}

class ApiClient {
  ApiClient({
    required this.baseUrl,
    this.token,
  });

  String baseUrl;
  String? token;

  Future<Map<String, dynamic>> health() async {
    final response = await http.get(_uri('/health'));
    return _decodeMap(response);
  }

  Future<UserProfile> register({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      _uri('/auth/register'),
      headers: _jsonHeaders(),
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    return UserProfile.fromJson(_decodeMap(response));
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      _uri('/auth/token'),
      headers: const {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: Uri(queryParameters: {
        'username': email,
        'password': password,
      }).query,
    );
    final payload = _decodeMap(response);
    final accessToken = payload['access_token'] as String? ?? '';
    if (accessToken.isEmpty) {
      throw ApiException('Missing access token in login response');
    }
    token = accessToken;
    return accessToken;
  }

  Future<UserProfile> me() async {
    final response = await http.get(
      _uri('/auth/me'),
      headers: _authHeaders(),
    );
    return UserProfile.fromJson(_decodeMap(response));
  }

  Future<List<Lecture>> listLectures() async {
    final response = await http.get(
      _uri('/lectures'),
      headers: _authHeaders(),
    );
    return _decodeList(response).map(Lecture.fromJson).toList();
  }

  Future<LectureDetail> getLecture(String lectureId) async {
    final response = await http.get(
      _uri('/lectures/$lectureId'),
      headers: _authHeaders(),
    );
    return LectureDetail.fromJson(_decodeMap(response));
  }

  Future<List<LectureQuiz>> listLectureQuizzes(String lectureId) async {
    final response = await http.get(
      _uri('/lectures/$lectureId/quizzes'),
      headers: _authHeaders(),
    );
    return _decodeList(response).map(LectureQuiz.fromJson).toList();
  }

  Future<ProcessLectureResult> processAudio({
    required String title,
    required String courseName,
    required PickedUpload audio,
  }) async {
    final request = http.MultipartRequest('POST', _uri('/lectures/process-audio'));
    request.headers.addAll(_authHeaders());
    request.fields['title'] = title;
    request.fields['courseName'] = courseName;
    request.files.add(
      http.MultipartFile.fromBytes(
        'audio',
        audio.bytes,
        filename: audio.name,
      ),
    );
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return ProcessLectureResult.fromJson(_decodeMap(response));
  }

  Future<QuizAttemptResult> submitQuizAnswers({
    required String lectureId,
    required Map<String, String> answers,
  }) async {
    final response = await http.post(
      _uri('/lectures/$lectureId/quiz-attempts'),
      headers: _authHeaders(json: true),
      body: jsonEncode({
        'answers': answers,
      }),
    );
    return QuizAttemptResult.fromJson(_decodeMap(response));
  }

  Future<StudyPlanResult> createStudyPlan({
    required String course,
    required String examDate,
    required String scope,
    String? startDate,
    required String language,
  }) async {
    final response = await http.post(
      _uri('/study-plan'),
      headers: _optionalAuthJsonHeaders(),
      body: jsonEncode({
        'course': course,
        'exam_date': examDate,
        'scope': scope,
        'start_date': startDate,
        'language': language,
      }),
    );
    return StudyPlanResult.fromJson(_decodeMap(response));
  }

  Future<Map<String, String>> translateEmail({
    required String text,
    required List<String> languages,
  }) async {
    final response = await http.post(
      _uri('/email-translate'),
      headers: _optionalAuthJsonHeaders(),
      body: jsonEncode({
        'text': text,
        'languages': languages,
      }),
    );
    final payload = _decodeMap(response);
    final translations = payload['translations'] as Map<String, dynamic>? ?? const {};
    return translations.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<SolveSessionState> createSolveSession({
    required String problem,
    required String problemType,
    required String language,
  }) async {
    final response = await http.post(
      _uri('/solve-problem/sessions'),
      headers: _optionalAuthJsonHeaders(),
      body: jsonEncode({
        'problem': problem,
        'problem_type': problemType,
        'language': language,
      }),
    );
    return SolveSessionState.fromJson(_decodeMap(response));
  }

  Future<SolveSessionState> getSolveSession(String sessionId) async {
    final response = await http.get(
      _uri('/solve-problem/sessions/$sessionId'),
      headers: _optionalAuthHeaders(),
    );
    return SolveSessionState.fromJson(_decodeMap(response));
  }

  Future<SolveSessionState> submitSolveAnswer({
    required String sessionId,
    required String answer,
  }) async {
    final response = await http.post(
      _uri('/solve-problem/sessions/$sessionId/answer'),
      headers: _optionalAuthJsonHeaders(),
      body: jsonEncode({
        'answer': answer,
      }),
    );
    return SolveSessionState.fromJson(_decodeMap(response));
  }

  Uri _uri(String path) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Map<String, String> _jsonHeaders() => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Map<String, String> _authHeaders({bool json = false}) {
    final value = token;
    if (value == null || value.isEmpty) {
      throw ApiException('Login is required for this request.');
    }
    return {
      if (json) ..._jsonHeaders() else 'Accept': 'application/json',
      'Authorization': 'Bearer $value',
    };
  }

  Map<String, String> _optionalAuthHeaders() {
    final headers = <String, String>{'Accept': 'application/json'};
    final value = token;
    if (value != null && value.isNotEmpty) {
      headers['Authorization'] = 'Bearer $value';
    }
    return headers;
  }

  Map<String, String> _optionalAuthJsonHeaders() {
    final headers = <String, String>{..._jsonHeaders()};
    final value = token;
    if (value != null && value.isNotEmpty) {
      headers['Authorization'] = 'Bearer $value';
    }
    return headers;
  }

  Map<String, dynamic> _decodeMap(http.Response response) {
    final payload = _decodeBody(response);
    if (payload is Map<String, dynamic>) {
      return payload;
    }
    throw ApiException('Unexpected response payload', statusCode: response.statusCode);
  }

  List<Map<String, dynamic>> _decodeList(http.Response response) {
    final payload = _decodeBody(response);
    if (payload is List) {
      return payload.whereType<Map<String, dynamic>>().toList();
    }
    throw ApiException('Unexpected response payload', statusCode: response.statusCode);
  }

  dynamic _decodeBody(http.Response response) {
    final isJson = response.body.trim().isNotEmpty;
    final decoded = isJson ? jsonDecode(response.body) : null;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String message = 'Request failed (${response.statusCode})';
    if (decoded is Map<String, dynamic>) {
      final detail = decoded['detail'];
      if (detail is String && detail.isNotEmpty) {
        message = detail;
      } else if (detail is List && detail.isNotEmpty) {
        message = detail.join(', ');
      }
    }
    throw ApiException(message, statusCode: response.statusCode);
  }
}
