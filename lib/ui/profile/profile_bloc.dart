

import 'dart:collection';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/domain/use_case/countries_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/edit_profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/verify_code_use_case.dart';

abstract class ProfileState extends AppState {}

class RequestProfile extends ProfileState {
  UserProfile userProfile;
  RequestProfile(this.userProfile);
}

class RequestPhoneVerify extends ProfileState {
  String token;
  String type;
  RequestPhoneVerify(this.token,this.type);
}
class Countries extends ProfileState {
  HashMap<String,dynamic> countries;
  Countries(this.countries);
}
class MyAvatar extends ProfileState {
  String url;
  MyAvatar(this.url);
}
class StripeLink extends ProfileState {
  String url;

  StripeLink(this.url);
}
class RequestVerify extends ProfileState {}
class DeleteAccount extends ProfileState {}
class ProfileBloc extends Bloc {
  final GetProfileUseCase _getProfileUseCase;
  final ClearAuthUseCase _clearAuthUseCase;
  final PhoneVerificationUseCase _phoneVerificationUseCase;
  final VerifyPhoneCodeUseCase _verifyPhoneCodeUseCase;
  final DeleteAccountUseCase _deleteAccountUseCase;
  final CountriesUseCase _countriesUseCase;
  final UploadAvatarUseCase _uploadAvatarUseCase;
  final GetStripeLinkUseCase _getStripeLinkUseCase;
  ProfileBloc(this._getProfileUseCase, this._clearAuthUseCase,
      this._phoneVerificationUseCase, this._verifyPhoneCodeUseCase, this._deleteAccountUseCase, this._countriesUseCase, this._uploadAvatarUseCase, this._getStripeLinkUseCase);

  void responseProfile(UserProfile userProfile) {
    streamController.sink.add(RequestProfile(userProfile));
  }

  void responseVerifyPhone(String token,String type) {
    streamController.sink.add(RequestPhoneVerify(token,type));
  }

  void clearUserData() {
    _clearAuthUseCase.execute();
  }

  void phoneVerification({String type = "isPhone"}) async {
    streamController.add(Loading());
    final response = await _phoneVerificationUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        responseVerifyPhone(response.data,type);
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }

  void getProfile() async {
    streamController.add(Loading());
    final response = await _getProfileUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        responseProfile(response.data);
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void responseVerify() {
    streamController.sink.add(RequestVerify());
  }
  void responseDelete() {
    streamController.sink.add(DeleteAccount());
  }
  void verifyCodePhone(VerifyCode verifyCode) async {
    streamController.add(Loading());
    final response = await _verifyPhoneCodeUseCase.execute(verifyCode);
    switch (response.status) {
      case Status.SUCCESS:
        responseVerify();
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }
  void deleteAccount(VerifyCode verifyCode) async {
    streamController.add(Loading());
    final response = await _deleteAccountUseCase.execute(verifyCode);
    switch (response.status) {
      case Status.SUCCESS:
        _clearAuthUseCase.execute();
        responseDelete();
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }
  void countries()  async{
    streamController.add(Loading());
    final response = await _countriesUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(Countries(HashMap.from(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void uploadAvatar(String filePath, String fileName)  async{
    streamController.add(Loading());
    final response = await _uploadAvatarUseCase.execute(filePath, fileName);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(MyAvatar(response.data));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getStripeLink()  async{
    streamController.add(Loading());
    final response = await _getStripeLinkUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(StripeLink(response.data["url"].toString()));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
}
