import 'package:flutter/material.dart';
import 'local_storage.dart';

class NamesScreen extends StatefulWidget {
  const NamesScreen({super.key});

  @override
  State<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends State<NamesScreen> {
  bool _showClans = false;
  final TextEditingController _searchController = TextEditingController();
  String? _searchResult;

  @override
  void initState() {
    super.initState();
    _loadDefaultNamesIfEmpty();
  }

  Future<void> _loadDefaultNamesIfEmpty() async {
    final names = LocalStorageService.getAllNames();
    if (names.isEmpty) {
      final defaultBoysNames = [
        {'name': 'Kiprop', 'meaning': 'Born during the rain season'},
        {'name': 'Kiprono', 'meaning': 'Born near the road/path'},
        {'name': 'Kiplimo', 'meaning': 'Born during the time of eating vegetables'},
        {'name': 'Kiptoo', 'meaning': 'Born during the planting season'},
        {'name': 'Rutto', 'meaning': 'Born during dry season'},
        {'name': 'Rotich', 'meaning': 'Born during dry season'},
        {'name': 'Arap', 'meaning': 'Traditional title for first born son'},
        {'name': 'Kipchoge', 'meaning': 'Born during the time of eating maize'},
        {'name': 'Kipkorir', 'meaning': 'Born during the time of eating millet'},
        {'name': 'Kiptanui', 'meaning': 'Born during the time of eating sorghum'},
        {'name': 'Kipchumba', 'meaning': 'Born during the time of peace'},
        {'name': 'Kipchwer', 'meaning': 'Born during the time of brewing beer'},
        {'name': 'Kipmaiyo', 'meaning': 'Born during the time of migration'},
        {'name': 'Kiprot', 'meaning': 'Born during the time of running'},
        {'name': 'Kipsirgo', 'meaning': 'Born during the time of counting'},
      ];
      for (final entry in defaultBoysNames) {
        await LocalStorageService.addName(entry['name']!, entry['meaning']!);
      }
    }
  }

  void _searchName() {
    if (_searchController.text.isEmpty) {
      setState(() => _searchResult = null);
      return;
    }
    setState(() {
      if (_showClans) {
        _searchResult = null;
      } else {
        _searchResult = LocalStorageService.searchNames(_searchController.text).isEmpty
            ? null
            : '${LocalStorageService.searchNames(_searchController.text).first.name}: ${LocalStorageService.searchNames(_searchController.text).first.meaning}';
      }
    });
  }

  void _toggleView(bool showClans) {
    setState(() {
      _showClans = showClans;
      _searchController.clear();
      _searchResult = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_showClans ? 'Traditional Clans' : 'Boys Names Meanings'),
        backgroundColor: Colors.deepPurple,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'names',
                child: ListTile(
                  leading: Icon(Icons.boy),
                  title: Text('Boys Names'),
                ),
              ),
              const PopupMenuItem(
                value: 'clans',
                child: ListTile(
                  leading: Icon(Icons.groups),
                  title: Text('Clans & Totems'),
                ),
              ),
            ],
            onSelected: (value) {
              _toggleView(value == 'clans');
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E5F5), Color(0xFFE8EAF6)],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: _showClans
                      ? 'Search clan/totem'
                      : 'Search boy name meaning',
                  labelStyle: const TextStyle(color: Colors.deepPurple),
                  prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) => _searchName(),
              ),
            ),
            if (_searchResult != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  color: Colors.orange.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      '$_searchResult',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: _showClans ? _buildClansList() : _buildNamesList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNamesList() {
    final names = LocalStorageService.getAllNames();
    if (names.isEmpty) {
      return const Center(child: Text('No names added yet'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: names.length,
      itemBuilder: (context, index) {
        final item = names[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: const Icon(Icons.person, color: Colors.deepPurple),
            title: Text(item.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item.meaning),
          ),
        );
      },
    );
  }

  Widget _buildClansList() {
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
    final filtered = _searchController.text.isEmpty
        ? clans
        : clans.where((c) =>
            c['clan']!.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            c['totem']!.toLowerCase().contains(_searchController.text.toLowerCase())).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final clan = filtered[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: const Icon(Icons.groups, color: Colors.deepPurple),
            title: Text(clan['clan']!,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Totem: ${clan['totem']} - ${clan['meaning']}'),
          ),
        );
      },
    );
  }
}