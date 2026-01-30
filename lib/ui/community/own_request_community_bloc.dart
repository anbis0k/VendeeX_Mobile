import 'dart:convert';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/community_list.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';

abstract class OwnRequestCommunityState extends AppState {

}

class OwnRequestCommunityList extends OwnRequestCommunityState {
  CommunityListResponse communityListResponse;
  OwnRequestCommunityList(this.communityListResponse);
}
class OwnRequestCommunityBloc extends Bloc {
  final OwnRequestCommunityUseCase _ownRequestCommunityUseCase;
  OwnRequestCommunityBloc(this._ownRequestCommunityUseCase, );

  void getNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _ownRequestCommunityUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(OwnRequestCommunityList(CommunityListResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

}
