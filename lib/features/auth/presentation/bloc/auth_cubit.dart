import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waay/features/quiz/data/repositories/quiz_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());
  QuizRepository quizRepository = QuizRepository();


  void logIn(String username, String nationalId) async {
    final prefs = await SharedPreferences.getInstance();


    emit(LogInLoading());
    try {
      if(username.isEmpty && nationalId.isEmpty) {
        emit(LogInError(message: "جميع الحقول مطلوبة"));
        return;
      }
      if(username.isEmpty) {
        emit(LogInError(message: "اسم المستخدم مطلوب"));
        return;
      }
      if(nationalId.isEmpty) {
        emit(LogInError(message: "الرقم القومي مطلوب"));
        return;
      }
      final user= await quizRepository.getUserByNationalId(nationalId);
      if(user==null) {
        emit(LogInError(message: "المستخدم غير موجود"));
        return;
      } else if(user['username'] != username) {
        emit(LogInError(message: "اسم المستخدم غير صحيح"));
         return;
      }
      await prefs.setBool('isLoggedIn', true);
      await prefs.setInt('userId', user['id']);
      emit(LogInSuccess(userId: user['id']));
      }
      catch (e) {
      emit(LogInError(message: "حدث خطأ ما"));
    }
  }


  void signUp(String username, String nationalId, String confirmNationalId) async {

    final prefs = await SharedPreferences.getInstance();
    emit(SignUpLoading());
    try {
      if(username.isEmpty && nationalId.isEmpty && confirmNationalId.isEmpty) {
        emit(SignUpError(message: "جميع الحقول مطلوبة"));
        return;
      }
      if(username.isEmpty) {
        emit(SignUpError(message: "اسم المستخدم مطلوب"));
        return;
      }
      if(nationalId.isEmpty) {
        emit(SignUpError(message: "الرقم القومي مطلوب"));
        return;
      }
      if(confirmNationalId.isEmpty) {
        emit(SignUpError(message: "تأكيد الرقم القومي مطلوب"));
        return;
      }
      if(nationalId != confirmNationalId){
        emit(SignUpError(message: "رقم الهوية غير متطابق"));
        return;
      }
      final user = await quizRepository.getUserByNationalId(nationalId);
      if(user != null){
        emit(SignUpError(message: "الرقم القومي مستخدم من قبل"));
        return;
      }
      final newUserId = await quizRepository.addUser(username, nationalId);
      await prefs.setBool('isLoggedIn', true);
      await prefs.setInt('userId', newUserId);
      emit(SignUpSuccess(userId: newUserId));
    } catch (e) {
      emit(SignUpError(message: "حدث خطأ ما"));
    }
  }


}
