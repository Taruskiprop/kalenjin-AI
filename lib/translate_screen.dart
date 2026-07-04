import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'local_storage.dart';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/services.dart';

class TranslateScreen extends StatefulWidget {
  const TranslateScreen({super.key});

  @override
  State<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends State<TranslateScreen> {
  final TextEditingController _englishController = TextEditingController();
  final TextEditingController _kalenjinController = TextEditingController();
  bool _isLoading = false;
  String? _serverUrl;

  @override
  void initState() {
    super.initState();
    _loadServerUrl();
  }

  Future<void> _loadServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _serverUrl = prefs.getString('serverUrl') ?? 'http://10.0.2.2:3000';
    });
  }

  Future<void> _translate() async {
    if (_englishController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = _serverUrl ?? 'http://10.0.2.2:3000';
    final token = prefs.getString('token');

    if (token != null) {
      try {
        final response = await http
            .post(
              Uri.parse('$serverUrl/api/translate'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: json.encode({'text': _englishController.text}),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          setState(() {
            _kalenjinController.text = data['translation'];
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  backgroundColor: Colors.green,
                  content: Text('Translation saved')),
            );
          }
          await _saveToHistory(_englishController.text, _kalenjinController.text);
        } else {
          throw Exception('Server error');
        }
      } catch (e) {
        _useLocalDictionary();
      }
    } else {
      _useLocalDictionary();
    }
    setState(() => _isLoading = false);
  }

  void _useLocalDictionary() {
    final localDict = LocalStorageService.getAllWords();
    String translated = _englishController.text;
    int replacements = 0;
    for (final entry in localDict) {
      final pattern = RegExp('\\b${entry.english}\\b', caseSensitive: false);
      if (pattern.hasMatch(_englishController.text)) replacements++;
      translated = translated.replaceAll(pattern, entry.kalenjin);
    }

    setState(() {
      if (replacements == 0) {
        _kalenjinController.text = 'Word not found. Translation for "${_englishController.text}" coming soon!';
      } else {
        _kalenjinController.text = translated;
      }
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            backgroundColor: Colors.orange,
            content: Text('Offline mode - using local dictionary')),
      );
    }
    _saveToHistory(_englishController.text, _kalenjinController.text);
  }

  Future<void> _copyTranslation() async {
    if (_kalenjinController.text.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: _kalenjinController.text));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Translation copied to clipboard')),
        );
      }
    }
  }

  Future<void> _saveToHistory(String english, String kalenjin) async {
    await LocalStorageService.saveTranslation(english, kalenjin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('English to Kalenjin'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E5F5), Color(0xFFE8EAF6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _englishController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Enter English text',
                      labelStyle: TextStyle(color: Colors.deepPurple),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: Colors.deepPurple, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _translate,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.translate, color: Colors.white),
                  label: Text(
                    _isLoading ? 'Translating...' : 'Translate',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TextField(
                        controller: _kalenjinController,
                        maxLines: 4,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Kalenjin Translation',
                          labelStyle: TextStyle(color: Colors.deepPurple),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Color(0xFFF5F5F5),
                        ),
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      IconButton(
                        onPressed: _copyTranslation,
                        icon: const Icon(Icons.copy, color: Colors.deepPurple),
                        tooltip: 'Copy translation',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}