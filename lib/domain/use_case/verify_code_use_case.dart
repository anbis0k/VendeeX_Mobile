import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/data/mapper/remote_mappers.dart';
import 'package:vendeex_mobile_app/data/response/verify_response.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/domain/use_case/save_tokens_use_case.dart';

abstract class VerifyCodeUseCase {
  Future<AppResult> execute(VerifyCode verifyCode);
}

class VerifyCodeRequest implements VerifyCodeUseCase {
  final Repository repository;
  final SaveAuthTokenUseCase _saveAuthTokenUseCase;
  final SaveAccessTokenUseCase _saveAccessTokenUseCase;
  final SaveRefreshTokenUseCase _saveRefreshTokenUseCase;

  VerifyCodeRequest(this.repository, this._saveAuthTokenUseCase,
      this._saveAccessTokenUseCase, this._saveRefreshTokenUseCase);

  @override
  Future<AppResult> execute(VerifyCode verifyCode) async {
    final response = await repository.verifyCode(verifyCode);
    switch (response.status) {
      case Status.SUCCESS:
        _saveAuthTokenUseCase.execute('Bearer ${verifyCode.token}');
        VerifyResponse verifyResponse = response.data;
        _saveAccessTokenUseCase.execute('Bearer ${verifyResponse.accessToken}');
        _saveRefreshTokenUseCase.execute(verifyResponse.refreshToken!);
        return AppResult.success(mapVerifyResponseToCodes(response.data));

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class VerifyPhoneCodeUseCase {
  Future<AppResult> execute(VerifyCode verifyCode);
}

class VerifyPhoneCodeRequest implements VerifyPhoneCodeUseCase {
  final Repository repository;
  final SaveAccessTokenUseCase _saveAccessTokenUseCase;
  final SaveRefreshTokenUseCase _saveRefreshTokenUseCase;

  VerifyPhoneCodeRequest(this.repository, this._saveAccessTokenUseCase,
      this._saveRefreshTokenUseCase);

  @override
  Future<AppResult> execute(VerifyCode verifyCode) async {
    final response = await repository.verifyPhoneCode(verifyCode);
    switch (response.status) {
      case Status.SUCCESS:
//        VerifyResponse verifyResponse = response.data;
//        _saveAccessTokenUseCase.execute('Bearer ${verifyResponse.accessToken}');
//        _saveRefreshTokenUseCase.execute(verifyResponse.refreshToken);
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class DeleteAccountUseCase {
  Future<AppResult> execute(VerifyCode verifyCode);
}

class DeleteAccountRequest implements DeleteAccountUseCase {
  final Repository repository;

  DeleteAccountRequest(
    this.repository,
  );

  @override
  Future<AppResult> execute(VerifyCode verifyCode) async {
    final response = await repository.deleteAccount(verifyCode);
    switch (response.status) {
      case Status.SUCCESS:
//        VerifyResponse verifyResponse = response.data;
//        _saveAccessTokenUseCase.execute('Bearer ${verifyResponse.accessToken}');
//        _saveRefreshTokenUseCase.execute(verifyResponse.refreshToken);
        return AppResult.success(mapVerifyResponseToCodes(response.data));

      default:
        return AppResult.failure(response.message);
    }
  }
}
