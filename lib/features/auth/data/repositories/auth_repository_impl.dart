import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/auth/data/datasources/supabase_auth_data_source.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  /// `null` when the app started without the Supabase dart-defines;
  /// every call then reports [NotConfiguredFailure] and the guard
  /// shows the setup screen.
  final SupabaseAuthDataSource? _dataSource;

  @override
  Stream<void> get sessionEnded =>
      _dataSource?.sessionEnded ?? const Stream<void>.empty();

  @override
  Future<Either<Failure, AdminProfile?>> currentProfile() async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      return Right(await dataSource.currentProfile());
    } catch (error) {
      return Left(_mapError(error));
    }
  }

  @override
  Future<Either<Failure, AdminProfile>> signIn({
    required String email,
    required String password,
  }) async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      return Right(await dataSource.signIn(email: email, password: password));
    } catch (error) {
      return Left(_mapError(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      await dataSource.signOut();
      return const Right(unit);
    } catch (error) {
      return Left(_mapError(error));
    }
  }

  Failure _mapError(Object error) {
    if (error is AuthRetryableFetchException) {
      return const NetworkFailure();
    }
    if (error is AuthException) {
      final text = '${error.code ?? ''} ${error.message}'.toLowerCase();
      if (text.contains('invalid') && text.contains('credential')) {
        return const InvalidCredentialsFailure();
      }
      if (error.statusCode == '400') {
        return const InvalidCredentialsFailure();
      }
      return UnexpectedFailure(error.message);
    }
    final text = error.toString().toLowerCase();
    if (text.contains('socket') ||
        text.contains('failed host lookup') ||
        text.contains('connection') ||
        text.contains('clientexception')) {
      return const NetworkFailure();
    }
    return UnexpectedFailure(error.toString());
  }
}
