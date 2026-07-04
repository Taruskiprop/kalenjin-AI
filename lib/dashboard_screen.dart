import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';
import 'local_storage.dart';
import 'dart:convert';
import 'dart:async';
import 'admin_users_screen.dart';
import 'translate_screen.dart';
import 'history_screen.dart';
import 'favorites_screen.dart';
import 'dictionary_screen.dart';
import 'names_screen.dart';
import 'login_screen.dart';
import 'help_screen.dart';
import 'package:flutter/services.dart';

enum SearchMode { translation, boysName, clan }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? role;
  String? email;
  String? _serverUrl;
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  SearchMode _searchMode = SearchMode.translation;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadServerUrl();
    _messages.add(ChatMessage(
      text:
          "Hello! I'm your Kalenjin AI Assistant.\nSelect mode: Translation, Boys Name, or Clan.\nThen type your search!",
      isUser: false,
    ));
  }

  Future<void> _loadServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _serverUrl = prefs.getString('serverUrl') ?? 'http://10.0.2.2:3000';
    });
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      role = prefs.getString('role');
      email = prefs.getString('email');
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isTyping = true;
    });

    _messageController.clear();

    switch (_searchMode) {
      case SearchMode.translation:
        await _handleTranslation(text);
        break;
      case SearchMode.boysName:
        await _handleBoysName(text);
        break;
      case SearchMode.clan:
        await _handleClan(text);
        break;
    }
  }

  Future<void> _handleTranslation(String text) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final serverUrl = _serverUrl ?? 'http://10.0.2.2:3000';

    if (token != null) {
      try {
        final response = await http
            .post(
              Uri.parse('$serverUrl/api/translate'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: json.encode({'text': text}),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          setState(() {
            _isTyping = false;
            _messages.add(ChatMessage(
              text: data['translation'],
              isUser: false,
              isTranslation: true,
            ));
          });
          await _saveToHistory(text, data['translation']);
          _scrollToBottom();
        } else {
          throw Exception('Translation failed');
        }
      } catch (e) {
        _useLocalDictionary(text);
      }
    } else {
      _useLocalDictionary(text);
    }
  }

  Future<void> _handleBoysName(String text) async {
    final results = LocalStorageService.searchNames(text);
    setState(() {
      _isTyping = false;
      if (results.isNotEmpty) {
        for (final n in results) {
          _messages.add(ChatMessage(
            text: '${n.name}: ${n.meaning}',
            isUser: false,
            isTranslation: false,
          ));
        }
      } else {
        _messages.add(ChatMessage(
          text: 'Name not found. Try: Kiprop, Kiprono, Chebet, Rutto, etc.',
          isUser: false,
        ));
      }
    });
    _scrollToBottom();
  }

  Future<void> _handleClan(String text) async {
    final clans = [
      {'clan': 'Kipkut', 'totem': 'Leopard', 'meaning': 'Brave warriors'},
      {'clan': 'Kipkurkok', 'totem': 'Buffalo', 'meaning': 'Strong and powerful'},
      {'clan': 'Kipkarren', 'totem': 'Elephant', 'meaning': 'Large and mighty'},
      {'clan': 'Kipngus', 'totem': 'Lion', 'meaning': 'Courageous leaders'},
      {'clan': 'Kipsobo', 'totem': 'Cheetah', 'meaning': 'Fast runners'},
      {'clan': 'Kiptelet', 'totem': 'Eagle', 'meaning': 'Sharp vision'},
      {'clan': 'Kipkongo', 'totem': 'Python', 'meaning': 'Clever and wise'},
      {'clan': 'Kiptalam', 'totem': 'Rhinoceros', 'meaning': 'Stubborn strength'},
      {'clan': 'Kipkemo', 'totem': 'Cow', 'meaning': 'Nurturing and caring'},
      {'clan': 'Kipchep', 'totem': 'Goat', 'meaning': 'Hardworking'},
      {'clan': 'Kipkokwo', 'totem': 'Turtle', 'meaning': 'Long living'},
      {'clan': 'Kipnyar', 'totem': 'Fish', 'meaning': 'Abundant blessings'},
      {'clan': 'Kiprot', 'totem': 'Snake', 'meaning': 'Quick and alert'},
      {'clan': 'Kipkipso', 'totem': 'Bird', 'meaning': 'Freedom and peace'},
    ];
    
    final match = clans.where((c) => 
        c['clan']!.toLowerCase().contains(text.toLowerCase()) ||
        c['totem']!.toLowerCase().contains(text.toLowerCase())).toList();
    
    setState(() {
      _isTyping = false;
      if (match.isNotEmpty) {
        for (final c in match) {
          _messages.add(ChatMessage(
            text: '${c['clan']} (Totem: ${c['totem']}) - ${c['meaning']}',
            isUser: false,
          ));
        }
      } else {
        _messages.add(ChatMessage(
          text: 'Clan not found. Try: Kipkut, Kipkarren, Kipngus, etc.',
          isUser: false,
        ));
      }
    });
    _scrollToBottom();
  }

  void _useLocalDictionary(String text) {
    final localDict = LocalStorageService.getAllWords();
    String translated = text;
    int replacements = 0;
    for (final entry in localDict) {
      final pattern = RegExp('\\b${entry.english}\\b', caseSensitive: false);
      if (pattern.hasMatch(text)) replacements++;
      translated = translated.replaceAll(pattern, entry.kalenjin);
    }

    setState(() {
      _isTyping = false;
      if (replacements == 0) {
        _messages.add(ChatMessage(
          text: 'Word not found in dictionary. Translation for "$text" coming soon!',
          isUser: false,
        ));
      } else {
        _messages.add(ChatMessage(
          text: translated,
          isUser: false,
          isTranslation: true,
        ));
      }
    });
    _scrollToBottom();
    _saveToHistory(text, translated);
  }

  Future<void> _saveToHistory(String english, String kalenjin) async {
    await LocalStorageService.saveTranslation(english, kalenjin);
  }

  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied to clipboard')),
      );
    }
  }

  Future<void> _addToFavorites(String english, String kalenjin) async {
    await LocalStorageService.addFavorite(english, kalenjin);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            backgroundColor: Colors.green,
            content: Text('Added to favorites')),
      );
    }
  }

  Future<void> _toggleDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDarkMode') ?? false;
    await prefs.setBool('isDarkMode', !isDark);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(!isDark ? 'Dark mode enabled' : 'Light mode enabled')),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
        (route) => false,
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  final ScrollController scrollController = ScrollController();
  final FlutterTts _flutterTts = FlutterTts();

  Future<void> _speakTranslation(String text) async {
    await _flutterTts.setLanguage("sw");
    await _flutterTts.setSpeechRate(0.9);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.smart_toy, size: 28, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text('AI Assistant'),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepPurple,
                Colors.purpleAccent,
                Colors.blueAccent
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all, color: Colors.white),
            onPressed: () {
              setState(() {
                _messages.clear();
                _messages.add(ChatMessage(
                  text:
                      "Hello! I'm your Kalenjin AI Assistant.\nSelect mode: Translation, Boys Name, or Clan.\nThen type your search!",
                  isUser: false,
                ));
              });
            },
            tooltip: 'Clear chat',
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'help',
                child: ListTile(
                  leading: Icon(Icons.help_outline),
                  title: Text('How to Use'),
                ),
              ),
              const PopupMenuItem(
                value: 'translate',
                child: ListTile(
                  leading: Icon(Icons.translate),
                  title: Text('Translate'),
                ),
              ),
              const PopupMenuItem(
                value: 'history',
                child: ListTile(
                  leading: Icon(Icons.history),
                  title: Text('History'),
                ),
              ),
              const PopupMenuItem(
                value: 'favorites',
                child: ListTile(
                  leading: Icon(Icons.favorite),
                  title: Text('Favorites'),
                ),
              ),
              const PopupMenuItem(
                value: 'names',
                child: ListTile(
                  leading: Icon(Icons.boy),
                  title: Text('Names & Clans'),
                ),
              ),
              if (role == 'admin')
                const PopupMenuItem(
                  value: 'dictionary',
                  child: ListTile(
                    leading: Icon(Icons.book),
                    title: Text('Manage Dictionary'),
                  ),
                ),
              const PopupMenuItem(
                value: 'admin',
                child: ListTile(
                  leading: Icon(Icons.admin_panel_settings),
                  title: Text('Manage Users'),
                ),
              ),
              const PopupMenuItem(
                value: 'dark_mode',
                child: ListTile(
                  leading: Icon(Icons.dark_mode),
                  title: Text('Toggle Dark Mode'),
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                ),
              ),
              const PopupMenuItem(
                value: 'about',
                child: ListTile(
                  leading: Icon(Icons.info),
                  title: Text('About'),
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'help':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HelpScreen()),
                  );
                  break;
                case 'translate':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const TranslateScreen()),
                  );
                  break;
                case 'history':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const HistoryScreen()),
                  );
                  break;
                case 'favorites':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const FavoritesScreen()),
                  );
                  break;
                case 'names':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const NamesScreen()),
                  );
                  break;
                case 'dictionary':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DictionaryScreen()),
                  );
                  break;
