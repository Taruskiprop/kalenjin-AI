import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/services.dart';

class TranslationHistory {
  final String english;
  final String kalenjin;
  final DateTime timestamp;

  TranslationHistory({
    required this.english,
    required this.kalenjin,
    required this.timestamp,
  });
}

class LocalDictionary {
  final String english;
  final String kalenjin;

  LocalDictionary({
    required this.english,
    required this.kalenjin,
  });
}

class FavoriteWord {
  final String english;
  final String kalenjin;

  FavoriteWord({
    required this.english,
    required this.kalenjin,
  });
}

class NameMeaning {
  final String name;
  final String meaning;

  NameMeaning({
    required this.name,
    required this.meaning,
  });
}

class LocalStorageService {
  static const String _translationBoxName = 'translations';
  static const String _dictionaryBoxName = 'dictionary';
  static const String _favoritesBoxName = 'favorites';
  static const String _namesBoxName = 'name_meanings';
  static const String _usersBoxName = 'local_users';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TranslationHistoryAdapter());
    Hive.registerAdapter(LocalDictionaryAdapter());
    Hive.registerAdapter(FavoriteWordAdapter());
    Hive.registerAdapter(NameMeaningAdapter());
    try {
      await Hive.openBox<TranslationHistory>(_translationBoxName);
    } catch (e) {
      await Hive.deleteBoxFromDisk(_translationBoxName);
      await Hive.openBox<TranslationHistory>(_translationBoxName);
    }
    try {
      await Hive.openBox<LocalDictionary>(_dictionaryBoxName);
    } catch (e) {
      await Hive.deleteBoxFromDisk(_dictionaryBoxName);
      await Hive.openBox<LocalDictionary>(_dictionaryBoxName);
    }
    try {
      await Hive.openBox<FavoriteWord>(_favoritesBoxName);
    } catch (e) {
      await Hive.deleteBoxFromDisk(_favoritesBoxName);
      await Hive.openBox<FavoriteWord>(_favoritesBoxName);
    }
    try {
      await Hive.openBox<NameMeaning>(_namesBoxName);
    } catch (e) {
      await Hive.deleteBoxFromDisk(_namesBoxName);
      await Hive.openBox<NameMeaning>(_namesBoxName);
    }
    try {
      await Hive.openBox<Map>(_usersBoxName);
    } catch (e) {
      await Hive.deleteBoxFromDisk(_usersBoxName);
      await Hive.openBox<Map>(_usersBoxName);
    }
    await _loadDefaultUsers();
    await _loadDefaultDictionary();
    await _loadDefaultNames();
  }

  static Future<void> _loadDefaultUsers() async {
    final box = Hive.box<Map>(_usersBoxName);
    if (box.isEmpty) {
      await box.put('kipropboniface@gmail.com', {'password': '1234', 'role': 'user'});
    }
  }

  static bool validateUser(String email, String password) {
    final box = Hive.box<Map>(_usersBoxName);
    if (box.containsKey(email)) {
      final user = box.get(email);
      return user?['password'] == password;
    }
    return false;
  }

  static Future<void> registerLocalUser(String email, String password, {String? username}) async {
    final box = Hive.box<Map>(_usersBoxName);
    final userData = {'password': password, 'role': 'user'};
    if (username != null && username.isNotEmpty) {
      userData['username'] = username;
    }
    await box.put(email, userData);
  }

  static bool isLocalUserRegistered(String email) {
    final box = Hive.box<Map>(_usersBoxName);
    return box.containsKey(email);
  }

  static String? getUsername(String email) {
    final box = Hive.box<Map>(_usersBoxName);
    final user = box.get(email);
    return user?['username'];
  }

  static Future<void> _loadDefaultDictionary() async {
    final box = _dictionaryStorageBox;
    if (box.isEmpty) {
      final csvString = await rootBundle.loadString('assets/kalenjin Dataset.csv');
      final lines = csvString.split('\n');
      for (final line in lines.skip(1)) {
        final parts = line.split(',');
        if (parts.length == 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
          await box.add(LocalDictionary(english: parts[0], kalenjin: parts[1]));
        }
      }
    }
  }

  static Future<void> _loadDefaultNames() async {
    final box = _nameMeaningsBox;
    if (box.isEmpty) {
      final defaultBoysNames = [
        NameMeaning(name: 'Kiprop', meaning: 'Born during the rain season'),
        NameMeaning(name: 'Kiprono', meaning: 'Born near the road/path'),
        NameMeaning(name: 'Chebet', meaning: 'Born during the time of eating'),
        NameMeaning(name: 'Jepkoech', meaning: 'Born during the time of eating yam'),
        NameMeaning(name: 'Rutto', meaning: 'Born during dry season'),
        NameMeaning(name: 'Kiplimo', meaning: 'Born during the time of eating vegetables'),
        NameMeaning(name: 'Arap', meaning: 'Traditional title for first born son'),
        NameMeaning(name: 'Kiptoo', meaning: 'Born during the planting season'),
        NameMeaning(name: 'Rotich', meaning: 'Born during dry season'),
        NameMeaning(name: 'Kipchoge', meaning: 'Born during the time of eating maize'),
        NameMeaning(name: 'Kipkorir', meaning: 'Born during the time of eating millet'),
        NameMeaning(name: 'Kiptanui', meaning: 'Born during the time of eating sorghum'),
        NameMeaning(name: 'Kipchumba', meaning: 'Born during the time of peace'),
        NameMeaning(name: 'Kipchwer', meaning: 'Born during the time of brewing beer'),
        NameMeaning(name: 'Kipruto', meaning: 'Born during the time of harvest'),
        NameMeaning(name: 'Kipmaiyo', meaning: 'Born during the time of migration'),
        NameMeaning(name: 'Kiprot', meaning: 'Born during the time of running'),
        NameMeaning(name: 'Kipsirgo', meaning: 'Born during the time of counting'),
        NameMeaning(name: 'Kiptalam', meaning: 'Born during circumcision season'),
        NameMeaning(name: 'Kipng\'ok', meaning: 'Born during the time of prayer'),
        NameMeaning(name: 'Kipchep', meaning: 'Born during the time of sheep'),
        NameMeaning(name: 'Kipkokwo', meaning: 'Born during the time of cows'),
        NameMeaning(name: 'Kipsang', meaning: 'Born during the time of blessings'),
        NameMeaning(name: 'Kiprotich', meaning: 'Born during the time of gathering'),
        NameMeaning(name: 'Kipchirchir', meaning: 'Born during the time of morning'),
        NameMeaning(name: 'Kiprono', meaning: 'Born near the road'),
        NameMeaning(name: 'Kipwol', meaning: 'Born during the time of rain'),
        NameMeaning(name: 'Kipkwony', meaning: 'Born during the time of grinding'),
      ];
      for (final name in defaultBoysNames) {
        await box.add(name);
      }
    }
  }

  static Box<TranslationHistory> get _translationHistoryBox =>
      Hive.box<TranslationHistory>(_translationBoxName);

  static Future<void> saveTranslation(String english, String kalenjin) async {
    final history = TranslationHistory(
      english: english,
      kalenjin: kalenjin,
      timestamp: DateTime.now(),
    );
    final box = _translationHistoryBox;
    await box.add(history);
    if (box.length > 50) {
      await box.deleteAt(0);
    }
  }

  static List<TranslationHistory> getTranslationHistory() {
    return _translationHistoryBox.values.toList().reversed.toList();
  }

  static Future<void> deleteTranslation(int index) async {
    final box = _translationHistoryBox;
    await box.deleteAt(box.length - 1 - index);
  }

  static Future<void> clearHistory() async {
    await _translationHistoryBox.clear();
  }

  static Box<LocalDictionary> get _dictionaryStorageBox =>
      Hive.box<LocalDictionary>(_dictionaryBoxName);

  static Future<void> addWord(String english, String kalenjin) async {
    await _dictionaryStorageBox.add(LocalDictionary(english: english, kalenjin: kalenjin));
  }

  static Future<void> deleteWord(int index) async {
    await _dictionaryStorageBox.deleteAt(index);
  }

  static List<LocalDictionary> getAllWords() {
    return _dictionaryStorageBox.values.toList();
  }

  static Future<void> clearDictionary() async {
    await _dictionaryStorageBox.clear();
  }

  static Box<FavoriteWord> get _favoritesStorageBox =>
      Hive.box<FavoriteWord>(_favoritesBoxName);

  static Future<void> addFavorite(String english, String kalenjin) async {
    final existing = _favoritesStorageBox.values
        .where((f) => f.english == english)
        .toList();
    if (existing.isEmpty) {
      await _favoritesStorageBox.add(FavoriteWord(english: english, kalenjin: kalenjin));
    }
  }

  static Future<void> removeFavorite(String english) async {
    final keys = _favoritesStorageBox.toMap().entries
        .where((e) => e.value.english == english)
        .map((e) => e.key);
    for (final key in keys) {
      await _favoritesStorageBox.delete(key);
    }
  }

  static List<FavoriteWord> getFavorites() {
    return _favoritesStorageBox.values.toList();
  }

  static bool isFavorite(String english) {
    return _favoritesStorageBox.values.any((f) => f.english == english);
  }

  static Box<NameMeaning> get _nameMeaningsBox =>
      Hive.box<NameMeaning>(_namesBoxName);

  static Future<void> addName(String name, String meaning) async {
    await _nameMeaningsBox.add(NameMeaning(name: name, meaning: meaning));
  }

  static List<NameMeaning> getAllNames() {
    return _nameMeaningsBox.values.toList();
  }

  static String? getNameMeaning(String name) {
    try {
      final match = _nameMeaningsBox.values.firstWhere(
          (n) => n.name.toLowerCase() == name.toLowerCase());
      return match.meaning;
    } catch (_) {
      return null;
    }
  }

  static List<NameMeaning> searchNames(String query) {
    if (query.isEmpty) return getAllNames();
    return _nameMeaningsBox.values
        .where((n) => n.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

class TranslationHistoryAdapter extends TypeAdapter<TranslationHistory> {
  @override
  final int typeId = 0;

  @override
  TranslationHistory read(BinaryReader reader) {
    return TranslationHistory(
      english: reader.readString(),
      kalenjin: reader.readString(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, TranslationHistory obj) {
    writer.writeString(obj.english);
    writer.writeString(obj.kalenjin);
    writer.writeInt(obj.timestamp.millisecondsSinceEpoch);
  }
}

class LocalDictionaryAdapter extends TypeAdapter<LocalDictionary> {
  @override
  final int typeId = 1;

  @override
  LocalDictionary read(BinaryReader reader) {
    return LocalDictionary(
      english: reader.readString(),
      kalenjin: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, LocalDictionary obj) {
    writer.writeString(obj.english);
    writer.writeString(obj.kalenjin);
  }
}

class FavoriteWordAdapter extends TypeAdapter<FavoriteWord> {
  @override
  final int typeId = 2;

  @override
  FavoriteWord read(BinaryReader reader) {
    return FavoriteWord(
      english: reader.readString(),
      kalenjin: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteWord obj) {
    writer.writeString(obj.english);
    writer.writeString(obj.kalenjin);
  }
}

class NameMeaningAdapter extends TypeAdapter<NameMeaning> {
  @override
  final int typeId = 3;

  @override
  NameMeaning read(BinaryReader reader) {
    return NameMeaning(
      name: reader.readString(),
      meaning: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, NameMeaning obj) {
    writer.writeString(obj.name);
    writer.writeString(obj.meaning);
  }
}