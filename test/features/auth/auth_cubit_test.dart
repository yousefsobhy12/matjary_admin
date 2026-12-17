import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';
import 'package:matjary_admin/features/auth/domain/usecases/get_current_profile.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_in.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_out.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_state.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const adminProfile = AdminProfile(
  id: 'admin-1',
  email: 'admin@example.com',
  fullName: 'Store Admin',
  isAdmin: true,
);

const customerProfile = AdminProfile(
  id: 'customer-1',
  email: 'customer@example.com',
  isAdmin: false,
);

void main() {
  late MockAuthRepository repository;
  late StreamController<void> sessionEnded;

  AuthCubit buildCubit() => AuthCubit(
    getCurrentProfile: GetCurrentProfile(repository),
    signIn: SignIn(repository),
    signOut: SignOut(repository),
    repository: repository,
  );

  setUp(() {
    repository = MockAuthRepository();
    sessionEnded = StreamController<void>.broadcast();
    when(() => repository.sessionEnded).thenAnswer((_) => sessionEnded.stream);
  });

  tearDown(() async {
    await sessionEnded.close();
  });

  group('checkSession', () {
    blocTest<AuthCubit, AuthState>(
      'restored admin session resolves to admin',
      setUp: () {
        when(() => repository.currentProfile())
            .thenAnswer((_) async => const Right(adminProfile));
      },
      build: buildCubit,
      act: (cubit) => cubit.checkSession(),
      expect: () => [
        const AuthState(status: AuthStatus.admin, profile: adminProfile),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'restored customer session resolves to nonAdmin',
      setUp: () {
        when(() => repository.currentProfile())
            .thenAnswer((_) async => const Right(customerProfile));
      },
      build: buildCubit,
      act: (cubit) => cubit.checkSession(),
      expect: () => [
        const AuthState(status: AuthStatus.nonAdmin, profile: customerProfile),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'no session resolves to unauthenticated',
      setUp: () {
        when(() => repository.currentProfile())
            .thenAnswer((_) async => const Right(null));
      },
      build: buildCubit,
      act: (cubit) => cubit.checkSession(),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
    );

    blocTest<AuthCubit, AuthState>(
      'failed restore lands on login instead of the loader',
      setUp: () {
        when(() => repository.currentProfile())
            .thenAnswer((_) async => const Left(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.checkSession(),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
    );
  });

  group('signIn', () {
    blocTest<AuthCubit, AuthState>(
      'admin credentials enter the shell state',
      setUp: () {
        when(
          () => repository.signIn(email: 'admin@example.com', password: 'pw'),
        ).thenAnswer((_) async => const Right(adminProfile));
      },
      build: buildCubit,
      act: (cubit) => cubit.signIn(email: 'admin@example.com', password: 'pw'),
      expect: () => [
        const AuthState(status: AuthStatus.checking, isSubmitting: true),
        const AuthState(status: AuthStatus.admin, profile: adminProfile),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'customer credentials resolve to nonAdmin, never admin',
      setUp: () {
        when(
          () =>
              repository.signIn(email: 'customer@example.com', password: 'pw'),
        ).thenAnswer((_) async => const Right(customerProfile));
      },
      build: buildCubit,
      act: (cubit) =>
          cubit.signIn(email: 'customer@example.com', password: 'pw'),
      expect: () => [
        const AuthState(status: AuthStatus.checking, isSubmitting: true),
        const AuthState(status: AuthStatus.nonAdmin, profile: customerProfile),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'wrong credentials stay unauthenticated with a typed failure',
      setUp: () {
        when(
          () => repository.signIn(email: 'admin@example.com', password: 'bad'),
        ).thenAnswer((_) async => const Left(InvalidCredentialsFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.signIn(email: 'admin@example.com', password: 'bad'),
      expect: () => [
        const AuthState(status: AuthStatus.checking, isSubmitting: true),
        const AuthState(
          status: AuthStatus.unauthenticated,
          failure: InvalidCredentialsFailure(),
        ),
      ],
    );
  });

  group('signOut and session end', () {
    blocTest<AuthCubit, AuthState>(
      'signOut returns to unauthenticated',
      setUp: () {
        when(() => repository.signOut())
            .thenAnswer((_) async => const Right(unit));
      },
      build: buildCubit,
      seed: () =>
          const AuthState(status: AuthStatus.admin, profile: adminProfile),
      act: (cubit) => cubit.signOut(),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
    );

    blocTest<AuthCubit, AuthState>(
      'session ending underneath bounces to unauthenticated',
      build: buildCubit,
      seed: () =>
          const AuthState(status: AuthStatus.admin, profile: adminProfile),
      act: (cubit) => sessionEnded.add(null),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
    );
  });
}
