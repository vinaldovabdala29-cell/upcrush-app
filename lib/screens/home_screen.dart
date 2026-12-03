import 'dart:ui';
import 'package:flutter/material.dart';

import '../main.dart';
import '../services/revenue_cat_service.dart';
import '../services/response_paywall_gate.dart';
import '../widgets/paywall_screen.dart';
import '../widgets/feature_card.dart';
import '../widgets/settings_sheet.dart';

import 'screenshot_screen.dart';
import 'opener_screen.dart';
import 'pick_lines_screen.dart';
import 'chatbot_screen.dart';
import 'saved_chats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _chatsRefreshToken = 0;

  Future<void> _selectTab(int index) async {
    if (index == 2 && _selectedIndex != 2) {
      final allowed = await ResponsePaywallGate.allow(context, returnOnDismiss: false);
      if (!mounted || !allowed) return;
    }
    if (mounted) setState(() {
      _selectedIndex = index;
      if (index == 1) _chatsRefreshToken++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: appLangNotifier,
      builder: (context, lang, _) {
        return ValueListenableBuilder(
          valueListenable: isDarkModeNotifier,
          builder: (context, isDark, _) {
            return Scaffold(
              body: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 64),
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: [
                        _HomeContent(key: ValueKey(lang.languageCode)),
                        SavedChatsScreen(
                          key: ValueKey('saved-chats-${lang.languageCode}'),
                          refreshToken: _chatsRefreshToken,
                        ),
                        const ChatbotScreen(embedded: true),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0, right: 0, bottom: 0,
                    child: _BottomNavigation(
                      selectedIndex: _selectedIndex,
                      isDark: isDark,
                      onSelected: _selectTab,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ===============================================================
// HOME CONTENT
// ===============================================================

class _HomeContent extends StatelessWidget {
  const _HomeContent({super.key});

  Future<void> _openPremiumFeature(BuildContext context, Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  bool get _dark => isDarkModeNotifier.value;

  Color get _bg => _dark ? const Color(0xFF212121) : const Color(0xFFF2F2F7);
  Color get _textPrimary => _dark ? Colors.white : const Color(0xFF1C1C1E);
  Color get _textSecondary => _dark ? Colors.white38 : Colors.black38;

  Future<void> _openSettings(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ValueListenableBuilder(
          valueListenable: isDarkModeNotifier,
          builder: (context, dark, _) {
            return SettingsSheet(
              isDarkMode: dark,
              onThemeChanged: (value) {
                isDarkModeNotifier.value = value;
              },
              onLanguageChanged: (_) {},
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: appLangNotifier,
      builder: (context, lang, _) {
        return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          Positioned(
            top: -120, right: -80,
            child: Container(
              width: 280, height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF2D55).withOpacity(_dark ? 0.07 : 0.08)),
            ),
          ),
          Positioned(
            bottom: 100, left: -80,
            child: Container(
              width: 220, height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF007AFF).withOpacity(_dark ? 0.06 : 0.07)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => _openSettings(context),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: _dark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _dark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.06))),
                          child: Icon(Icons.menu_rounded, color: _textPrimary, size: 20)),
                      ),
                      const Text("🌶️", style: TextStyle(fontSize: 28)),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── Nome ──────────────────────────────────────────────
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(text: "Up",
                        style: TextStyle(
                          fontSize: 42, fontWeight: FontWeight.w900,
                          color: _dark ? Colors.white : const Color(0xFF1C1C1E),
                          letterSpacing: -1.5, height: 1.0)),
                      const TextSpan(text: "Crush",
                        style: TextStyle(
                          fontSize: 42, fontWeight: FontWeight.w900,
                          color: Color(0xFFFF2D55),
                          letterSpacing: -1.5, height: 1.0)),
                    ]),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    appLang.ui(const {
                      'en': 'Upload a screenshot\nof a chat or bio',
                      'pt': 'Envie um print de uma conversa ou bio',
                      'de': 'Lade einen Screenshot von einem Chat oder einer Bio hoch',
                      'es': 'Sube una captura de un chat o una bio',
                      'fr': 'Ajoute une capture d’un chat ou d’une bio',
                      'it': 'Carica uno screenshot di una chat o di una bio',
                      'tr': 'Bir sohbetin veya profil açıklamasının ekran görüntüsünü yükle',
                      'pl': 'Prześlij zrzut ekranu czatu lub opisu profilu',
                      'ru': 'Загрузи скриншот чата или описания профиля',
                      'ar': 'ارفع لقطة شاشة لمحادثة أو نبذة عن الملف الشخصي',
                    }),
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      color: _textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),

                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // ── 1. Screenshot ──────────────────────────────
                                  FeatureCard(
                                    title: appLang.ui(const {
                                      'en': 'Upload a screenshot',
                                      'pt': 'Enviar um print',
                                      'de': 'Screenshot hochladen',
                                      'es': 'Sube una captura',
                                      'fr': 'Ajoute une capture d’écran',
                                      'it': 'Carica uno screenshot',
                                      'tr': 'Ekran görüntüsü yükle',
                                      'pl': 'Prześlij zrzut ekranu',
                                      'ru': 'Загрузи скриншот',
                                      'ar': 'ارفع لقطة شاشة',
                                    }),
                                    subtitle: appLang.ui(const {
                                      'en': 'Find a reply that fits the conversation.',
                                      'pt': 'Encontre uma resposta que combina com a conversa.',
                                      'de': 'Finde eine Antwort, die zum Chat passt.',
                                      'es': 'Encuentra una respuesta que encaje con el chat.',
                                      'fr': 'Trouve une réponse qui colle à la conversation.',
                                      'it': 'Trova una risposta adatta alla chat.',
                                      'tr': 'Sohbete uygun bir cevap bul.',
                                      'pl': 'Znajdź odpowiedź, która pasuje do rozmowy.',
                                      'ru': 'Найди ответ, который подойдёт к переписке.',
                                      'ar': 'اعثر على رد يناسب المحادثة.',
                                    }),
                                    icon: Icons.camera_alt_rounded,
                                    iconBgColors: const [Color(0xFFFF2D55), Color(0xFFFF6B81)],
                                    iconShadowColor: const Color(0xFFFF2D55),
                                    isDarkMode: _dark,
                                    subtitleColor: _dark ? Colors.white70 : const Color(0xFF444444),
                                    onTap: () => _openPremiumFeature(context, const ScreenshotScreen()),
                                  ),
                                  const SizedBox(height: 24),

                                  // ── 2. Get Pick Lines ──────────────────────────
                                  FeatureCard(
                                    title: appLang.ui(const {
                                      'en': 'Get a pickup line',
                                      'pt': 'Receber uma cantada',
                                      'de': 'Pickup Line holen',
                                      'es': 'Consigue una frase para ligar',
                                      'fr': 'Trouve une phrase pour flirter',
                                      'it': 'Trova una frase per flirtare',
                                      'tr': 'Bir flört sözü bul',
                                      'pl': 'Znajdź tekst na podryw',
                                      'ru': 'Найди фразу для знакомства',
                                      'ar': 'احصل على عبارة غزل',
                                    }),
                                    subtitle: appLang.ui(const {
                                      'en': 'Make your first move.',
                                      'pt': 'Dá o primeiro passo.',
                                      'de': 'Mach den ersten Schritt.',
                                      'es': 'Da el primer paso.',
                                      'fr': 'Fais le premier pas.',
                                      'it': 'Fai il primo passo.',
                                      'tr': 'İlk adımı at.',
                                      'pl': 'Zrób pierwszy krok.',
                                      'ru': 'Сделай первый шаг.',
                                      'ar': 'خذ الخطوة الأولى.',
                                    }),
                                    icon: Icons.rocket_launch_rounded,
                                    iconBgColors: const [Color(0xFFFF9500), Color(0xFFFFCC02)],
                                    iconShadowColor: const Color(0xFFFF9500),
                                    isDarkMode: _dark,
                                    subtitleColor: _dark ? Colors.white70 : const Color(0xFF444444),
                                    onTap: () => _openPremiumFeature(context, const PickLinesScreen()),
                                  ),
                                  const SizedBox(height: 24),

                                  // ── 3. Create Opener ───────────────────────────
                                  FeatureCard(
                                    title: appLang.languageCode == 'de'
                                        ? "Beginne ein Gespräch"
                                        : appLang.languageCode == 'es'
                                            ? "Inicia una conversación"
                                            : appLang.languageCode == 'pt'
                                                ? "Inicie uma conversa"
                                                : "Start a conversation",
                                    subtitle: appLang.languageCode == 'de'
                                        ? "Sende ein Foto einer Person oder Aktivität, um Gespräche zu starten"
                                        : appLang.languageCode == 'es'
                                            ? "Envía una foto de una persona o actividad para iniciar conversaciones"
                                            : appLang.languageCode == 'pt'
                                                ? "Envie uma foto de uma pessoa ou atividade para iniciar conversas"
                                                : "Send a photo of a person or activity to start conversations",
                                    icon: Icons.chat_bubble_rounded,
                                    iconBgColors: const [Color(0xFF007AFF), Color(0xFF5AC8FA)],
                                    iconShadowColor: const Color(0xFF007AFF),
                                    isDarkMode: _dark,
                                    subtitleColor: _dark ? Colors.white70 : const Color(0xFF444444),
                                    onTap: () => _openPremiumFeature(context, const OpenerScreen()),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}

// ===============================================================
// BOTTOM NAVIGATION
// ===============================================================

class _BottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final bool isDark;
  final ValueChanged<int> onSelected;

  const _BottomNavigation({
    required this.selectedIndex,
    required this.isDark,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF0A0A0F) : Colors.white;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          decoration: BoxDecoration(
            color: bg.withOpacity(isDark ? 0.55 : 0.65),
            border: Border(
              top: BorderSide(
                color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.06),
                width: 0.5,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  _item(index: 0, label: _homeLabel()),
                  _item(index: 1, label: appLang.ui(const {'en': 'Chats', 'pt': 'Conversas', 'de': 'Chats', 'es': 'Chats', 'fr': 'Conversations', 'it': 'Chat', 'tr': 'Sohbetler', 'pl': 'Czaty', 'ru': 'Чаты', 'ar': 'المحادثات'})),
                  _item(
                    index: 2,
                    label: appLang.ui(const {
                      'en': 'Get Advice',
                      'pt': 'Obter dicas',
                      'de': 'Rat holen',
                      'es': 'Pide consejo',
                      'fr': 'Demande conseil',
                      'it': 'Chiedi un consiglio',
                      'tr': 'Tavsiye al',
                      'pl': 'Poproś o radę',
                      'ru': 'Получи совет',
                      'ar': 'اطلب نصيحة',
                    }),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _homeLabel() {
    switch (appLang.languageCode) {
      case 'de': return 'Home';
      case 'es': return 'Inicio';
      case 'pt': return 'Casa';
      default:   return 'Home';
    }
  }

  Widget _item({
    required int index,
    required String label,
  }) {
    final selected = selectedIndex == index;
    const accent = Color(0xFFFF2D55);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: selected ? 16 : 15,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: 0.2,
                color: selected
                  ? accent
                  : (isDark ? Colors.white54 : Colors.black45),
              ),
              child: Text(label),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              height: 3,
              width: selected ? 22 : 0,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
                boxShadow: selected ? [
                  BoxShadow(color: accent.withOpacity(0.4), blurRadius: 6, offset: const Offset(0, 1)),
                ] : [],
              ),
            ),
          ],
        ),
      ),
    );
  }
}