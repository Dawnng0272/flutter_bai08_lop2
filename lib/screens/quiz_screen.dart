import 'dart:math';
import 'package:flutter/material.dart';
import '../models/vocabulary.dart';
import '../services/storage_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({Key? key}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final StorageService _storageService = StorageService();
  List<Vocabulary> _vocabList = [];
  
  int _questionIndex = 0;
  int _correctCount = 0;
  int _wrongCount = 0;
  
  String _currentQuestionWord = "";
  String _currentDisplayedMeaning = "";
  bool _isPairCorrect = true;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  void _loadQuiz() async {
    _vocabList = await _storageService.loadVocabularies();
    if (_vocabList.isNotEmpty) {
      _generateQuestion();
    }
    if (mounted) setState(() {});
  }

  void _generateQuestion() {
    final random = Random();
    int correctIndex = random.nextInt(_vocabList.length);
    _currentQuestionWord = _vocabList[correctIndex].word;

    // 50% cơ hội hiển thị nghĩa đúng, 50% cơ hội hiển thị nghĩa sai ngẫu nhiên
    _isPairCorrect = random.nextBool();
    if (_isPairCorrect || _vocabList.length == 1) {
      _currentDisplayedMeaning = _vocabList[correctIndex].meaning;
      _isPairCorrect = true; 
    } else {
      int wrongIndex;
      do {
        wrongIndex = random.nextInt(_vocabList.length);
      } while (wrongIndex == correctIndex);
      _currentDisplayedMeaning = _vocabList[wrongIndex].meaning;
    }
  }

  void _submitAnswer(bool userChoice) {
    if (userChoice == _isPairCorrect) {
      _correctCount++;
    } else {
      _wrongCount++;
    }

    _questionIndex++;
    if (_questionIndex >= 10 || _questionIndex >= _vocabList.length * 2) {
      _showResultDialog();
    } else {
      _generateQuestion();
      setState(() {});
    }
  }

  void _showResultDialog() {
    int total = _correctCount + _wrongCount;
    double percentage = total > 0 ? (_correctCount / total) * 100 : 0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Kết thúc bài kiểm tra', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tổng số câu: $total'),
            const SizedBox(height: 5),
            Text('✓ Đúng: $_correctCount', style: const TextStyle(color: Colors.green)),
            const SizedBox(height: 5),
            Text('✗ Sai: $_wrongCount', style: const TextStyle(color: Colors.orange)),
            const SizedBox(height: 5),
            Text('Tỷ lệ chính xác: ${percentage.toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _questionIndex = 0;
                _correctCount = 0;
                _wrongCount = 0;
                _generateQuestion();
              });
            },
            child: const Text('Làm lại'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Thoát'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trắc nghiệm Đúng / Sai'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: _vocabList.isEmpty
          ? const Center(child: Text('Chưa có đủ dữ liệu từ vựng để làm bài kiểm tra!'))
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
                        child: Text('✓ Đúng: $_correctCount', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(8)),
                        child: Text('✗ Sai: $_wrongCount', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 60),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_currentQuestionWord, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(10)),
                            child: Text(_currentDisplayedMeaning, style: const TextStyle(fontSize: 22, color: Colors.black54)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _submitAnswer(true),
                          icon: const Icon(Icons.check),
                          label: const Text('Đúng'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _submitAnswer(false),
                          icon: const Icon(Icons.close),
                          label: const Text('Sai'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}