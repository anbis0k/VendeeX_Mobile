import 'dart:convert';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/community_list.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart'; 
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';

abstract class MyCommunityState extends AppState {

}

class MyCommunityList extends MyCommunityState {
  CommunityListResponse communityListResponse;
  MyCommunityList(this.communityListResponse);
}
class MyCommunityBloc extends Bloc {
  final MyCommunityUseCase _myCommunityUseCase;
  final DeleteCommunityUseCase _deleteCommunityUseCase;
  final LeaveCommunityUseCase _leaveCommunityUseCase;
  MyCommunityBloc(this._myCommunityUseCase, this._deleteCommunityUseCase, this._leaveCommunityUseCase, );

  void getNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _myCommunityUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:    
        streamController.sink.add(MyCommunityList(CommunityListResponse.fromJson(response.data)));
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
        streamController.sink.add(Success(response.data));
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
        streamController.sink.add(Success(response.data));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
}
