import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api_client.dart';
import 'l10n/app_localizations.dart';

class StudyServiceApp extends StatefulWidget {
  const StudyServiceApp({super.key});

  @override
  State<StudyServiceApp> createState() => _StudyServiceAppState();
}

class _StudyServiceAppState extends State<StudyServiceApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'AI Study Assistant',
          locale: Locale(_controller.localeCode),
          supportedLocales: const [
            Locale('zh'),
            Locale('ko'),
            Locale('ru'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF7FAFC),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Color(0xFF0F172A),
              elevation: 0,
              centerTitle: false,
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFD7E3F4)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFD7E3F4)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
              ),
            ),
          ),
          home: MainNavigationScreen(controller: _controller),
        );
      },
    );
  }
}

class AppController extends ChangeNotifier {
  AppController()
      : baseUrl = _defaultBaseUrl(),
        _api = ApiClient(baseUrl: _defaultBaseUrl());

  final ApiClient _api;

  String baseUrl;
  String localeCode = 'zh';
  String? token;
  UserProfile? currentUser;

  ApiClient get api {
    _api.baseUrl = baseUrl;
    _api.token = token;
    return _api;
  }

  bool get isLoggedIn => token != null && token!.isNotEmpty;

  void changeLanguage(String code) {
    if (localeCode == code) {
      return;
    }
    localeCode = code;
    notifyListeners();
  }

  void setBaseUrl(String value) {
    final trimmed = value.trim().replaceAll(RegExp(r'/$'), '');
    if (trimmed.isEmpty || trimmed == baseUrl) {
      return;
    }
    baseUrl = trimmed;
    notifyListeners();
  }

  Future<Map<String, dynamic>> checkHealth() => api.health();

  Future<UserProfile> register({
    required String email,
    required String password,
  }) async {
    final user = await api.register(email: email, password: password);
    currentUser = user;
    notifyListeners();
    return user;
  }

  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    token = await api.login(email: email, password: password);
    final user = await api.me();
    currentUser = user;
    notifyListeners();
    return user;
  }

  Future<UserProfile> refreshMe() async {
    final user = await api.me();
    currentUser = user;
    notifyListeners();
    return user;
  }

  void logout() {
    token = null;
    currentUser = null;
    notifyListeners();
  }
}

