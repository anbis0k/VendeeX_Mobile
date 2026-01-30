import 'dart:convert';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/community_list.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';

abstract class UserRequestCommunityState extends AppState {

}

class UserRequestCommunityList extends UserRequestCommunityState {
  CommunityListUsers communityListUsers;
  UserRequestCommunityList(this.communityListUsers);
}
class UserRequestCommunityBloc extends Bloc {
  final UserRequestFromCommunityUseCase _userRequestFromCommunityUseCase;
  final UserApplyCommunityUseCase _userApplyCommunityUseCase;
  final UserDeclineCommunityUseCase _userDeclineCommunityUseCase;
  UserRequestCommunityBloc(this._userRequestFromCommunityUseCase, this._userApplyCommunityUseCase, this._userDeclineCommunityUseCase, );

  void getUsers(String communityId, int page) async {
    streamController.add(Loading());
    final response = await _userRequestFromCommunityUseCase.execute(communityId,page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(UserRequestCommunityList(CommunityListUsers.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void userDecline(ApplyDeclineUser applyDeclineUser) async {
    streamController.add(Loading());
    final response = await _userDeclineCommunityUseCase.execute(applyDeclineUser);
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
  void userApply(ApplyDeclineUser applyDeclineUser) async {
    streamController.add(Loading());
    final response = await _userApplyCommunityUseCase.execute(applyDeclineUser);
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
}
