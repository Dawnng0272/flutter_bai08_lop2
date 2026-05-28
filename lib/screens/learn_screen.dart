import 'package:flutter/material.dart';
import '../models/vocabulary.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({Key? key}) : super(key: key);

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final StorageService _storageService = StorageService();
  final TextEditingController _answerController = TextEditingController();

  List<Vocabulary> _vocabList = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  int _wrongCount = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    _vocabList = await _storageService.loadVocabularies();
    if (mounted) setState(() {});
  }

  void _checkAnswer() {
    if (_vocabList.isEmpty) return;

    String currentMeaning = _vocabList[_currentIndex].meaning.trim().toLowerCase();
    String userAnswer = _answerController.text.trim().toLowerCase();

    if (userAnswer == currentMeaning) {
      _correctCount++;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chính xác!'), backgroundColor: Colors.green),
      );
      _nextWord();
    } else {
      _wrongCount++;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sai rồi!'), backgroundColor: Colors.red),
      );
      
      // Kiểm tra nếu số từ sai là bội số của 3 thì hiển thị notification
      if (_wrongCount > 0 && _wrongCount % 3 == 0) {
        NotificationService().showInstantNotification(
          'Chú ý ôn tập!',
          'Bạn đã trả lời sai $_wrongCount từ rồi. Cố gắng lên nhé!',
        );
      }
    }
    _answerController.clear();
    setState(() {});
  }

  void _nextWord() {
    if (_currentIndex < _vocabList.length - 1) {
      _currentIndex++;
    } else {
      _currentIndex = 0; // Quay lại từ đầu nếu hết danh sách
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ôn tập từ mới'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: _vocabList.isEmpty
          ? const Center(child: Text('Chưa có từ vựng nào để học!'))
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
                        child: Text('✓ $_correctCount từ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(8)),
                        child: Text('✗ $_wrongCount từ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),
                  Card(
                    color: Colors.blue.shade100,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Column(
                        children: [
                          Text(
                            _vocabList[_currentIndex].word,
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _answerController,
                            decoration: const InputDecoration(
                              hintText: 'Nhập nghĩa tiếng Việt',
                              fillColor: Colors.white,
                              filled: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _checkAnswer,
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                            child: const Text('Check'),
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
    );
  }
}