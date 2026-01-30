

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/use_case/edit_profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';

abstract class EditMyContactsState extends AppState {}
class Profile extends EditMyContactsState {
//  UserProfile userProfile;
//
//  Profile(this.userProfile);
}
class ChangePhoneSuccess extends EditMyContactsState {

}
class ChangeInfo extends EditMyContactsState {

}
class ChangeEmailSuccess extends EditMyContactsState {

}
class RequestPhoneVerify extends EditMyContactsState {
  String token;
  String typeChange;
  RequestPhoneVerify(this.token,this.typeChange);
}
class EditMyContactsBloc extends Bloc {
  final ChangePhoneUseCase _changePhoneUseCase;
  final ChangeEmailUseCase _changeEmailUseCase;
  final PhoneVerificationUseCase _phoneVerificationUseCase;
final EditInfoContactUseCase _editInfoContactUseCase;
  EditMyContactsBloc(this._changePhoneUseCase, this._changeEmailUseCase, this._phoneVerificationUseCase, this._editInfoContactUseCase);


  void responseVerifyPhone(String token,String typeChange) {
    streamController.sink.add(RequestPhoneVerify(token,typeChange));
  }
  void phoneVerification(String typeChange) async {
    streamController.add(Loading());
    final response = await _phoneVerificationUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        responseVerifyPhone(response.data,typeChange);
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }
  void changePhone(ChangePhone changePhone)  async{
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
  void changeInfo(ChangeInfoContact changeInfoContact)  async{
    streamController.add(Loading());
    final response = await _editInfoContactUseCase.execute(changeInfoContact);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(ChangeInfo());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void changeEmail(ChangeEmail changeEmail)  async{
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
}
