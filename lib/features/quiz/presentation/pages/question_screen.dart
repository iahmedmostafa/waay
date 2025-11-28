import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/question_model.dart';
import '../../data/repositories/quiz_repository.dart';
import '../widgets/custom_button.dart';
import '../widgets/option_card.dart';
import 'result_screen.dart';

class QuestionScreen extends StatefulWidget {
  final int userId;
   const QuestionScreen({required this.userId ,super.key});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  final QuizRepository _repository = QuizRepository();
  List<Question> _questions = [];
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  final List<int> _userAnswers = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  void _loadQuestions() {
    setState(() {
      _questions = _repository.getQuestions();
    });
  }

  void _answerQuestion(int index) {
    setState(() {
      _selectedOptionIndex = index;
    });
  }

  void _nextQuestion() async {
    if (_selectedOptionIndex == null) return;

    // Save answer
    _userAnswers.add(_selectedOptionIndex!);

    // Check correctness
    if (_selectedOptionIndex == _questions[_currentIndex].correctIndex) {
      _score++;
    }

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
      });
    } else {
      // Quiz Completed
      final percentage = (_score / _questions.length) * 100;
      String status;
      if (percentage >= 80) {
        status = 'ممتاز';
      } else if (percentage >= 50) {
        status = 'جيد';
      } else {
        status = 'يحتاج للتحسين';
      }

      final result = QuizResult(
        score: _score,
        totalQuestions: _questions.length,
        date: DateTime.now().toString().split('.')[0],
        status: status,
        answers: _userAnswers,
      );

      await _repository.saveResultForUser(result, widget.userId);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ResultScreen(result: result,userId: widget.userId,)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'سؤال ${_currentIndex + 1} من ${_questions.length}',
                    style: const TextStyle(color: AppTheme.secondaryTextColor),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                color: AppTheme.primaryColor,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 40),
              Text(
                question.text,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: ListView.builder(
                  itemCount: question.options.length,
                  itemBuilder: (context, index) {
                    return OptionCard(
                      text: question.options[index],
                      isSelected: _selectedOptionIndex == index,
                      onTap: () => _answerQuestion(index),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: AppConstants.next,
                onPressed: _selectedOptionIndex != null ? _nextQuestion : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
