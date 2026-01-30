import 'dart:convert';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/community_list.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/join_community.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';

abstract class AllCommunityState extends AppState {

}
class Profile extends AllCommunityState {
  UserProfile userProfile;

  Profile(this.userProfile);
}
class CommunityList extends AllCommunityState {

  CommunityListResponse communityListResponse;

  CommunityList(this.communityListResponse);
}
class JoinCommunitySuccess extends AllCommunityState {

}
class LeaveCommunitySuccess extends AllCommunityState {

}
class DeleteCommunitySuccess extends AllCommunityState {

}

class AllCommunityBloc extends Bloc {
  final CommunityAllUseCase _communityAllUseCase;
  final JoinCommunityUseCase _joinCommunityUseCase;
  final LeaveCommunityUseCase _leaveCommunityUseCase;
  final DeleteCommunityUseCase _deleteCommunityUseCase;
  final GetSavesProfileUseCase _getSavesProfileUseCase;
  final GetProfileUseCase _getProfileUseCase;
  AllCommunityBloc(this._communityAllUseCase, this._joinCommunityUseCase, this._leaveCommunityUseCase, this._deleteCommunityUseCase, this._getSavesProfileUseCase, this._getProfileUseCase);

  void getNextListPage(int page,{String search = "", String coordinates = ""}) async {
    streamController.add(Loading());
    final response = await _communityAllUseCase.execute(page,search: search,coordinates: coordinates);
    switch (response.status) {
      case Status.SUCCESS:

        streamController.sink.add(CommunityList(CommunityListResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void joinCommunity(String id) async {
    streamController.add(Loading());
    JoinCommunity joinCommunity = JoinCommunity(id: id);
    final response = await _joinCommunityUseCase.execute(joinCommunity);
    switch (response.status) {
      case Status.SUCCESS:

        streamController.sink.add(JoinCommunitySuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void leaveCommunity(String id) async {
    streamController.add(Loading());
    final response = await _leaveCommunityUseCase.execute(LeaveCommunity(id: id));
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(LeaveCommunitySuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void deleteCommunity(String id) async {
    streamController.add(Loading());
    final response = await _deleteCommunityUseCase.execute(id);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(DeleteCommunitySuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void getProfile()  {
    UserProfile? profile = _getSavesProfileUseCase.execute();
    if (profile != null)
      {streamController.sink
          .add(Profile(profile));}else{
      getProfileRequest();
    }
  }
  void getProfileRequest() async {
    final response = await _getProfileUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        getProfile();
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
}
