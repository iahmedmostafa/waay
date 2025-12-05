import 'package:flutter/material.dart';
import 'package:waay/features/quiz/data/repositories/quiz_repository.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/info_card.dart';
import 'history_screen.dart';
import 'question_screen.dart';

class WelcomeScreen extends StatefulWidget {
 final int userId;
   const WelcomeScreen({required this.userId ,super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  QuizRepository quizRepository = QuizRepository();
  String userName = '';

 Future getUserName() async {
    final user = await quizRepository.getUserById(widget.userId);
    user!=null ? userName = user['username'] : userName = '';
    setState(() {});
 }
  String getFirstName(String fullName) {
    return fullName.trim().split(' ')[0];
  }


  @override
  Widget build(BuildContext context) {
    getUserName();
    String name= getFirstName(userName);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Logo Placeholder
              Container(
                width: 100,
                height: 100,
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
              const SizedBox(height: 24),
               Text(
                "مرحباً بك يا $name 😊",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                AppConstants.welcomeSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.secondaryTextColor,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InfoCard(title: AppConstants.instant, subtitle: 'النتيجة', icon: Icons.check,),
                  InfoCard(title: "15", subtitle: 'دقائق', icon: Icons.timer),
                  InfoCard(title: "12", subtitle: 'أسئلة', icon: Icons.quiz),
                ],
              ),
              const Spacer(),
              CustomButton(
                text: AppConstants.startTest,
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>  QuestionScreen(userId: widget.userId,),
                    ),
                  );
                },
                backgroundColor: AppTheme.primaryColor,
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: AppConstants.viewHistory,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HistoryScreen(userId:widget.userId ,),
                    ),
                  );
                },
                isOutlined: true,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
