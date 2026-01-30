import 'dart:convert';

import 'package:dio/src/form_data.dart';
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';


abstract class EditProfileUseCase {
  Future<AppResult> execute(EditProfileData editProfileData);
}

class EditProfileRequest implements EditProfileUseCase {
  final Repository repository;
  EditProfileRequest(this.repository,);

  @override
  Future<AppResult> execute(EditProfileData editProfileData) async {

    final response = await repository.editProfileData(editProfileData);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class EditInfoContactUseCase {
  Future<AppResult> execute(ChangeInfoContact changeInfoContact);
}

class EditInfoContactRequest implements EditInfoContactUseCase {
  final Repository repository;
  EditInfoContactRequest(this.repository,);

  @override
  Future<AppResult> execute(ChangeInfoContact changeInfoContact) async {

    final response = await repository.changeInfoContact(changeInfoContact);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class ChangePasswordUseCase {
  Future<AppResult> execute(ChangePassword changePassword);
}
class ChangePasswordRequest implements ChangePasswordUseCase {
  final Repository repository;
  ChangePasswordRequest(this.repository,  );

  @override
  Future<AppResult> execute(ChangePassword changePassword) async {

    final response = await repository.changePassword(changePassword);
    switch (response.status) {
      case Status.SUCCESS:

        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class ChangeMyPasswordUseCase {
  Future<AppResult> execute(ChangeMyPassword changePassword);
}
class ChangeMyPasswordRequest implements ChangeMyPasswordUseCase {
  final Repository repository;
  ChangeMyPasswordRequest(this.repository,  );

  @override
  Future<AppResult> execute(ChangeMyPassword changePassword) async {

    final response = await repository.changeMyPassword(changePassword);
    switch (response.status) {
      case Status.SUCCESS:

        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class ChangePhoneUseCase {
  Future<AppResult> execute(ChangePhone changePhone);
}
class ChangePhoneRequest implements ChangePhoneUseCase {
  final Repository repository;
  ChangePhoneRequest(this.repository,);

  @override
  Future<AppResult> execute(ChangePhone changePhone) async {

    final response = await repository.changePhone(changePhone);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class ChangeEmailUseCase {
  Future<AppResult> execute(ChangeEmail changeEmail);
}
class ChangeEmailRequest implements ChangeEmailUseCase {
  final Repository repository;
  ChangeEmailRequest(this.repository,);

  @override
  Future<AppResult> execute(ChangeEmail changeEmail) async {

    final response = await repository.changeEmail(changeEmail);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class UploadAvatarUseCase {
  Future<AppResult> execute(String filePath, String fileName);
}
class UploadAvatarRequest implements UploadAvatarUseCase {
  final Repository repository;
  UploadAvatarRequest(this.repository,);

  @override
  Future<AppResult> execute(String filePath, String fileName) async {
     FormData map = await formData(filePath, fileName);
    final response = await repository.uploadAvatar(map);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class CreateVendorUseCase {
  Future<AppResult> execute(VendorEditInfo vendorEditInfo);
}
class CreateVendorRequest implements CreateVendorUseCase {
  final Repository repository;
  CreateVendorRequest(this.repository,);

  @override
  Future<AppResult> execute(VendorEditInfo vendorEditInfo) async {

    final response = await repository.createVendor(vendorEditInfo);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class GetStripeLinkUseCase {
  Future<AppResult> execute();
}
class GetStripeLinkRequest implements GetStripeLinkUseCase {
  final Repository repository;
  GetStripeLinkRequest(this.repository,);

  @override
  Future<AppResult> execute() async {

    final response = await repository.stripeLink();
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}