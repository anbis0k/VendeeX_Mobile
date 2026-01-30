import 'dart:convert';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';

abstract class CommunityMainState extends AppState {}
class CommunitiesCountResponse extends CommunityMainState{
  CommunitiesCount communitiesCount;
  CommunitiesCountResponse(this.communitiesCount);
}
class CommunityMainBloc extends Bloc {
final CommunitiesCountUseCase _communitiesCountUseCase;

  CommunityMainBloc(this._communitiesCountUseCase);

void communitiesCount() async {
  final response = await _communitiesCountUseCase.execute();
  switch (response.status) {
    case Status.SUCCESS:
      streamController.sink.add(CommunitiesCountResponse(CommunitiesCount.fromJson(response.data)));
      break;
    case Status.FAILURE:
      streamController.sink
          .add(Failure(response.message, response.codeError));
      break;
  }
}


}
