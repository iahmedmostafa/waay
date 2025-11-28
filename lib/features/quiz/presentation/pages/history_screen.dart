import 'package:flutter/material.dart';
import 'package:waay/features/quiz/presentation/pages/welcome_screen.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/question_model.dart';
import '../../data/repositories/quiz_repository.dart';
import '../widgets/custom_button.dart';
import 'history_details_screen.dart';

class HistoryScreen extends StatelessWidget {
  final int userId;

  const HistoryScreen({required this.userId,super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.historyTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: FutureBuilder<List<QuizResult>>(
            future: QuizRepository().getHistoryByUser(userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final history = snapshot.data ?? [];

              if (history.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.history,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        AppConstants.noHistory,
                        style: TextStyle(
                          fontSize: 18,
                          color: AppTheme.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final result = history[index];
                        final percentage =
                            (result.score / result.totalQuestions) * 100;

                        Color statusColor;
                        if (percentage >= 80) {
                          statusColor = AppTheme.successColor;
                        } else if (percentage >= 50) {
                          statusColor = AppTheme.warningColor;
                        } else {
                          statusColor = AppTheme.errorColor;
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      HistoryDetailsScreen(result: result),
                                ),
                              );
                            },
                            contentPadding: const EdgeInsets.all(16),
                            leading: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${percentage.toInt()}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ),
                            title: Text(
                              result.status,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(result.date),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: AppConstants.backToHome,
                    onPressed: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(
                        builder: (context) =>  WelcomeScreen(userId: userId,),
                      ),);
                    },
                    isOutlined: true,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
