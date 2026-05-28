import 'package:flutter/material.dart';
import '../models/vocabulary.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import 'learn_screen.dart';
import 'quiz_screen.dart';
import 'reminder_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _meaningController = TextEditingController();
  final StorageService _storageService = StorageService();

  void _saveAndSchedule() async {
    String word = _wordController.text.trim();
    String meaning = _meaningController.text.trim();

    if (word.isEmpty || meaning.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ Từ và Nghĩa!')),
      );
      return;
    }

    int id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    // DateTime reminderTime = DateTime.now().add(const Duration(minutes: 10));
    DateTime reminderTime = DateTime.now().add(const Duration(seconds: 10));

    Vocabulary newVocab = Vocabulary(
      id: id,
      word: word,
      meaning: meaning,
      reminderTime: reminderTime,
    );

    List<Vocabulary> list = await _storageService.loadVocabularies();
    list.add(newVocab);
    await _storageService.saveVocabularies(list);

    // 1. Hiển thị Notification
    await NotificationService().showInstantNotification(
      'Đã lưu thành công!',
      'Hãy ôn tập từ "$word" sau 10 giây.',
    );

    // 2. Lên lịch nhắc nhở sau 10 giây
    await NotificationService().scheduleNotification(id, word, meaning);

    // 3. Hiển thị thông tin ở SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã lưu và lên lịch nhắc học từ sau 10 giây'),
        backgroundColor: Colors.black87,
      ),
    );

    _wordController.clear();
    _meaningController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ứng dụng học từ vựng'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.blue),
              ),
              accountName: const Text(
                'Trợ lý học từ vựng',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              accountEmail: null,
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Trang chính'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('Học từ'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LearnScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Kiểm tra từ'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Lịch nhắc'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ReminderScreen()));
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _wordController,
              decoration: const InputDecoration(labelText: 'Từ'),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _meaningController,
              decoration: const InputDecoration(labelText: 'Nghĩa'),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveAndSchedule,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade100,
                foregroundColor: Colors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                elevation: 1,
              ),
              child: const Text('Lưu & Nhắc học sau 10 giây', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}