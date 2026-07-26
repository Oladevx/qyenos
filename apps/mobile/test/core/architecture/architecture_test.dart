// QYENOS — Loop 005 Unit Tests: Core Architecture Base Classes
// Tests: Failure hierarchy, UseCase contract, Either usage, NoParams.
// Run with: flutter test test/core/architecture/architecture_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/core/architecture/use_case.dart';

// ── Test Doubles ──────────────────────────────────────────────

class _GetGreetingParams {
  const _GetGreetingParams({required this.name});
  final String name;
}

class _GetGreetingUseCase extends UseCase<String, _GetGreetingParams> {
  const _GetGreetingUseCase({this.shouldFail = false});
  final bool shouldFail;

  @override
  Future<Either<Failure, String>> execute(_GetGreetingParams params) async {
    if (shouldFail) {
      return const Left(ServerFailure('Remote server unavailable'));
    }
    return Right('Hello, ${params.name}!');
  }
}

class _GetVersionUseCase extends UseCase<String, NoParams> {
  const _GetVersionUseCase();

  @override
  Future<Either<Failure, String>> execute(NoParams params) async {
    return const Right('1.0.0');
  }
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('Failure sealed class', () {
    test('ServerFailure holds message', () {
      const failure = ServerFailure('Server error');
      expect(failure.message, 'Server error');
      expect(failure, isA<Failure>());
      expect(failure, isA<ServerFailure>());
    });

    test('NetworkFailure is distinguishable from ServerFailure', () {
      const network = NetworkFailure('No internet');
      const server = ServerFailure('Server down');
      expect(network, isNot(equals(server)));
      expect(network, isA<NetworkFailure>());
    });

    test('CacheFailure holds message', () {
      const failure = CacheFailure('Cache miss');
      expect(failure.message, 'Cache miss');
    });

    test('ValidationFailure holds message and optional field', () {
      const failure = ValidationFailure('Invalid phone number', field: 'phone');
      expect(failure.message, 'Invalid phone number');
      expect(failure.field, 'phone');
    });

    test('All failure subtypes are Failure', () {
      final failures = <Failure>[
        const ServerFailure('s'),
        const NetworkFailure('n'),
        const CacheFailure('c'),
        const ValidationFailure('v'),
        const PermissionFailure('p'),
        const UnknownFailure('u'),
      ];
      for (final f in failures) {
        expect(f, isA<Failure>());
      }
    });

    test('Failure pattern matching with wildcard for unmatched subtypes', () {
      const Failure failure = NetworkFailure('offline');
      final result = switch (failure) {
        ServerFailure() => 'server',
        NetworkFailure() => 'network',
        CacheFailure() => 'cache',
        ValidationFailure() => 'validation',
        PermissionFailure() => 'permission',
        AuthFailure() => 'auth',
        AgentFailure() => 'agent',
        UnknownFailure() => 'unknown',
        _ => 'other', // covers SessionExpiredFailure, NotFoundFailure, etc.
      };
      expect(result, 'network');
    });
  });

  group('UseCase<Type, Params>', () {
    test('successful use case returns Right', () async {
      const useCase = _GetGreetingUseCase();
      final result = await useCase.execute(
        const _GetGreetingParams(name: 'Emeka'),
      );
      expect(result.isRight(), true);
      expect(result.getOrElse((_) => ''), 'Hello, Emeka!');
    });

    test('failing use case returns Left<Failure>', () async {
      const useCase = _GetGreetingUseCase(shouldFail: true);
      final result = await useCase.execute(
        const _GetGreetingParams(name: 'Emeka'),
      );
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left but got Right'),
      );
    });
  });

  group('UseCase<Type, NoParams>', () {
    test('parameterless use case works with NoParams', () async {
      const useCase = _GetVersionUseCase();
      final result = await useCase.execute(const NoParams());
      expect(result.isRight(), true);
      expect(result.getOrElse((_) => ''), '1.0.0');
    });
  });

  group('Either from fpdart', () {
    test('Right value is accessible', () {
      const either = Right<Failure, int>(42);
      expect(either.isRight(), true);
      expect(either.getOrElse((_) => 0), 42);
    });

    test('Left value is accessible via fold', () {
      const either = Left<Failure, int>(ServerFailure('err'));
      expect(either.isLeft(), true);
      String? message;
      either.fold((f) => message = f.message, (_) {});
      expect(message, 'err');
    });

    test('map transforms Right value', () {
      const either = Right<Failure, int>(10);
      final mapped = either.map((v) => v * 2);
      expect(mapped.getOrElse((_) => 0), 20);
    });

    test('map does not transform Left value', () {
      const either = Left<Failure, int>(NetworkFailure('offline'));
      final mapped = either.map((v) => v * 2);
      expect(mapped.isLeft(), true);
    });
  });

  group('NoParams', () {
    test('NoParams equality', () {
      const a = NoParams();
      const b = NoParams();
      // Both are const — identical references
      expect(identical(a, b), true);
    });
  });
}