case 'admin':
                   Navigator.push(
                     context,
                     MaterialPageRoute(
                         builder: (context) => const AdminUsersScreen()),
                   );
                   break;
                 case 'dark_mode':
                   _toggleDarkMode();
                   break;
                 case 'logout':
                  _logout();
                  break;
                case 'about':
                  showAboutDialog(
                    context: context,
                    applicationName: 'Kalenjin AI Translator',
                    applicationIcon: const Icon(Icons.translate, size: 48, color: Colors.deepPurple),
                    applicationVersion: '1.0.0',
                    children: const [
                      SizedBox(height: 16),
                      Text('Developed by Boniface Kiprop Tarus'),
                    ],
                  );
                  break;
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E5F5), Color(0xFFE8EAF6), Color(0xFFE3F2FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isTyping && index == _messages.length) {
                    return _buildTypingIndicator();
                  }
                  final message = _messages[index];
                  return _buildChatBubble(message);
                },
              ),
            ),
            const Divider(height: 1),
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser)
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.purpleAccent],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.smart_toy, size: 20, color: Colors.white),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: message.isUser
                    ? const LinearGradient(
                        colors: [Colors.deepPurple, Colors.purpleAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : message.isTranslation
                        ? const LinearGradient(
                            colors: [Color(0xFF42A5F5), Color(0xFF7E57C2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                color: message.isUser || message.isTranslation
                    ? null
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.isTranslation)
                    const Text(
                      'Kalenjin:',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser || message.isTranslation
                          ? Colors.white
                          : Colors.black87,
                      fontSize: 15,
                    ),
                  ),
if (message.isTranslation && !message.isUser)
                     Align(
                       alignment: Alignment.centerRight,
                       child: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           IconButton(
                             icon: const Icon(Icons.volume_up,
                                 size: 18, color: Colors.white70),
                             onPressed: () => _speakTranslation(message.text),
                             tooltip: 'Listen to pronunciation',
                           ),
                           IconButton(
                             icon: const Icon(Icons.copy,
                                 size: 18, color: Colors.white70),
                             onPressed: () => _copyToClipboard(message.text),
                             tooltip: 'Copy translation',
                           ),
                           IconButton(
                             icon: Icon(
                                 LocalStorageService.isFavorite(message.text)
                                     ? Icons.favorite
                                     : Icons.favorite_border,
                                 size: 18,
                                 color: LocalStorageService.isFavorite(message.text)
                                     ? Colors.red
                                     : Colors.white70),
                             onPressed: () =>
                                 _addToFavorites(message.text, message.text),
                             tooltip: 'Add to favorites',
                           ),
                         ],
                       ),
                     ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (message.isUser)
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blueAccent, Colors.deepPurple],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, size: 20, color: Colors.white),
            ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple, Colors.purpleAccent],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.smart_toy, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4FC3F7), Color(0xFF7E57C2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnimatedDot(delay: 0),
                SizedBox(width: 6),
                _AnimatedDot(delay: 200),
                SizedBox(width: 6),
                _AnimatedDot(delay: 400),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple, Colors.purpleAccent],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: SearchMode.values.map((mode) {
                final isSelected = _searchMode == mode;
                String label;
                switch (mode) {
                  case SearchMode.translation:
                    label = 'Translate';
                    break;
                  case SearchMode.boysName:
                    label = 'Name';
                    break;
                  case SearchMode.clan:
                    label = 'Clan';
                    break;
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _searchMode = mode),
                    selectedColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.deepPurple : Colors.white,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.attach_file, color: Colors.white70),
              ),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: const TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.2),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onSubmitted: _sendMessage,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              IconButton(
                onPressed: () => _sendMessage(_messageController.text),
                icon: const Icon(Icons.send, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedDot extends StatelessWidget {
  final int delay;
  const _AnimatedDot({required this.delay});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: Colors.deepPurple.withValues(alpha: 0.5 + value / 2),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final bool isTranslation;

  ChatMessage(
      {required this.text, required this.isUser, this.isTranslation = false});
}