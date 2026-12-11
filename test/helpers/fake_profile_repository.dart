import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/profile/domain/profile_repository.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:fpdart/fpdart.dart';

final class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.storedProfile});

  UserProfile? storedProfile;
  AppFailure? readFailure;
  AppFailure? saveFailure;
  AppFailure? clearFailure;
  int readCalls = 0;
  int saveCalls = 0;
  int clearCalls = 0;

  @override
  Future<Either<AppFailure, UserProfile?>> read() async {
    readCalls += 1;
    final failure = readFailure;
    if (failure != null) {
      return Left<AppFailure, UserProfile?>(failure);
    }
    return Right<AppFailure, UserProfile?>(storedProfile);
  }

  @override
  Future<Either<AppFailure, Unit>> save(UserProfile profile) async {
    saveCalls += 1;
    final failure = saveFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    storedProfile = profile;
    return const Right<AppFailure, Unit>(unit);
  }

  @override
  Future<Either<AppFailure, Unit>> clear() async {
    clearCalls += 1;
    final failure = clearFailure;
    if (failure != null) {
      return Left<AppFailure, Unit>(failure);
    }
    storedProfile = null;
    return const Right<AppFailure, Unit>(unit);
  }
}
