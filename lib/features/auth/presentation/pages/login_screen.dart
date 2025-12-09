import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waay/features/auth/presentation/bloc/auth_cubit.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators/validation.dart';
import '../../../quiz/presentation/pages/welcome_screen.dart';
import '../../presentation/widgets/custom_text_field.dart';
import '../../../quiz/presentation/widgets/custom_button.dart';
import 'signup_screen.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/formatters/numeric_formatters.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController nationalIdController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late AuthCubit _authCubit;

  @override
  void initState() {
    super.initState();
    _authCubit = AuthCubit();
  }

  @override
  void dispose() {
    usernameController.dispose();
    nationalIdController.dispose();
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _authCubit,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  // Logo
                  Container(
                    width: 130,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const CircleAvatar(
                      radius: 80,
                      backgroundImage: AssetImage('assets/images/logo.jpg'),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    AppConstants.appNameAuthAr,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 40),

                  /// Username Field
                  CustomTextField(
                    label: AppConstants.username,
                    icon: Icons.person_outline,
                    controller: usernameController,
                    validator: Validator.validateUsername,
                  ),
                  const SizedBox(height: 16),

                  /// National ID Field
                  CustomTextField(
                    label: AppConstants.nationalId,
                    icon: Icons.lock_outline,
                    isPassword: true,
                    controller: nationalIdController,
                    validator: Validator.validateNationalID,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9\u0660-\u0669]'),
                      ),
                      ArabicToEnglishNumberFormatter(),
                    ],
                  ),
                  const SizedBox(height: 32),

                  BlocConsumer<AuthCubit, AuthState>(
                    listener: (context, state) {
                      if (state is LogInSuccess) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                WelcomeScreen(userId: state.userId),
                          ),
                        );
                      } else if (state is LogInError) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.message!),
                            backgroundColor: AppTheme.primaryColor,
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is LogInLoading) {
                        return const CircularProgressIndicator();
                      }
                      return CustomButton(
                        text: AppConstants.login,
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            BlocProvider.of<AuthCubit>(context).logIn(
                              usernameController.text.trim(),
                              nationalIdController.text.trim(),
                            );
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        AppConstants.dontHaveAccount,
                        style: TextStyle(color: AppTheme.secondaryTextColor),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SignUpScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          AppConstants.register,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
