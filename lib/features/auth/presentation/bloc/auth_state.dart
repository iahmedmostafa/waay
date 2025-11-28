part of 'auth_cubit.dart';

@immutable
sealed class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {}


final class LogInLoading extends AuthState {}
final class LogInSuccess extends AuthState {
  final int userId;
  LogInSuccess({required this.userId });

}
final class LogInError extends AuthState {
  final String? message;
  LogInError({required this.message});

}

final class SignUpLoading extends AuthState {}
final class SignUpSuccess extends AuthState {
  final int userId;
  SignUpSuccess({required this.userId });
}
final class SignUpError extends AuthState {
  final String? message;
  SignUpError({required this.message});
}
