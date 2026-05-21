import 'dart:ui';
import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flex_color_picker/flex_color_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('zh');
  // 全局动态主题色
  Color _themeColor = Colors.cyanAccent;
  // 全局主题模式 (默认为深色)
  ThemeMode _themeMode = ThemeMode.dark;

  void changeLanguage(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  void updateThemeColor(Color color) {
    setState(() {
      _themeColor = color;
    });
  }

  void toggleThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1. 定义深色与浅色两套主题配置
    final ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F172A), // 深邃蓝灰背景
      cardTheme: CardThemeData(color: Colors.grey[850]), // 👈 修改这里：换成 CardThemeData
    );

    final ThemeData lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF1F5F9), // 清爽灰白背景
      cardTheme: CardThemeData(color: Colors.white), // 👈 修改这里：换成 CardThemeData
    );
    return MaterialApp(
      title: 'AI Study Assistant',
      theme: lightTheme,   // 浅色主题
      darkTheme: darkTheme, // 深色主题
      themeMode: _themeMode, // 根据状态动态切换
      locale: _locale,
      supportedLocales: const [
        Locale('zh'),
        Locale('en'),
        Locale('ko'),
        Locale('ru'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: TechHomePage(
        themeColor: _themeColor,
        themeMode: _themeMode,
        onThemeColorChanged: updateThemeColor,
        onThemeModeChanged: toggleThemeMode,
      ),
    );
  }
}

