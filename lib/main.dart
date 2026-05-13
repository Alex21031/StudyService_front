import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // 默认语言为中文，你可以在这里切换 'ko' 或 'ru' 来测试
  Locale _locale = const Locale('zh'); 

  void changeLanguage(String languageCode) {
    setState(() {
      _locale = Locale(languageCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Study Assistant',
      locale: _locale,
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
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: MainNavigationScreen(changeLanguage: changeLanguage),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final Function(String) changeLanguage;
  const MainNavigationScreen({super.key, required this.changeLanguage});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // 7大功能模块的页面占位符
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // 初始化页面列表，传入语言切换回调
    _pages = [
      HomeScreen(changeLanguage: widget.changeLanguage),
      const RecordingScreen(),
      const AISummaryScreen(),
      const QuizScreen(),
      const PlannerScreen(),
      const MailTranslateScreen(),
      const SolverScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          // 右上角添加一个简单的语言切换菜单
          PopupMenuButton<String>(
            onSelected: widget.changeLanguage,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'zh', child: Text('中文')),
              const PopupMenuItem(value: 'ko', child: Text('한국어')),
              const PopupMenuItem(value: 'ru', child: Text('Русский')),
            ],
            icon: const Icon(Icons.language),
          )
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // 必须加这个，否则超过3个图标不显示文字
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: l10n.home),
          BottomNavigationBarItem(icon: const Icon(Icons.mic), label: l10n.recording),
          BottomNavigationBarItem(icon: const Icon(Icons.summarize), label: l10n.aiSummary),
          BottomNavigationBarItem(icon: const Icon(Icons.quiz), label: l10n.quiz),
          BottomNavigationBarItem(icon: const Icon(Icons.calendar_today), label: l10n.planner),
          BottomNavigationBarItem(icon: const Icon(Icons.mail), label: l10n.mail),
          BottomNavigationBarItem(icon: const Icon(Icons.lightbulb), label: l10n.solver),
        ],
      ),
    );
  }
}

// --- 以下是7大功能的空白页面占位符，后续我们逐个填充具体业务代码 ---
class HomeScreen extends StatelessWidget {
  final Function(String) changeLanguage;
  const HomeScreen({super.key, required this.changeLanguage});
  @override
  Widget build(BuildContext context) => Center(child: Text('首页 Dashboard'));
}
class RecordingScreen extends StatelessWidget {
  const RecordingScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('1. 录音功能 (Naver Cloud)'));
}
class AISummaryScreen extends StatelessWidget {
  const AISummaryScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('3. AI 总结 (Gemini)'));
}
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('4. 复习 Quiz'));
}
class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('5. 学习规划 & 日程'));
}
class MailTranslateScreen extends StatelessWidget {
  const MailTranslateScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('6. 邮件多语言翻译'));
}
class SolverScreen extends StatelessWidget {
  const SolverScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('7. 智能解题助手'));
}
