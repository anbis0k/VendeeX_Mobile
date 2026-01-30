import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/domain/use_case/edit_profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/verify_code_use_case.dart';

abstract class ConfirmCodeState extends AppState {}

class RequestVerify extends ConfirmCodeState {}

class RequestVerifyPhone extends ConfirmCodeState {}
class ChangePhoneSuccess extends ConfirmCodeState {

}
class ChangePasswordSuccess extends ConfirmCodeState {

}
class ChangeEmailSuccess extends ConfirmCodeState {

}
class ConfirmCodeBloc extends Bloc {
  final VerifyCodeUseCase _verifyCodeUseCase;
  final VerifyPhoneCodeUseCase _verifyPhoneCodeUseCase;
  final ChangePhoneUseCase _changePhoneUseCase;
  final ChangeEmailUseCase _changeEmailUseCase;
  final ChangePasswordUseCase _changePasswordUseCase;
  ConfirmCodeBloc(this._verifyCodeUseCase, this._verifyPhoneCodeUseCase, this._changePhoneUseCase, this._changeEmailUseCase, this._changePasswordUseCase);

  void responseVerify() {
    streamController.sink.add(RequestVerify());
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

  void verifyCodePhone(VerifyCode verifyCode) async {
    streamController.add(Loading());
    final response = await _verifyPhoneCodeUseCase.execute(verifyCode);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(RequestVerifyPhone());
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }

  void changePhone(ChangePhone changePhone) async {
    streamController.add(Loading());
    final response = await _changePhoneUseCase.execute(changePhone);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(ChangePhoneSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void changeEmail(ChangeEmail changeEmail) async {
    streamController.add(Loading());
    final response = await _changeEmailUseCase.execute(changeEmail);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(ChangeEmailSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void changePassword(ChangePassword changePassword) async {
    streamController.add(Loading());

    final response = await _changePasswordUseCase.execute(changePassword);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(ChangePasswordSuccess());
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }
}
