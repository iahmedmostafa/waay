import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/question_model.dart';
import '../../data/repositories/quiz_repository.dart';

class HistoryDetailsScreen extends StatelessWidget {
  final QuizResult result;

  const HistoryDetailsScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final questions = QuizRepository().getQuestions();

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الاختبار'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(24.0),
          itemCount: questions.length,
          itemBuilder: (context, index) {
            // Handle case where questions might have changed or answers list is shorter
            if (index >= result.answers.length) return const SizedBox.shrink();

            final question = questions[index];
            final userAnswerIndex = result.answers[index];
            final isCorrect = userAnswerIndex == question.correctIndex;

            return Card(
              margin: const EdgeInsets.only(bottom: 24),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سؤال ${index + 1}: ${question.text}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (question.questionImage != null) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          question.questionImage!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 200,
                              width: double.infinity,
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.image_not_supported,
                                size: 50,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    ...List.generate(question.options.length, (optionIndex) {
                      final isSelected = userAnswerIndex == optionIndex;
                      final isCorrectOption =
                          question.correctIndex == optionIndex;

                      Color? backgroundColor;
                      Color textColor = Colors.black;
                      IconData? icon;

                      if (isSelected) {
                        if (isCorrect) {
                          backgroundColor = AppTheme.successColor.withOpacity(
                            0.1,
                          );
                          textColor = AppTheme.successColor;
                          icon = Icons.check_circle;
                        } else {
                          backgroundColor = AppTheme.errorColor.withOpacity(
                            0.1,
                          );
                          textColor = AppTheme.errorColor;
                          icon = Icons.cancel;
                        }
                      } else if (isCorrectOption && !isCorrect) {
                        // Show correct answer if user was wrong
                        backgroundColor = AppTheme.successColor.withOpacity(
                          0.1,
                        );
                        textColor = AppTheme.successColor;
                        icon = Icons.check_circle_outline;
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: backgroundColor ?? Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: backgroundColor != null
                                ? textColor
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child:
                                  question.optionImages != null &&
                                      question.optionImages!.length >
                                          optionIndex
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.asset(
                                        question.optionImages![optionIndex],
                                        height: 100,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.image_not_supported,
                                                color: Colors.grey,
                                              );
                                            },
                                      ),
                                    )
                                  : Text(
                                      question.options[optionIndex],
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight:
                                            isSelected || isCorrectOption
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                            ),
                            if (icon != null) Icon(icon, color: textColor),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
