import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/use_case/edit_profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';

abstract class ChangePasswordState extends AppState {}

class RequestPhoneVerify extends ChangePasswordState {
  String token;

  RequestPhoneVerify(this.token);
}

class ChangePasswordBloc extends Bloc {
  final ChangePasswordUseCase _changePasswordUseCase;
  final ChangeMyPasswordUseCase _changeMyPasswordUseCase;
  final PhoneVerificationUseCase _phoneVerificationUseCase;

  ChangePasswordBloc(
    this._changePasswordUseCase,
    this._phoneVerificationUseCase,
    this._changeMyPasswordUseCase,
  );

  void responseVerifyPhone(String token) {
    streamController.sink.add(RequestPhoneVerify(token));
  }

  void phoneVerification() async {
    streamController.add(Loading());
    final response = await _phoneVerificationUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        responseVerifyPhone(response.data);
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }

  void changePassword(ChangePassword changePassword) async {
    streamController.add(Loading());

    final response = await _changePasswordUseCase.execute(changePassword);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(Success(response.data));
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }

  void changeMyPassword(ChangeMyPassword changePassword) async {
    streamController.add(Loading());

    final response = await _changeMyPasswordUseCase.execute(changePassword);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(Success(response.data));
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }
}
