import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/vocabulary.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({Key? key}) : super(key: key);

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final StorageService _storageService = StorageService();
  List<Vocabulary> _reminders = [];

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  void _loadReminders() async {
    List<Vocabulary> list = await _storageService.loadVocabularies();
    // Lọc ra các từ có lịch nhắc ở tương lai (chưa thông báo)
    _reminders = list.where((v) => v.reminderTime.isAfter(DateTime.now())).toList();
    if (mounted) setState(() {});
  }

  void _deleteReminder(Vocabulary vocab) async {
    // Hủy lịch thông báo trong hệ thống đẩy
    await NotificationService().cancelNotification(vocab.id);

    // Xóa từ vựng khỏi tệp lưu trữ dữ liệu
    List<Vocabulary> list = await _storageService.loadVocabularies();
    list.removeWhere((v) => v.id == vocab.id);
    await _storageService.saveVocabularies(list);

    _loadReminders();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã xóa lịch nhắc vĩnh viễn!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch nhắc'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: _reminders.isEmpty
          ? const Center(child: Text('Không có lịch nhắc nào đang chờ hiển thị.'))
          : ListView.builder(
              itemCount: _reminders.length,
              itemBuilder: (context, index) {
                final item = _reminders[index];
                final formattedTime = DateFormat('dd/MM/yyyy HH:mm').format(item.reminderTime);

                return ListTile(
                  leading: const Icon(Icons.alarm, color: Colors.blueGrey),
                  title: const Text('Ôn từ vựng mới', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${item.word} - ${item.meaning}\nLên lịch: $formattedTime'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () => _deleteReminder(item),
                  ),
                );
              },
            ),
    );
  }
}