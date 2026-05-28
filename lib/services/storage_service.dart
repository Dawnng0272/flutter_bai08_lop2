import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/vocabulary.dart';

class StorageService {
  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/vocabularies.json');
  }

  Future<List<Vocabulary>> loadVocabularies() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      final List<dynamic> jsonList = jsonDecode(content);
      return jsonList.map((json) => Vocabulary.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveVocabularies(List<Vocabulary> list) async {
    final file = await _getFile();
    final jsonList = list.map((v) => v.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
  }
}