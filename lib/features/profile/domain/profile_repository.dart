import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/features/profile/domain/user_profile.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class ProfileRepository {
  Future<Either<AppFailure, UserProfile?>> read();

  Future<Either<AppFailure, Unit>> save(UserProfile profile);

  Future<Either<AppFailure, Unit>> clear();
}
