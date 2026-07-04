import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'local_storage.dart';
import 'dart:convert';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  List<DictionaryItem> _words = [];
  bool _isLoading = true;
  String? _serverUrl;
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _serverUrl = prefs.getString('serverUrl') ?? 'http://10.0.2.2:3000';
      _token = prefs.getString('token');
    });
    await _fetchWords();
  }

  void _loadLocalDictionary() {
    setState(() {
      _words = LocalStorageService.getAllWords()
          .map((e) => DictionaryItem(english: e.english, kalenjin: e.kalenjin))
          .toList();
    });
  }

  Future<void> _fetchWords() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('$_serverUrl/api/admin/dictionary'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _words = data
              .map((e) => DictionaryItem(
                    english: e['english'],
                    kalenjin: e['kalenjin'],
                  ))
              .toList();
        });
      } else {
        throw Exception('Failed to fetch');
      }
    } catch (e) {
      _loadLocalDictionary();
      if (mounted && _words.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Offline or error: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addWord(String english, String kalenjin) async {
    try {
      final response = await http.post(
        Uri.parse('$_serverUrl/api/admin/dictionary'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: json.encode({'english': english, 'kalenjin': kalenjin}),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        await _fetchWords();
      }
    } catch (e) {
      await LocalStorageService.addWord(english, kalenjin);
      _loadLocalDictionary();
    }
  }

  Future<void> _deleteWord(String english) async {
    try {
      final response = await http.delete(
        Uri.parse('$_serverUrl/api/admin/dictionary/$english'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        await _fetchWords();
      }
    } catch (e) {
      final index = _words.indexWhere((w) => w.english == english);
      if (index != -1) {
        await LocalStorageService.deleteWord(index);
        _loadLocalDictionary();
      }
    }
  }

  void _showAddDialog() {
    final englishController = TextEditingController();
    final kalenjinController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Word'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: englishController,
              decoration: const InputDecoration(labelText: 'English'),
            ),
            TextField(
              controller: kalenjinController,
              decoration: const InputDecoration(labelText: 'Kalenjin'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (englishController.text.isNotEmpty &&
                  kalenjinController.text.isNotEmpty) {
                _addWord(englishController.text, kalenjinController.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Dictionary'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(onPressed: _showAddDialog, icon: const Icon(Icons.add)),
          IconButton(onPressed: _fetchWords, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E5F5), Color(0xFFE8EAF6)],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _words.isEmpty
                ? const Center(child: Text('No words added yet'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _words.length,
                    itemBuilder: (context, index) {
                      final word = _words[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          title: Text(word.english),
                          subtitle: Text('Kalenjin: ${word.kalenjin}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteWord(word.english),
                          ),
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class DictionaryItem {
  final String english;
  final String kalenjin;

  DictionaryItem({required this.english, required this.kalenjin});
}
