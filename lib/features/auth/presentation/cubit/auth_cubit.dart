import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:matjary_admin/features/auth/domain/entities/remembered_login.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';
import 'package:matjary_admin/features/demo/data/demo_store.dart';
import 'package:matjary_admin/features/auth/domain/usecases/get_current_profile.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_in.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_out.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._getCurrentProfile,
    required this._signIn,
    required this._signOut,
    required AuthRepository repository,
    DemoSession? demoSession,
  }) : _repository = repository,
       _demoSession = demoSession ?? DemoSession(),
       super(const AuthState()) {
    _sessionSubscription = repository.sessionEnded.listen((_) {
      // A real session ending must never kick a demo visitor out:
      // the demo holds no session to end.
      if (state.status != AuthStatus.unauthenticated &&
          state.status != AuthStatus.demo) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
      }
    });
  }

  final AuthRepository _repository;
  final DemoSession _demoSession;

  bool get isDemo => state.status == AuthStatus.demo;

  final GetCurrentProfile _getCurrentProfile;
  final SignIn _signIn;
  final SignOut _signOut;
  late final StreamSubscription<void> _sessionSubscription;

  /// Restores any persisted session and resolves admin vs non-admin.
  Future<void> checkSession() async {
    final result = await _getCurrentProfile();
    result.fold(
      // A failed restore (offline, expired) lands on the login screen
      // rather than trapping the user on the loader.
      (_) => emit(const AuthState(status: AuthStatus.unauthenticated)),
      (profile) => emit(_stateFor(profile)),
    );
  }

  /// Email + remember-me choice to prefill the login form with.
  Future<RememberedLogin> rememberedLogin() => _repository.rememberedLogin();

  Future<void> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    final result = await _signIn(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          isSubmitting: false,
          failure: failure,
          clearProfile: true,
        ),
      ),
      (profile) => emit(_stateFor(profile)),
    );
  }

  /// Enters the guest demo: sample data only, zero backend calls,
  /// no credentials. Every entry reseeds the sample dataset.
  void enterDemo() {
    _demoSession.enter();
    emit(const AuthState(status: AuthStatus.demo));
  }

  Future<void> signOut() async {
    if (state.status == AuthStatus.demo) {
      _demoSession.exit();
      emit(const AuthState(status: AuthStatus.unauthenticated));
      return;
    }
    await _signOut();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  AuthState _stateFor(AdminProfile? profile) {
    if (profile == null) {
      return const AuthState(status: AuthStatus.unauthenticated);
    }
    return AuthState(
      status: profile.isAdmin ? AuthStatus.admin : AuthStatus.nonAdmin,
      profile: profile,
    );
  }

  @override
  Future<void> close() async {
    await _sessionSubscription.cancel();
    return super.close();
  }
}
