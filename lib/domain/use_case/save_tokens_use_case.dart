

import 'package:vendeex_mobile_app/domain/repository/repository.dart';

abstract class SaveAuthTokenUseCase {
  void execute(String token);
}
abstract class SaveAccessTokenUseCase {
  void execute(String token);
}
abstract class SaveRefreshTokenUseCase {
  void execute(String token);
}

class SaveAuthToken implements SaveAuthTokenUseCase {
  final Repository repository;

  SaveAuthToken(this.repository);

  @override
  void execute(String token) => repository.saveAuthToken(token);
}

class SaveAccessToken implements SaveAccessTokenUseCase {
  final Repository repository;

  SaveAccessToken(this.repository);

  @override
  void execute(String token) => repository.saveAccessToken(token);
}

class SaveRefreshToken implements SaveRefreshTokenUseCase {
  final Repository repository;

  SaveRefreshToken(this.repository);

  @override
  void execute(String token) => repository.saveRefreshToken(token);
}