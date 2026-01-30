import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/login_response.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/domain/use_case/save_tokens_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/sign_in_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/verify_code_use_case.dart';

abstract class SignInState extends AppState {}

class RequestLogin extends SignInState {
  String token;
  RequestLogin(this.token);
}
class RequestIn extends SignInState {}
class RequestVerify extends SignInState {}

class ResetPasswordSuccess extends SignInState {
  final String tfa_token;

  ResetPasswordSuccess(this.tfa_token);
}

class SignInBloc extends Bloc {
  final SignInUseCase _signInUseCase;
  final ForgotPasswordUseCase _forgotPasswordUseCase;
  final VerifyCodeUseCase _verifyCodeUseCase;


  SignInBloc(this._signInUseCase, this._verifyCodeUseCase, this._forgotPasswordUseCase);

  void responseLogin(LoginResponse? loginResponse) {
    if(loginResponse?.tfaToken!=null){
      streamController.sink.add(RequestLogin(loginResponse!.tfaToken!));
    }else if(loginResponse?.accessToken!=null&&loginResponse?.refreshToken!=null){
      streamController.sink.add(RequestIn());
    }

  }

  void responseVerify() {
    streamController.sink.add(RequestVerify());
  }

  void signIn(SignIn signIn) async {
    streamController.add(Loading());
    final response = await _signInUseCase.execute(signIn);
    switch (response.status) {
      case Status.SUCCESS:

        responseLogin(response.data);
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }

  void forgotPassword(String email) async {
    streamController.add(Loading());
    final response = await _forgotPasswordUseCase.execute(email);
    switch (response.status) {
      case Status.SUCCESS:
         streamController.sink.add(ResetPasswordSuccess(response.data["tfa_token"].toString()));
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }

  void verifyCode(VerifyCode verifyCode) async {
    streamController.add(Loading());
    final response = await _verifyCodeUseCase.execute(verifyCode);
    switch (response.status) {
      case Status.SUCCESS:
        responseVerify();
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }
}
