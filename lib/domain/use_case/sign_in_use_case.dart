
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/domain/use_case/save_tokens_use_case.dart';


abstract class SignInUseCase {
  Future<AppResult> execute(SignIn signIn);
}

class SignInRequest implements SignInUseCase {
  final Repository repository;
  final SaveAccessTokenUseCase _saveAccessTokenUseCase;
  final SaveRefreshTokenUseCase _saveRefreshTokenUseCase;
  SignInRequest(this.repository, this._saveAccessTokenUseCase, this._saveRefreshTokenUseCase);

  @override
  Future<AppResult> execute(SignIn signIn) async {
    final response = await repository.signIn(signIn);
    switch (response.status) {
      case Status.SUCCESS:
        if(response.data?.accessToken!=null&&response.data?.refreshToken!=null){
           _saveAccessTokenUseCase.execute('Bearer ${response.data?.accessToken}');
           _saveRefreshTokenUseCase.execute(response.data!.refreshToken!);
        }
        return AppResult.success(response.data);
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class ForgotPasswordUseCase {
  Future<AppResult> execute(String email);
}

class ForgotPasswordRequest implements ForgotPasswordUseCase {
  final Repository repository;

  ForgotPasswordRequest(this.repository);

  @override
  Future<AppResult> execute(String email) async {
    final response = await repository.forgotPassword(email);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}


