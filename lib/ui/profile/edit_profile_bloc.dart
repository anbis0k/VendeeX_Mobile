
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/use_case/edit_profile_use_case.dart';

abstract class EditProfileState extends AppState {}
class Profile extends EditProfileState {

}
class CreateVendor extends EditProfileState {
String url;

  CreateVendor(this.url);
}
class EditProfileBloc extends Bloc {
  final EditProfileUseCase _editProfileUseCase;
final CreateVendorUseCase _createVendorUseCase;

  EditProfileBloc( this._editProfileUseCase, this._createVendorUseCase,);

  void editProfile(EditProfileData editProfileData)  async{
    streamController.add(Loading());
    final response = await _editProfileUseCase.execute(editProfileData);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(Success(response.data));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void createVendor(VendorEditInfo vendorEditInfo)  async{
    streamController.add(Loading());
    final response = await _createVendorUseCase.execute(vendorEditInfo);
    switch (response.status) {
      case Status.SUCCESS:
       streamController.sink.add(CreateVendor(response.data["url"].toString()));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

}
