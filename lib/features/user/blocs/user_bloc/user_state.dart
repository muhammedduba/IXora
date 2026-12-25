part of 'user_bloc.dart';

abstract class UserState {
  final int rebuildNUmber;
  const UserState({this.rebuildNUmber = 0});
}

class UserInitial extends UserState {}

class UserLoading extends UserState {
  UserLoading({int rebuildNUmber = 0}) : super(rebuildNUmber: rebuildNUmber);
}

class UserLoaded extends UserState {
  final UsersModel? usersModel;

  UserLoaded(
      {this.usersModel,
      int rebuildNUmber = 0})
      : super(rebuildNUmber: rebuildNUmber);
}

class UserLoadError extends UserState {
  final BaseError error;

  UserLoadError({required this.error, int rebuildNUmber = 0})
      : super(rebuildNUmber: rebuildNUmber);
}
