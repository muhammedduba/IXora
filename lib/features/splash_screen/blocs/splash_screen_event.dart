part of 'splash_screen_bloc.dart';

abstract class SplashScreenEvent {
  const SplashScreenEvent();
}

class FetchSplashScreenData extends SplashScreenEvent {

  FetchSplashScreenData();

}