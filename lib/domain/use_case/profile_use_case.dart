

import 'dart:convert';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';

abstract class GetProfileUseCase {
  Future<AppResult> execute();
}

class ProfileRequest implements GetProfileUseCase {
  final Repository repository;
  final ClearAuthUseCase clearAuthUseCase;
  final SaveProfileUseCase _saveProfileUseCase;
  ProfileRequest(this.repository, this.clearAuthUseCase, this._saveProfileUseCase);

  @override
  Future<AppResult> execute() async {
    final response = await repository.getUserProfile();
    switch (response.status) {
      case Status.SUCCESS:
        _saveProfileUseCase.execute(response.data);
        return AppResult.success(response.data);

      default:
        if (response.codeError == 403 || response.codeError == 401) {
          clearAuthUseCase.execute();
        }
        return AppResult.failure(response.message, response.codeError);
    }
  }
}

abstract class ClearAuthUseCase {
  void execute();
}

class ClearAuth implements ClearAuthUseCase {
  final Repository repository;

  ClearAuth(this.repository);

  @override
  void execute() => repository.clearAuth();
}

abstract class PhoneVerificationUseCase {
  Future<AppResult> execute();
}

class PhoneVerification implements PhoneVerificationUseCase {
  final Repository repository;
  PhoneVerification(this.repository);

  @override
  Future<AppResult> execute() async {
    final response = await repository.verifyPhoneActivation();
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        if (response.codeError == 403 || response.codeError == 401) {
          //clearAuthUseCase.execute();
        }
        return AppResult.failure(response.message, response.codeError);
    }
  }

}
abstract class SaveProfileUseCase {
  void execute(UserProfile profile);
}

class SaveProfile implements SaveProfileUseCase {
  final Repository repository;

  SaveProfile(this.repository);

  @override
  void execute(UserProfile profile) => repository.saveProfileUser(json.encode(profile.toJson()));
}
abstract class GetSavesProfileUseCase {
  UserProfile? execute();
}

class GetSavesProfile implements GetSavesProfileUseCase {
  final Repository repository;

  GetSavesProfile(this.repository);

  @override
  UserProfile? execute() => repository.getProfileUser().isNotEmpty ? UserProfile.fromJson(json.decode(repository.getProfileUser())):null;
}
abstract class SetFCMTokenUseCase {
  Future<AppResult> execute(String token);
}

class SetFCMTokenRequest implements SetFCMTokenUseCase {
  final Repository repository;
  SetFCMTokenRequest(this.repository);

  @override
  Future<AppResult> execute(String token) async {
    final response = await repository.setFCMToken(token);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}