// ------------------- 国际化配置 (保持不变) -------------------
class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'zh': {
      'app_title': 'AI 学习助手',
      'home': '首页',
      'recording': '录音转写',
      'ai_summary': 'AI 总结',
      'quiz': '复习测验',
      'planner': '学习规划',
      'mail': '邮件翻译',
      'solver': '智能解题',
    },
    'en': {
      'app_title': 'AI Study Assistant',
      'home': 'Home',
      'recording': 'Recording',
      'ai_summary': 'AI Summary',
      'quiz': 'Review Quiz',
      'planner': 'Study Planner',
      'mail': 'Mail Translate',
      'solver': 'Smart Solver',
    },
    'ko': {
      'app_title': 'AI 학습 도우미',
      'home': '홈',
      'recording': '녹음 및 전사',
      'ai_summary': 'AI 요약',
      'quiz': '복습 퀴즈',
      'planner': '학습 계획',
      'mail': '메일 번역',
      'solver': '스마트 풀이',
    },
    'ru': {
      'app_title': 'AI Помощник',
      'home': 'Главная',
      'recording': 'Запись',
      'ai_summary': 'ИИ Саммари',
      'quiz': 'Тест',
      'planner': 'План',
      'mail': 'Почта',
      'solver': 'Решение',
    },
  };

  String get appTitle => _localizedValues[locale.languageCode]!['app_title']!;
  String get home => _localizedValues[locale.languageCode]!['home']!;
  String get recording => _localizedValues[locale.languageCode]!['recording']!;
  String get aiSummary => _localizedValues[locale.languageCode]!['ai_summary']!;
  String get quiz => _localizedValues[locale.languageCode]!['quiz']!;
  String get planner => _localizedValues[locale.languageCode]!['planner']!;
  String get mail => _localizedValues[locale.languageCode]!['mail']!;
  String get solver => _localizedValues[locale.languageCode]!['solver']!;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['zh', 'en', 'ko', 'ru'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// ------------------- 支持明暗切换与自定义主题色的主页 -------------------
class TechHomePage extends StatefulWidget {
  final Color themeColor;
  final ThemeMode themeMode;
  final Function(Color) onThemeColorChanged;
  final Function(ThemeMode) onThemeModeChanged;
  
  const TechHomePage({
    super.key, 
    required this.themeColor, 
    required this.themeMode,
    required this.onThemeColorChanged, 
    required this.onThemeModeChanged
  });

  @override
  State<TechHomePage> createState() => _TechHomePageState();
}

class _TechHomePageState extends State<TechHomePage> {
  int? _hoveredIndex;

  // 弹出集成了明暗切换和调色盘的设置对话框
  void _showSettingsDialog() {
    Color tempColor = widget.themeColor;
    ThemeMode tempMode = widget.themeMode;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: widget.themeMode == ThemeMode.dark 
              ? const Color(0xFF1E293B) 
              : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            '个性化设置', 
            style: GoogleFonts.rajdhani(
              color: widget.themeMode == ThemeMode.dark ? Colors.white : Colors.black87, 
              fontWeight: FontWeight.bold, 
              fontSize: 22
            )
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 2. 新增：带有磨砂质感的明暗模式切换按钮
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: widget.themeMode == ThemeMode.dark 
                        ? Colors.black.withValues(alpha: 0.3) 
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox(
                    width: double.maxFinite,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment<ThemeMode>(value: ThemeMode.light, icon: Icon(Icons.light_mode, size: 18), label: Text('浅色')),
                        ButtonSegment<ThemeMode>(value: ThemeMode.dark, icon: Icon(Icons.dark_mode, size: 18), label: Text('深色')),
                      ],
                      selected: {tempMode},
                      onSelectionChanged: (Set<ThemeMode> newSelection) {
                        setState(() {
                          tempMode = newSelection.first;
                        });
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return widget.themeColor.withValues(alpha: 0.2); // 选中时使用主题色高亮
                          }
                          return Colors.transparent;
                        }),
                        foregroundColor: WidgetStateProperty.resolveWith((states) {
                          return widget.themeMode == ThemeMode.dark ? Colors.white : Colors.black87;
                        }),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // 原有的调色盘
                ColorPicker(
                  color: tempColor,
                  onColorChanged: (Color color) {
                    tempColor = color;
                  },
                  pickerTypeLabels: const {
                    ColorPickerType.primary: '纯色',
                    ColorPickerType.wheel: '色轮',
                  },
                  heading: Text('选取颜色', style: GoogleFonts.rajdhani(color: widget.themeMode == ThemeMode.dark ? Colors.white70 : Colors.black54)),
                  subheading: Text('选择色调', style: GoogleFonts.rajdhani(color: widget.themeMode == ThemeMode.dark ? Colors.white70 : Colors.black54)),
                  wheelDiameter: 200,
                  enableOpacity: false,
                  showColorName: true,
                  colorNameTextStyle: GoogleFonts.rajdhani(color: widget.themeMode == ThemeMode.dark ? Colors.white : Colors.black87),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('取消', style: TextStyle(color: widget.themeMode == ThemeMode.dark ? Colors.white70 : Colors.black54)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.themeColor, 
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
              child: const Text('确认更换'),
              onPressed: () {
                widget.onThemeColorChanged(tempColor);
                widget.onThemeModeChanged(tempMode);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final accentColor = widget.themeColor;
    // 判断当前是否为深色模式，用于动态调整文字和边框颜色
    final isDark = widget.themeMode == ThemeMode.dark || 
                   (widget.themeMode == ThemeMode.system && MediaQuery.of(context).platformBrightness == Brightness.dark);

    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white.withValues(alpha: 0.7) : Colors.black54;
    final cardBg = isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.03);
    final cardBorder = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount;
          double maxWidth;
          
          if (constraints.maxWidth >= 1200) {
            crossAxisCount = 4;
            maxWidth = 1100;
          } else if (constraints.maxWidth >= 800) {
            crossAxisCount = 3;
            maxWidth = 800;
          } else {
            crossAxisCount = 2;
            maxWidth = constraints.maxWidth;
          }

          return Center(
            child: Container(
              width: maxWidth,
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.appTitle.toUpperCase(),
                        style: GoogleFonts.orbitron(
                          fontSize: constraints.maxWidth >= 800 ? 32 : 26,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                          letterSpacing: 2.0,
                          shadows: isDark ? [Shadow(color: accentColor.withValues(alpha: 0.5), blurRadius: 15)] : [],
                        ),
                      ),
                      Row(
                        children: [
                          // 语言切换下拉菜单
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: cardBorder),
                            ),
                            child: DropdownButton<Locale>(
                              dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                              underline: Container(),
                              icon: Icon(Icons.language_rounded, size: 20, color: accentColor),
                              value: Localizations.localeOf(context),
                              items: [
                                DropdownMenuItem(value: Locale('zh'), child: Text('中文', style: TextStyle(color: textColor, fontSize: 14))),
                                DropdownMenuItem(value: Locale('en'), child: Text('English', style: TextStyle(color: textColor, fontSize: 14))),
                                DropdownMenuItem(value: Locale('ko'), child: Text('한국어', style: TextStyle(color: textColor, fontSize: 14))),
                                DropdownMenuItem(value: Locale('ru'), child: Text('Русский', style: TextStyle(color: textColor, fontSize: 14))),
                              ],
                              onChanged: (locale) {
                                if (locale != null) {
                                  // 实际项目中需结合状态管理
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          // 设置/调色盘按钮
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: _showSettingsDialog,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                                ),
                                child: Icon(Icons.palette_rounded, color: accentColor),
                              ),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 1.4,
                      children: [
                        _buildCleanCard(loc.recording, Icons.mic_none_rounded, 0, accentColor, textColor, subTextColor, cardBg, cardBorder),
                        _buildCleanCard(loc.aiSummary, Icons.auto_awesome_rounded, 1, accentColor, textColor, subTextColor, cardBg, cardBorder),
                        _buildCleanCard(loc.quiz, Icons.quiz_rounded, 2, accentColor, textColor, subTextColor, cardBg, cardBorder),
                        _buildCleanCard(loc.planner, Icons.calendar_today_rounded, 3, accentColor, textColor, subTextColor, cardBg, cardBorder),
                        _buildCleanCard(loc.mail, Icons.mark_email_read_rounded, 4, accentColor, textColor, subTextColor, cardBg, cardBorder),
                        _buildCleanCard(loc.solver, Icons.calculate_rounded, 5, accentColor, textColor, subTextColor, cardBg, cardBorder),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCleanCard(String title, IconData icon, int index, Color accentColor, Color textColor, Color subTextColor, Color cardBg, Color cardBorder) {
    final bool isHovered = _hoveredIndex == index;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = null),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isHovered ? accentColor.withValues(alpha: 0.1) : cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isHovered ? accentColor.withValues(alpha: 0.5) : cardBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isHovered ? accentColor.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.05),
              blurRadius: isHovered ? 20 : 5,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 36, color: isHovered ? accentColor : subTextColor),
                const SizedBox(height: 14),
                Text(
                  title.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.rajdhani(
                    color: isHovered ? textColor : subTextColor,
                    fontSize: 15, 
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

