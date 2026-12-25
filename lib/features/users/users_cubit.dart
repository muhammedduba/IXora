import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_client.dart';
import '../../core/api/ixora_api.dart';
import '../../core/models/models.dart';

class UsersState {
  const UsersState({this.loading = true, this.users = const [], this.error, this.offline = false, this.query = '', this.busyId});
  final bool loading;
  final List<UserModel> users;
  final String? error;
  final bool offline;
  final String query;
  final int? busyId;

  List<UserModel> get visible => users.where((u) => u.matches(query)).toList();

  UsersState copyWith({bool? loading, List<UserModel>? users, String? error, bool? offline, String? query, int? busyId, bool clear = false}) =>
      UsersState(
        loading: loading ?? this.loading,
        users: users ?? this.users,
        error: clear ? null : error ?? this.error,
        offline: offline ?? this.offline,
        query: query ?? this.query,
        busyId: clear ? null : busyId ?? this.busyId,
      );
}

class UsersCubit extends Cubit<UsersState> {
  UsersCubit(this._api) : super(const UsersState());
  final IxoraApi _api;

  Future<void> load({bool quiet = false}) async {
    if (!quiet) emit(state.copyWith(loading: true, clear: true));
    try {
      final users = await _api.users();
      emit(state.copyWith(loading: false, users: users, clear: true));
    } on ApiException catch (e) {
      emit(state.copyWith(loading: false, error: e.message, offline: e.offline));
    }
  }

  void search(String q) => emit(state.copyWith(query: q));

  /// Returns an error message, or null when the user was saved.
  Future<String?> save(UserModel u, {required bool isNew}) async {
    try {
      if (isNew) {
        await _api.addUser(u);
      } else {
        await _api.updateUser(u);
      }
      await load(quiet: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> delete(UserModel u) async {
    emit(state.copyWith(busyId: u.id));
    try {
      await _api.deleteUser(u.id);
      await load(quiet: true);
      return null;
    } on ApiException catch (e) {
      emit(state.copyWith(clear: true));
      return e.message;
    }
  }
}
