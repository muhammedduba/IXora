part of 'splash_screen_bloc.dart';

abstract class SplashScreenState {
  const SplashScreenState();
}

class SplashScreenInitial extends SplashScreenState {}

class SplashScreenLoading extends SplashScreenState {}

class SplashScreenLoaded extends SplashScreenState {
  final String? token;

  SplashScreenLoaded({this.token});
}

class SplashScreenLoadError extends SplashScreenState {
  final BaseError error;

  SplashScreenLoadError({required this.error});
}