String _defaultBaseUrl() {
  if (kIsWeb) {
    return 'http://127.0.0.1:8000';
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return 'http://10.0.2.2:8000';
    default:
      return 'http://127.0.0.1:8000';
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = <Widget>[
      HomeScreen(controller: widget.controller),
      RecordingScreen(controller: widget.controller),
      AISummaryScreen(controller: widget.controller),
      QuizScreen(controller: widget.controller),
      PlannerScreen(controller: widget.controller),
      MailTranslateScreen(controller: widget.controller),
      SolverScreen(controller: widget.controller),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          PopupMenuButton<String>(
            onSelected: widget.controller.changeLanguage,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'zh', child: Text('中文')),
              PopupMenuItem(value: 'ko', child: Text('한국어')),
              PopupMenuItem(value: 'ru', child: Text('Русский')),
            ],
            icon: const Icon(Icons.language),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: l10n.home),
          BottomNavigationBarItem(icon: const Icon(Icons.upload_file_outlined), label: l10n.recording),
          BottomNavigationBarItem(icon: const Icon(Icons.menu_book_outlined), label: l10n.aiSummary),
          BottomNavigationBarItem(icon: const Icon(Icons.quiz_outlined), label: l10n.quiz),
          BottomNavigationBarItem(icon: const Icon(Icons.event_note_outlined), label: l10n.planner),
          BottomNavigationBarItem(icon: const Icon(Icons.translate_outlined), label: l10n.mail),
          BottomNavigationBarItem(icon: const Icon(Icons.psychology_outlined), label: l10n.solver),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _baseUrlController;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _loading = false;
  String? _healthStatus;

  @override
  void initState() {
    super.initState();
    _baseUrlController = TextEditingController(text: widget.controller.baseUrl);
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action();
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.controller.currentUser;
    return _PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Backend connection',
            subtitle: 'Point the app at your FastAPI server, then verify health and sign in.',
          ),
          _SectionCard(
            child: Column(
              children: [
                TextField(
                  controller: _baseUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Backend base URL',
                    hintText: 'http://127.0.0.1:8000',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _loading
                            ? null
                            : () {
                                widget.controller.setBaseUrl(_baseUrlController.text);
                                _showMessage('Backend URL updated.');
                              },
                        child: const Text('Save URL'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loading
                            ? null
                            : () => _run(() async {
                                  widget.controller.setBaseUrl(_baseUrlController.text);
                                  final response = await widget.controller.checkHealth();
                                  if (!mounted) {
                                    return;
                                  }
                                  setState(() {
                                    _healthStatus = response['status']?.toString() ?? 'unknown';
                                  });
                                  _showMessage('Health check succeeded.');
                                }),
                        child: const Text('Check health'),
                      ),
                    ),
                  ],
                ),
                if (_healthStatus != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      avatar: const Icon(Icons.favorite_outline, size: 18),
                      label: Text('Server status: $_healthStatus'),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Tip: Android emulator usually needs 10.0.2.2, while desktop, iOS simulator, and web can use 127.0.0.1. On a physical device, use your computer LAN IP.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionHeader(
            title: 'Authentication',
            subtitle: 'Register a user, log in for protected lecture APIs, and inspect the active identity.',
          ),
          _SectionCard(
            child: Column(
              children: [
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton(
                      onPressed: _loading
                          ? null
                          : () => _run(() async {
                                widget.controller.setBaseUrl(_baseUrlController.text);
                                final user = await widget.controller.register(
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text,
                                );
                                _showMessage('Registered ${user.email}. Now log in to get a token.');
                              }),
                      child: const Text('Register'),
                    ),
                    FilledButton.tonal(
                      onPressed: _loading
                          ? null
                          : () => _run(() async {
                                widget.controller.setBaseUrl(_baseUrlController.text);
                                final user = await widget.controller.login(
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text,
                                );
                                _showMessage('Logged in as ${user.email}.');
                              }),
                      child: const Text('Login'),
                    ),
                    OutlinedButton(
                      onPressed: _loading
                          ? null
                          : () => _run(() async {
                                final user = await widget.controller.refreshMe();
                                _showMessage('Current user: ${user.email}');
                              }),
                      child: const Text('Refresh me'),
                    ),
                    OutlinedButton(
                      onPressed: _loading
                          ? null
                          : () {
                                widget.controller.logout();
                                _showMessage('Logged out.');
                              },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _UserSummary(user: user, isLoggedIn: widget.controller.isLoggedIn),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _courseController = TextEditingController();
  PickedUpload? _selectedFile;
  bool _loading = false;
  ProcessLectureResult? _result;

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    super.dispose();
  }

  Future<void> _pickAudio() async {
    final picked = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: const ['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac'],
    );
    final file = picked?.files.single;
    if (file == null || file.bytes == null) {
      return;
    }
    setState(() {
      _selectedFile = PickedUpload(name: file.name, bytes: file.bytes!);
    });
  }

  Future<void> _submit() async {
    if (!widget.controller.isLoggedIn) {
      _showMessage('Login first. Lecture APIs require a bearer token.');
      return;
    }
    if (_selectedFile == null) {
      _showMessage('Pick an audio file first.');
      return;
    }

    setState(() => _loading = true);
    try {
      final result = await widget.controller.api.processAudio(
        title: _titleController.text.trim(),
        courseName: _courseController.text.trim(),
        audio: _selectedFile!,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
      });
      _showMessage('Lecture uploaded and processed.');
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Lecture upload',
            subtitle: 'Send title, courseName, and audio to `/lectures/process-audio`.',
          ),
          _SectionCard(
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Lecture title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _courseController,
                  decoration: const InputDecoration(labelText: 'Course name'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _loading ? null : _pickAudio,
                        icon: const Icon(Icons.audio_file_outlined),
                        label: Text(_selectedFile?.name ?? 'Pick audio file'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: const Text('Upload & process'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 24),
            const _SectionHeader(
              title: 'Latest result',
              subtitle: 'The backend returns lecture metadata plus generated quizzes.',
            ),
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LectureMeta(lecture: _result!.lecture),
                  const SizedBox(height: 16),
                  if ((_result!.lecture.summaryOriginal ?? '').isNotEmpty) ...[
                    const Text('Original summary', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SelectableText(_result!.lecture.summaryOriginal!),
                    const SizedBox(height: 16),
                  ],
                  if ((_result!.lecture.summaryRussian ?? '').isNotEmpty) ...[
                    const Text('Russian summary', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SelectableText(_result!.lecture.summaryRussian!),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    'Generated quizzes: ${_result!.quizzes.length}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AISummaryScreen extends StatefulWidget {
  const AISummaryScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AISummaryScreen> createState() => _AISummaryScreenState();
}

class _AISummaryScreenState extends State<AISummaryScreen> {
  bool _loading = false;
  List<Lecture> _lectures = const [];
  LectureDetail? _selectedDetail;

  Future<void> _refreshLectures() async {
    if (!widget.controller.isLoggedIn) {
      _showMessage('Login first to list your lectures.');
      return;
    }
    setState(() => _loading = true);
    try {
      final lectures = await widget.controller.api.listLectures();
      if (!mounted) {
        return;
      }
      setState(() {
        _lectures = lectures;
        if (lectures.isEmpty) {
          _selectedDetail = null;
        }
      });
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadDetail(String lectureId) async {
    setState(() => _loading = true);
    try {
      final detail = await widget.controller.api.getLecture(lectureId);
      if (!mounted) {
        return;
      }
      setState(() {
        _selectedDetail = detail;
      });
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Lecture library',
            subtitle: 'Inspect transcripts, AI summaries, key terms, and quiz counts from the backend.',
          ),
          _SectionCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.controller.isLoggedIn
                        ? 'Connected as ${widget.controller.currentUser?.email ?? 'token holder'}'
                        : 'Protected endpoint: sign in first.',
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: _loading ? null : _refreshLectures,
                  child: const Text('Refresh lectures'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_lectures.isEmpty)
            const _SectionCard(
              child: Text('No lectures loaded yet. Upload a lecture first, then refresh here.'),
            )
          else
            ..._lectures.map(
              (lecture) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: _loading ? null : () => _loadDetail(lecture.id),
                  borderRadius: BorderRadius.circular(18),
                  child: _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lecture.title,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                            ),
                            _StatusPill(label: lecture.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Course: ${lecture.courseName}'),
                        Text('Updated: ${_prettyDateTime(lecture.updatedAt)}'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_selectedDetail != null) ...[
            const SizedBox(height: 24),
            const _SectionHeader(
              title: 'Lecture detail',
              subtitle: 'This mirrors the payload from `GET /lectures/{lecture_id}`.',
            ),
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LectureMeta(lecture: _selectedDetail!.lecture),
                  const SizedBox(height: 16),
                  if ((_selectedDetail!.lecture.transcript ?? '').isNotEmpty) ...[
                    const Text('Transcript', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SelectableText(_selectedDetail!.lecture.transcript!),
                    const SizedBox(height: 16),
                  ],
                  if ((_selectedDetail!.lecture.summaryOriginal ?? '').isNotEmpty) ...[
                    const Text('Original summary', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SelectableText(_selectedDetail!.lecture.summaryOriginal!),
                    const SizedBox(height: 16),
                  ],
                  if ((_selectedDetail!.lecture.summaryRussian ?? '').isNotEmpty) ...[
                    const Text('Russian summary', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SelectableText(_selectedDetail!.lecture.summaryRussian!),
                    const SizedBox(height: 16),
                  ],
                  if (_selectedDetail!.lecture.keyTerms.isNotEmpty) ...[
                    const Text('Key terms', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    ..._selectedDetail!.lecture.keyTerms.map(
                      (term) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _InfoBlock(
                          title: term.term,
                          body: '${term.originalExplanation}\n${term.russianExplanation}',
                        ),
                      ),
                    ),
                  ],
                  Text(
                    'Quiz count: ${_selectedDetail!.quizzes.length}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _loading = false;
  List<Lecture> _lectures = const [];
  String? _selectedLectureId;
  List<LectureQuiz> _quizzes = const [];
  final Map<String, TextEditingController> _textControllers = {};
  final Map<String, String> _answers = {};
  QuizAttemptResult? _result;

  @override
  void dispose() {
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadLectures() async {
    if (!widget.controller.isLoggedIn) {
      _showMessage('Login first to access quizzes.');
      return;
    }
    setState(() => _loading = true);
    try {
      final lectures = await widget.controller.api.listLectures();
      if (!mounted) {
        return;
      }
      setState(() {
        _lectures = lectures.where((lecture) => lecture.status == 'ready').toList();
        if (_lectures.isEmpty) {
          _selectedLectureId = null;
          _quizzes = const [];
        } else {
          _selectedLectureId ??= _lectures.first.id;
        }
      });
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadQuizzes() async {
    final lectureId = _selectedLectureId;
    if (lectureId == null || lectureId.isEmpty) {
      _showMessage('Choose a ready lecture first.');
      return;
    }
    setState(() => _loading = true);
    try {
      final quizzes = await widget.controller.api.listLectureQuizzes(lectureId);
      if (!mounted) {
        return;
      }
      for (final controller in _textControllers.values) {
        controller.dispose();
      }
      _textControllers.clear();
      _answers.clear();
      setState(() {
        _quizzes = quizzes;
        _result = null;
      });
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _submitAnswers() async {
    final lectureId = _selectedLectureId;
    if (lectureId == null || lectureId.isEmpty) {
      _showMessage('Choose a lecture first.');
      return;
    }
    if (_quizzes.isEmpty) {
      _showMessage('Load quizzes first.');
      return;
    }
    setState(() => _loading = true);
    try {
      final result = await widget.controller.api.submitQuizAnswers(
        lectureId: lectureId,
        answers: Map<String, String>.from(_answers),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
      });
      _showMessage('Quiz submitted.');
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  TextEditingController _controllerForQuiz(String quizId) {
    return _textControllers.putIfAbsent(quizId, TextEditingController.new);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Quiz practice',
            subtitle: 'Load quizzes from a ready lecture and post answers back to the score endpoint.',
          ),
          _SectionCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _loading ? null : _loadLectures,
                        child: const Text('Load ready lectures'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loading ? null : _loadQuizzes,
                        child: const Text('Load quizzes'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedLectureId,
                  decoration: const InputDecoration(labelText: 'Lecture'),
                  items: _lectures
                      .map(
                        (lecture) => DropdownMenuItem<String>(
                          value: lecture.id,
                          child: Text('${lecture.title} (${lecture.courseName})'),
                        ),
                      )
                      .toList(),
                  onChanged: _loading
                      ? null
                      : (value) {
                          setState(() {
                            _selectedLectureId = value;
                            _quizzes = const [];
                            _result = null;
                          });
                        },
                ),
              ],
            ),
          ),
          if (_quizzes.isNotEmpty) ...[
            const SizedBox(height: 24),
            ..._quizzes.asMap().entries.map((entry) {
              final index = entry.key;
              final quiz = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q${index + 1}. ${quiz.question}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text('Type: ${quiz.type} · Difficulty: ${quiz.difficulty}'),
                      const SizedBox(height: 12),
                      if (quiz.options.isNotEmpty)
                        DropdownButtonFormField<String>(
                          initialValue: _answers[quiz.id],
                          decoration: const InputDecoration(labelText: 'Choose an answer'),
                          items: quiz.options
                              .map(
                                (option) => DropdownMenuItem<String>(
                                  value: option,
                                  child: Text(option),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              if (value == null) {
                                _answers.remove(quiz.id);
                              } else {
                                _answers[quiz.id] = value;
                              }
                            });
                          },
                        )
                      else
                        TextField(
                          controller: _controllerForQuiz(quiz.id),
                          minLines: 1,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Your answer'),
                          onChanged: (value) => _answers[quiz.id] = value.trim(),
                        ),
                      if (_result != null) ...[
                        const SizedBox(height: 12),
                        _InfoBlock(
                          title: 'Reference answer',
                          body: '${quiz.answer}\n\n${quiz.explanation}',
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            FilledButton(
              onPressed: _loading ? null : _submitAnswers,
              child: const Text('Submit answers'),
            ),
          ],
          if (_result != null) ...[
            const SizedBox(height: 24),
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Attempt result', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text('Attempt ID: ${_result!.attemptId}'),
                  Text('Correct: ${_result!.correct}/${_result!.total}'),
                  Text('Score: ${_result!.score}'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final TextEditingController _courseController = TextEditingController();
  final TextEditingController _scopeController = TextEditingController();
  bool _loading = false;
  DateTime? _examDate;
  DateTime? _startDate;
  late String _language;
  StudyPlanResult? _result;

  @override
  void initState() {
    super.initState();
    _language = widget.controller.localeCode;
  }

  @override
  void dispose() {
    _courseController.dispose();
    _scopeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  Future<void> _submit() async {
    if (_examDate == null) {
      _showMessage('Pick an exam date.');
      return;
    }
    setState(() => _loading = true);
    try {
      final result = await widget.controller.api.createStudyPlan(
        course: _courseController.text.trim(),
        examDate: _dateOnly(_examDate!),
        scope: _scopeController.text.trim(),
        startDate: _startDate == null ? null : _dateOnly(_startDate!),
        language: _language,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
      });
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Study plan',
            subtitle: 'Build a dated plan with course, scope, exam date, and preferred output language.',
          ),
          _SectionCard(
            child: Column(
              children: [
                TextField(
                  controller: _courseController,
                  decoration: const InputDecoration(labelText: 'Course'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _scopeController,
                  decoration: const InputDecoration(
                    labelText: 'Scope',
                    hintText: 'Example: chapter 1 ~ 6',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _language,
                  decoration: const InputDecoration(labelText: 'Output language'),
                  items: const [
                    DropdownMenuItem(value: 'zh', child: Text('中文')),
                    DropdownMenuItem(value: 'ko', child: Text('한국어')),
                    DropdownMenuItem(value: 'ru', child: Text('Русский')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _language = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loading
                            ? null
                            : () => _pickDate(
                                  current: _startDate,
                                  onSelected: (value) => setState(() => _startDate = value),
                                ),
                        child: Text(
                          _startDate == null ? 'Pick start date' : 'Start: ${_dateOnly(_startDate!)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: _loading
                            ? null
                            : () => _pickDate(
                                  current: _examDate,
                                  onSelected: (value) => setState(() => _examDate = value),
                                ),
                        child: Text(
                          _examDate == null ? 'Pick exam date' : 'Exam: ${_dateOnly(_examDate!)}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: const Text('Generate plan'),
                ),
              ],
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 24),
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_result!.course} · exam ${_result!.examDate}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(_result!.scope),
                  const SizedBox(height: 16),
                  ..._result!.plan.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _InfoBlock(title: item.date, body: item.task),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class MailTranslateScreen extends StatefulWidget {
  const MailTranslateScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<MailTranslateScreen> createState() => _MailTranslateScreenState();
}

class _MailTranslateScreenState extends State<MailTranslateScreen> {
  final TextEditingController _textController = TextEditingController();
  final Set<String> _languages = {'zh', 'ko', 'ru'};
  bool _loading = false;
  Map<String, String> _translations = const {};

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final translations = await widget.controller.api.translateEmail(
        text: _textController.text.trim(),
        languages: _languages.toList(),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _translations = translations;
      });
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Email translation',
            subtitle: 'Send the original text and a set of target languages to `/email-translate`.',
          ),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _textController,
                  minLines: 6,
                  maxLines: 10,
                  decoration: const InputDecoration(labelText: 'Email text'),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: ['zh', 'ko', 'ru']
                      .map(
                        (language) => FilterChip(
                          label: Text(language),
                          selected: _languages.contains(language),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _languages.add(language);
                              } else if (_languages.length > 1) {
                                _languages.remove(language);
                              }
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: const Text('Translate'),
                ),
              ],
            ),
          ),
          if (_translations.isNotEmpty) ...[
            const SizedBox(height: 24),
            ..._translations.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SectionCard(
                  child: _InfoBlock(title: entry.key, body: entry.value),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SolverScreen extends StatefulWidget {
  const SolverScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<SolverScreen> createState() => _SolverScreenState();
}

class _SolverScreenState extends State<SolverScreen> {
  final TextEditingController _problemController = TextEditingController();
  final TextEditingController _answerController = TextEditingController();
  bool _loading = false;
  String _problemType = 'auto';
  SolveSessionState? _session;

  @override
  void dispose() {
    _problemController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _startSession() async {
    setState(() => _loading = true);
    try {
      final session = await widget.controller.api.createSolveSession(
        problem: _problemController.text.trim(),
        problemType: _problemType,
        language: widget.controller.localeCode,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _session = session;
      });
      _answerController.clear();
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _refreshSession() async {
    final sessionId = _session?.sessionId;
    if (sessionId == null) {
      return;
    }
    setState(() => _loading = true);
    try {
      final session = await widget.controller.api.getSolveSession(sessionId);
      if (!mounted) {
        return;
      }
      setState(() {
        _session = session;
      });
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _submitAnswer() async {
    final sessionId = _session?.sessionId;
    if (sessionId == null || sessionId.isEmpty) {
      _showMessage('Start a session first.');
      return;
    }
    setState(() => _loading = true);
    try {
      final session = await widget.controller.api.submitSolveAnswer(
        sessionId: sessionId,
        answer: _answerController.text.trim(),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _session = session;
      });
      _answerController.clear();
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Guided problem solving',
            subtitle: 'Create a solve session, then keep posting answers to move through the steps.',
          ),
          _SectionCard(
            child: Column(
              children: [
                TextField(
                  controller: _problemController,
                  minLines: 5,
                  maxLines: 8,
                  decoration: const InputDecoration(labelText: 'Problem statement'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _problemType,
                  decoration: const InputDecoration(labelText: 'Problem type'),
                  items: const [
                    DropdownMenuItem(value: 'auto', child: Text('auto')),
                    DropdownMenuItem(value: 'math', child: Text('math')),
                    DropdownMenuItem(value: 'coding', child: Text('coding')),
                    DropdownMenuItem(value: 'theory', child: Text('theory')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _problemType = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _loading ? null : _startSession,
                        child: const Text('Start session'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loading ? null : _refreshSession,
                        child: const Text('Refresh state'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_session != null) ...[
            const SizedBox(height: 24),
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _session!.stepTitle ?? 'Session state',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text('Step ${_session!.stepIndex + (_session!.isFinished ? 0 : 1)} / ${_session!.totalSteps}'),
                  Text('Attempts on current step: ${_session!.attempts}'),
                  const SizedBox(height: 12),
                  SelectableText(_session!.prompt),
                  if ((_session!.feedback ?? '').isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _InfoBlock(title: 'Feedback', body: _session!.feedback!),
                  ],
                  if ((_session!.hint ?? '').isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _InfoBlock(title: 'Hint', body: _session!.hint!),
                  ],
                  if (!_session!.isFinished) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: _answerController,
                      minLines: 2,
                      maxLines: 5,
                      decoration: const InputDecoration(labelText: 'Your answer for this step'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: _loading ? null : _submitAnswer,
                      child: const Text('Submit step answer'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE6FFFA), Color(0xFFF7FAFC)],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFF475569)),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

class _UserSummary extends StatelessWidget {
  const _UserSummary({
    required this.user,
    required this.isLoggedIn,
  });

  final UserProfile? user;
  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    if (!isLoggedIn) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Text('No active bearer token yet.'),
      );
    }
    if (user == null) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Text('Token exists, but user profile has not been refreshed yet.'),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('User ID: ${user!.id}'),
          Text('Email: ${user!.email}'),
          Text('Active: ${user!.isActive}'),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final color = switch (label) {
      'ready' => const Color(0xFF047857),
      'failed' => const Color(0xFFB91C1C),
      _ => const Color(0xFF475569),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _LectureMeta extends StatelessWidget {
  const _LectureMeta({required this.lecture});

  final Lecture lecture;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                lecture.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            _StatusPill(label: lecture.status),
          ],
        ),
        const SizedBox(height: 8),
        Text('Course: ${lecture.courseName}'),
        Text('Created: ${_prettyDateTime(lecture.createdAt)}'),
        Text('Updated: ${_prettyDateTime(lecture.updatedAt)}'),
        if ((lecture.errorMessage ?? '').isNotEmpty) ...[
          const SizedBox(height: 8),
          _InfoBlock(title: 'Error', body: lecture.errorMessage!),
        ],
      ],
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            SelectableText(body),
          ],
        ),
      ),
    );
  }
}

String _prettyDateTime(String value) {
  return value.replaceFirst('T', ' ').replaceFirst('Z', '');
}

String _dateOnly(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}
