import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waay/features/auth/presentation/bloc/auth_cubit.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators/validation.dart';
import '../../../quiz/presentation/pages/welcome_screen.dart';
import '../../presentation/widgets/custom_text_field.dart';
import '../../../quiz/presentation/widgets/custom_button.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/formatters/numeric_formatters.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController nationalIdController = TextEditingController();
  final TextEditingController confirmNationalIdController =
      TextEditingController();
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
    confirmNationalIdController.dispose();
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _authCubit,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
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
                  const SizedBox(height: 12),
                  const Text(
                    AppConstants.createAccount,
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

                  /// National Id Field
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
                  const SizedBox(height: 16),

                  /// Confirm National ID Field
                  CustomTextField(
                    label: AppConstants.confirmNationalId,
                    icon: Icons.lock_outline,
                    isPassword: true,
                    controller: confirmNationalIdController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'برجاء إدخال تأكيد رقم الهوية';
                      }
                      if (value != nationalIdController.text) {
                        return 'رقم الهوية غير متطابق';
                      }
                      return null;
                    },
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
                      if (state is SignUpError) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.message!),
                            backgroundColor: AppTheme.primaryColor,
                          ),
                        );
                      } else if (state is SignUpSuccess) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                WelcomeScreen(userId: state.userId),
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is SignUpLoading) {
                        return const CircularProgressIndicator();
                      }
                      return CustomButton(
                        text: AppConstants.createAccount,
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            BlocProvider.of<AuthCubit>(context).signUp(
                              usernameController.text.trim(),
                              nationalIdController.text.trim(),
                              confirmNationalIdController.text.trim(),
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
                        AppConstants.alreadyHaveAccount,
                        style: TextStyle(color: AppTheme.secondaryTextColor),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          AppConstants.login,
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
