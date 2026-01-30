
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/report_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/request_use_case.dart';


abstract class HomeState extends AppState {}

class SendReportSuccess extends HomeState {

}
class Profile extends HomeState {
UserProfile userProfile;

  Profile(this.userProfile);
}
class HomeBloc extends Bloc {
  final CategoriesUseCase _categoriesUseCase;
  final GetProfileUseCase _getProfileUseCase;
  final SendReportUseCase _sendReportUseCase;
  final SetFCMTokenUseCase _setFCMTokenUseCase;
  HomeBloc(this._categoriesUseCase, this._getProfileUseCase, this._sendReportUseCase, this._setFCMTokenUseCase);

  void getCategories() async {
    final response = await _categoriesUseCase.execute();
  }
  void getProfile() async {
    final response = await _getProfileUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(Profile(response.data));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void sendReport(Report report) async {
    streamController.add(Loading());
    final response = await _sendReportUseCase.execute(report);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(SendReportSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void setFCMToken(String token) async {
    streamController.add(Loading());
    final response = await _setFCMTokenUseCase.execute(token);
    switch (response.status) {
      case Status.SUCCESS:

        break;
      case Status.FAILURE:

        break;
    }
  }
}
