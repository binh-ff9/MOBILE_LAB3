import 'dart:io' show Platform, Directory, File;
import 'dart:convert' show jsonEncode, jsonDecode;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Hồi phòng bộ nhớ (In-memory fallback) phòng trường hợp chạy trên Windows Desktop không hỗ trợ SQLite hoặc chạy trên web
  bool _useInMemoryFallback = false;

  Map<String, dynamic> _fallbackProfile = {
    'name': 'Nguyễn Duy Bình',
    'email': 'orlando.diggs@email.com',
    'location': 'California, USA',
    'followers': '120k',
    'following': '23k',
    'about_me':
        'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Lectus id commodo egestas metus interdum dolor.',
  };

  final List<Map<String, dynamic>> _fallbackExperiences = [
    {
      'id': 1,
      'title': 'Manager',
      'company': 'Amazon Inc',
      'duration': 'Jan 2015 - Feb 2022 • 5 Years',
    },
  ];

  final List<Map<String, dynamic>> _fallbackEducations = [
    {
      'id': 1,
      'degree': 'Information Technology',
      'school': 'University of Oxford',
      'duration': 'Sep 2010 - Aug 2013 • 5 Years',
    },
  ];

  List<Map<String, dynamic>> _fallbackSkills = [
    {'id': 1, 'name': 'Leadership'},
    {'id': 2, 'name': 'Teamwork'},
    {'id': 3, 'name': 'Visioner'},
    {'id': 4, 'name': 'Target oriented'},
    {'id': 5, 'name': 'Consistent'},
    {'id': 6, 'name': 'Good communication skills'},
    {'id': 7, 'name': 'English'},
    {'id': 8, 'name': 'Responsibility'},
  ];

  List<Map<String, dynamic>> _fallbackLanguages = [
    {'id': 1, 'name': 'English'},
    {'id': 2, 'name': 'German'},
    {'id': 3, 'name': 'Spanish'},
    {'id': 4, 'name': 'Mandarin'},
    {'id': 5, 'name': 'Italy'},
  ];

  final List<Map<String, dynamic>> _fallbackAppreciations = [
    {
      'id': 1,
      'title': 'Wireless Symposium (RWS)',
      'recipient': 'Young Scientist',
      'year': '2014',
    },
  ];

  DatabaseHelper._init();

  Future<Database?> get database async {
    if (_useInMemoryFallback) return null;
    if (_database != null) return _database!;

    try {
      _database = await _initDB('profile_app.db');
      return _database!;
    } catch (e) {
      print(
        "SQLite failed to initialize, falling back to JSON storage safely: $e",
      );
      _useInMemoryFallback = true;
      await _loadFallbackDataFromDisk(); // Tải dữ liệu dự phòng từ file JSON đã lưu trước đó nếu có!
      return null;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT,
        location TEXT,
        followers TEXT,
        following TEXT,
        about_me TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE experiences (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        company TEXT,
        duration TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE educations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        degree TEXT,
        school TEXT,
        duration TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE skills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE languages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE appreciations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        recipient TEXT,
        year TEXT
      )
    ''');

    await _insertSeedData(db);
  }

  Future<void> _insertSeedData(Database db) async {
    await db.insert('profile', _fallbackProfile);

    for (var exp in _fallbackExperiences) {
      await db.insert('experiences', exp);
    }

    for (var edu in _fallbackEducations) {
      await db.insert('educations', edu);
    }

    for (var skill in _fallbackSkills) {
      await db.insert('skills', {'name': skill['name']});
    }

    for (var lang in _fallbackLanguages) {
      await db.insert('languages', {'name': lang['name']});
    }

    for (var app in _fallbackAppreciations) {
      await db.insert('appreciations', app);
    }
  }

  // --- Fallback JSON Persistence ---
  Future<File> get _fallbackFile async {
    String directory = "";
    if (kIsWeb) {
      directory = "/web";
    } else if (Platform.isWindows) {
      directory = Platform.environment['APPDATA'] ?? Directory.current.path;
    } else {
      directory = Directory.systemTemp.path;
    }
    return File(join(directory, 'profile_fallback_data.json'));
  }

  Future<void> _saveFallbackDataToDisk() async {
    try {
      final file = await _fallbackFile;
      final data = {
        'profile': _fallbackProfile,
        'experiences': _fallbackExperiences,
        'educations': _fallbackEducations,
        'skills': _fallbackSkills,
        'languages': _fallbackLanguages,
        'appreciations': _fallbackAppreciations,
      };
      await file.writeAsString(jsonEncode(data));
      print("Persisted fallback data to JSON file: ${file.path}");
    } catch (e) {
      print("Failed to save fallback data to disk: $e");
    }
  }

  Future<void> _loadFallbackDataFromDisk() async {
    try {
      final file = await _fallbackFile;
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;

        if (data.containsKey('profile')) {
          _fallbackProfile = Map<String, dynamic>.from(data['profile']);
        }
        if (data.containsKey('experiences')) {
          _fallbackExperiences.clear();
          _fallbackExperiences.addAll(
            List<Map<String, dynamic>>.from(data['experiences']),
          );
        }
        if (data.containsKey('educations')) {
          _fallbackEducations.clear();
          _fallbackEducations.addAll(
            List<Map<String, dynamic>>.from(data['educations']),
          );
        }
        if (data.containsKey('skills')) {
          _fallbackSkills = List<Map<String, dynamic>>.from(data['skills']);
        }
        if (data.containsKey('languages')) {
          _fallbackLanguages = List<Map<String, dynamic>>.from(
            data['languages'],
          );
        }
        if (data.containsKey('appreciations')) {
          _fallbackAppreciations.clear();
          _fallbackAppreciations.addAll(
            List<Map<String, dynamic>>.from(data['appreciations']),
          );
        }
        print("Loaded persisted fallback data from JSON successfully.");
      }
    } catch (e) {
      print("Failed to load fallback data from disk: $e");
    }
  }

  // --- CRUD Profile ---
  Future<Map<String, dynamic>?> getProfile() async {
    final db = await database;
    if (db == null) return _fallbackProfile;

    try {
      final result = await db.query('profile', limit: 1);
      return result.isNotEmpty ? result.first : _fallbackProfile;
    } catch (e) {
      return _fallbackProfile;
    }
  }

  Future<int> updateProfile(Map<String, dynamic> data) async {
    final db = await database;
    if (db == null) {
      _fallbackProfile = {..._fallbackProfile, ...data};
      await _saveFallbackDataToDisk();
      return 1;
    }

    try {
      final res = await db.update(
        'profile',
        data,
        where: 'id = ?',
        whereArgs: [1],
      );
      return res;
    } catch (e) {
      _fallbackProfile = {..._fallbackProfile, ...data};
      await _saveFallbackDataToDisk();
      return 1;
    }
  }

  // --- CRUD Experiences ---
  Future<List<Map<String, dynamic>>> getExperiences() async {
    final db = await database;
    if (db == null) return _fallbackExperiences;

    try {
      return await db.query('experiences');
    } catch (e) {
      return _fallbackExperiences;
    }
  }

  Future<int> addExperience(Map<String, dynamic> data) async {
    final db = await database;
    if (db == null) {
      final nextId = _fallbackExperiences.isEmpty
          ? 1
          : (_fallbackExperiences.last['id'] as int) + 1;
      _fallbackExperiences.add({'id': nextId, ...data});
      await _saveFallbackDataToDisk();
      return nextId;
    }
    try {
      return await db.insert('experiences', data);
    } catch (e) {
      final nextId = _fallbackExperiences.isEmpty
          ? 1
          : (_fallbackExperiences.last['id'] as int) + 1;
      _fallbackExperiences.add({'id': nextId, ...data});
      await _saveFallbackDataToDisk();
      return nextId;
    }
  }

  Future<int> updateExperience(int id, Map<String, dynamic> data) async {
    final db = await database;
    if (db == null) {
      final index = _fallbackExperiences.indexWhere((e) => e['id'] == id);
      if (index != -1) {
        _fallbackExperiences[index] = {'id': id, ...data};
        await _saveFallbackDataToDisk();
      }
      return 1;
    }
    try {
      return await db.update(
        'experiences',
        data,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      final index = _fallbackExperiences.indexWhere((e) => e['id'] == id);
      if (index != -1) {
        _fallbackExperiences[index] = {'id': id, ...data};
        await _saveFallbackDataToDisk();
      }
      return 1;
    }
  }

  // --- CRUD Educations ---
  Future<List<Map<String, dynamic>>> getEducations() async {
    final db = await database;
    if (db == null) return _fallbackEducations;

    try {
      return await db.query('educations');
    } catch (e) {
      return _fallbackEducations;
    }
  }

  Future<int> addEducation(Map<String, dynamic> data) async {
    final db = await database;
    if (db == null) {
      final nextId = _fallbackEducations.isEmpty
          ? 1
          : (_fallbackEducations.last['id'] as int) + 1;
      _fallbackEducations.add({'id': nextId, ...data});
      await _saveFallbackDataToDisk();
      return nextId;
    }
    try {
      return await db.insert('educations', data);
    } catch (e) {
      final nextId = _fallbackEducations.isEmpty
          ? 1
          : (_fallbackEducations.last['id'] as int) + 1;
      _fallbackEducations.add({'id': nextId, ...data});
      await _saveFallbackDataToDisk();
      return nextId;
    }
  }

  Future<int> updateEducation(int id, Map<String, dynamic> data) async {
    final db = await database;
    if (db == null) {
      final index = _fallbackEducations.indexWhere((e) => e['id'] == id);
      if (index != -1) {
        _fallbackEducations[index] = {'id': id, ...data};
        await _saveFallbackDataToDisk();
      }
      return 1;
    }
    try {
      return await db.update(
        'educations',
        data,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      final index = _fallbackEducations.indexWhere((e) => e['id'] == id);
      if (index != -1) {
        _fallbackEducations[index] = {'id': id, ...data};
        await _saveFallbackDataToDisk();
      }
      return 1;
    }
  }

  // --- CRUD Skills ---
  Future<List<Map<String, dynamic>>> getSkills() async {
    final db = await database;
    if (db == null) return _fallbackSkills;

    try {
      return await db.query('skills');
    } catch (e) {
      return _fallbackSkills;
    }
  }

  Future<void> saveSkills(List<String> skillNames) async {
    final db = await database;
    if (db == null) {
      _fallbackSkills = List.generate(
        skillNames.length,
        (i) => {'id': i + 1, 'name': skillNames[i]},
      );
      await _saveFallbackDataToDisk();
      return;
    }

    try {
      await db.delete('skills');
      for (var name in skillNames) {
        await db.insert('skills', {'name': name});
      }
    } catch (e) {
      _fallbackSkills = List.generate(
        skillNames.length,
        (i) => {'id': i + 1, 'name': skillNames[i]},
      );
      await _saveFallbackDataToDisk();
    }
  }

  // --- CRUD Languages ---
  Future<List<Map<String, dynamic>>> getLanguages() async {
    final db = await database;
    if (db == null) return _fallbackLanguages;

    try {
      return await db.query('languages');
    } catch (e) {
      return _fallbackLanguages;
    }
  }

  Future<void> saveLanguages(List<String> langNames) async {
    final db = await database;
    if (db == null) {
      _fallbackLanguages = List.generate(
        langNames.length,
        (i) => {'id': i + 1, 'name': langNames[i]},
      );
      await _saveFallbackDataToDisk();
      return;
    }

    try {
      await db.delete('languages');
      for (var name in langNames) {
        await db.insert('languages', {'name': name});
      }
    } catch (e) {
      _fallbackLanguages = List.generate(
        langNames.length,
        (i) => {'id': i + 1, 'name': langNames[i]},
      );
      await _saveFallbackDataToDisk();
    }
  }

  // --- CRUD Appreciations ---
  Future<List<Map<String, dynamic>>> getAppreciations() async {
    final db = await database;
    if (db == null) return _fallbackAppreciations;

    try {
      return await db.query('appreciations');
    } catch (e) {
      return _fallbackAppreciations;
    }
  }

  Future<int> addAppreciation(Map<String, dynamic> data) async {
    final db = await database;
    if (db == null) {
      final nextId = _fallbackAppreciations.isEmpty
          ? 1
          : (_fallbackAppreciations.last['id'] as int) + 1;
      _fallbackAppreciations.add({'id': nextId, ...data});
      await _saveFallbackDataToDisk();
      return nextId;
    }
    try {
      return await db.insert('appreciations', data);
    } catch (e) {
      final nextId = _fallbackAppreciations.isEmpty
          ? 1
          : (_fallbackAppreciations.last['id'] as int) + 1;
      _fallbackAppreciations.add({'id': nextId, ...data});
      await _saveFallbackDataToDisk();
      return nextId;
    }
  }

  Future<int> updateAppreciation(int id, Map<String, dynamic> data) async {
    final db = await database;
    if (db == null) {
      final index = _fallbackAppreciations.indexWhere((e) => e['id'] == id);
      if (index != -1) {
        _fallbackAppreciations[index] = {'id': id, ...data};
        await _saveFallbackDataToDisk();
      }
      return 1;
    }
    try {
      return await db.update(
        'appreciations',
        data,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      final index = _fallbackAppreciations.indexWhere((e) => e['id'] == id);
      if (index != -1) {
        _fallbackAppreciations[index] = {'id': id, ...data};
        await _saveFallbackDataToDisk();
      }
      return 1;
    }
  }
}
