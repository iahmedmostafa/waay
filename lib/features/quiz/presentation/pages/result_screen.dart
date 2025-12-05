import 'package:flutter/material.dart';
import 'package:waay/features/quiz/presentation/pages/welcome_screen.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/question_model.dart';
import '../widgets/custom_button.dart';
import 'history_screen.dart';
import 'question_screen.dart';

class ResultScreen extends StatelessWidget {
  final QuizResult result;
  final int userId ;

  const ResultScreen({super.key, required this.result, required this.userId});

  @override
  Widget build(BuildContext context) {
    final percentage = (result.score / result.totalQuestions) * 100;
    Color statusColor;
    IconData statusIcon;

    if (percentage >= 75) {
      // No cognitive impairment
      statusColor = AppTheme.successColor;
      statusIcon = Icons.sentiment_very_satisfied;
    } else if (percentage >= 50) {
      // Mild cognitive impairment
      statusColor = AppTheme.warningColor;
      statusIcon = Icons.sentiment_neutral;
    } else if (percentage >= 25) {
      // Moderate cognitive impairment
      statusColor = Colors.orange;
      statusIcon = Icons.sentiment_dissatisfied;
    } else {
      // Severe cognitive impairment
      statusColor = AppTheme.errorColor;
      statusIcon = Icons.warning_amber_rounded;
    }

    String cognitiveStatus;
    String cognitiveMessage;

    if (percentage >= 75) {
      cognitiveStatus = "لا يوجد ضعف إدراكي";
      cognitiveMessage =
      "نتيجتك تشير لعدم وجود أي مشكلات معرفية حالية. ذاكرتك وأداؤك العقلي في المعدل الطبيعي. يُفضّل الاستمرار في نمط حياة صحي للحفاظ على صحتك الذهنية.";
    } else if (percentage >= 50) {
      cognitiveStatus = "ضعف إدراكي بسيط";
      cognitiveMessage =
      "نتيجتك تشير لعلامات بسيطة جدًا من التغيرات المعرفية. ننصح بالاهتمام بنمط الحياة الصحي، وتنشيط الذاكرة، والمتابعة الدورية لسلامة أدائك العقلي.";
    } else if (percentage >= 25) {
      cognitiveStatus = "ضعف إدراكي متوسط";
      cognitiveMessage =
      "نتيجتك تشير لوجود بعض الصعوبات المتوسطة في الذاكرة أو التركيز. يُفضّل استشارة مختص لإجراء تقييم أدق، والمتابعة المبكرة تساعد في تحسين النتائج.";
    } else {
      cognitiveStatus = "ضعف إدراكي شديد";
      cognitiveMessage =
      "نتيجتك تشير لوجود علامات واضحة تستدعي تقييمًا طبيًا متخصصًا في أقرب وقت. التدخل المبكر مهم جدًا لدعم الحالة وتحسين القدرة على التعايش.";
    }


    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
          
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.psychology,
                    size: 60,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  AppConstants.resultTitle,
                  style: TextStyle(
                    fontSize: 18,
                    color: AppTheme.secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(statusIcon, size: 60, color: statusColor),
                    const SizedBox(width: 10),
                    Text(
                      '${percentage.toInt()}%',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
          
                  ],
                ),
                const SizedBox(height: 35),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        AppConstants.memoryStatus,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.secondaryTextColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        result.status,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                 Text(
                  cognitiveMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.secondaryTextColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: AppConstants.retest,
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>  QuestionScreen(userId:userId ,),
                      ),
                    );
                  },
                  backgroundColor: AppTheme.primaryColor,
                ),
                const SizedBox(height: 20),
                CustomButton(
                  text: AppConstants.historyTitle,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HistoryScreen(userId: userId),
                      ),
                    );
                  },
                  isOutlined: true,
                ),
                const SizedBox(height: 20),
                CustomButton(
                  text: AppConstants.backToHome,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WelcomeScreen(userId: userId),
                      ),
                    );
                  },
                  isOutlined: false,
                ),
                     
          
              ],
            ),
          ),
        ),
      ),
    );
  }
}
