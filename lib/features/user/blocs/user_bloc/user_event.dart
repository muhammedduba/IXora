part of 'user_bloc.dart';

abstract class UserEvent {
  const UserEvent();
}

class FetchUsersData extends UserEvent {
  FetchUsersData();
}

class SetUserData extends UserEvent {
  final UserModel? userModel;
  SetUserData({this.userModel});
}

class UpdateUserData extends UserEvent {
  final UserModel? userModel;
  UpdateUserData({this.userModel});
}

class DeleteUserData extends UserEvent {
  final int? userId;
  DeleteUserData({this.userId});
}

class RefreshUserPage extends UserEvent {
  RefreshUserPage();
}
