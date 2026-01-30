import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/dao/interface/common_dao.dart';
import 'package:vendeex_mobile_app/data/response/community_list.dart';
import 'package:vendeex_mobile_app/data/response/requests_response.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/offers_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/request_use_case.dart';

abstract class MyRequestState extends AppState {}

class Profile extends MyRequestState {
  UserProfile userProfile;

  Profile(this.userProfile);
}

class OffersList extends MyRequestState {
  List<OfferItem> list;

  OffersList(this.list);
}

class CategoryList extends MyRequestState {
  List<CategoryStorage> list;

  CategoryList(this.list);
}

class RequestUserInfo extends MyRequestState {
  UserProfile userProfile;

  RequestUserInfo(this.userProfile);
}

class MyRequestList extends MyRequestState {
  PublicRequestResponse publicRequestResponse;

  MyRequestList(this.publicRequestResponse);
}

class EzpiredRequestList extends MyRequestState {
  PublicRequestResponse publicRequestResponse;

  EzpiredRequestList(this.publicRequestResponse);
}

class BoughtRequestList extends MyRequestState {
  PublicRequestResponse publicRequestResponse;

  BoughtRequestList(this.publicRequestResponse);
}

class CategoryNames extends MyRequestState {
  String names;

  CategoryNames(this.names);
}

class AllRequestList extends MyRequestState {
  PublicRequestResponse publicRequestResponse;

  AllRequestList(this.publicRequestResponse);
}

class LeaveCommunitySuccess extends MyRequestState {}

class DeleteCommunitySuccess extends MyRequestState {}

class UserRequestCommunityList extends MyRequestState {
  CommunityListUsers communityListUsers;

  UserRequestCommunityList(this.communityListUsers);
}

class MemberRequestCommunityList extends MyRequestState {
  CommunityListMember communityListMember;

  MemberRequestCommunityList(this.communityListMember);
}

class UserDeclineCommunity extends MyRequestState {}

class UserApplyCommunity extends MyRequestState {}

class UsersRequest extends MyRequestState {
  PublicRequestResponse publicRequestResponse;

  UsersRequest(this.publicRequestResponse);
}

class SubCategoryList extends MyRequestState {
  List<CategoryStorage> list;

  SubCategoryList(this.list);
}

class MyRequestBloc extends Bloc {
  final MyRequestUseCase _myRequestUseCase;
  final DeleteRequestUseCase _deleteRequestUseCase;
  final RenewRequestUseCase _renewRequestUseCase;
  final ExpiredRequestUseCase _expiredRequestUseCase;
  final BoughtRequestUseCase _boughtRequestUseCase;
  final AllRequestUseCase _allRequestUseCase;
  final FilterRequestUseCase _filterRequestUseCase;
  final FilterRequestInCommunityUseCase _filterRequestInCommunityUseCase;
  final CommunityRequestUseCase _communityRequestUseCase;
  final GetSavesProfileUseCase _getSavesProfileUseCase;
  final RequestsOffersUseCase _requestsOffersUseCase;
  final CommonDao<CategoryStorage> _category;
  final UserInfoRequestUseCase _infoRequestUseCase;
  final LeaveCommunityUseCase _leaveCommunityUseCase;
  final DeleteCommunityUseCase _deleteCommunityUseCase;
  final UserRequestFromCommunityUseCase _userRequestFromCommunityUseCase;
  final UserApplyCommunityUseCase _userApplyCommunityUseCase;
  final UserDeclineCommunityUseCase _userDeclineCommunityUseCase;
  final CommunityMembersUseCase _communityMembersUseCase;
  final UsersRequestUseCase _usersRequestUseCase;

  MyRequestBloc(
    this._myRequestUseCase,
    this._deleteRequestUseCase,
    this._renewRequestUseCase,
    this._expiredRequestUseCase,
    this._allRequestUseCase,
    this._communityRequestUseCase,
    this._getSavesProfileUseCase,
    this._requestsOffersUseCase,
    this._category,
    this._infoRequestUseCase,
    this._leaveCommunityUseCase,
    this._deleteCommunityUseCase,
    this._userRequestFromCommunityUseCase,
    this._userApplyCommunityUseCase,
    this._userDeclineCommunityUseCase,
    this._communityMembersUseCase,
    this._usersRequestUseCase,
    this._boughtRequestUseCase,
    this._filterRequestUseCase,
    this._filterRequestInCommunityUseCase,
  );

  void getNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _myRequestUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(MyRequestList(PublicRequestResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void deleteRequest(String id) async {
    streamController.add(Loading());
    final response = await _deleteRequestUseCase.execute(id);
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

  void renewRequest(String id) async {
    streamController.add(Loading());
    final response = await _renewRequestUseCase.execute(RenewRequest(id: id));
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

  void getExpiredNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _expiredRequestUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(
            EzpiredRequestList(PublicRequestResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getBoughtNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _boughtRequestUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(
            BoughtRequestList(PublicRequestResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getAllNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _allRequestUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(AllRequestList(PublicRequestResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getFiltersListPage(RequestSearchModel requestSearchModel) async {
    streamController.add(Loading());
    final response = await _filterRequestUseCase.execute(requestSearchModel);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(AllRequestList(PublicRequestResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getFiltersRequestCommunity(RequestSearchModel requestSearchModel) async {
    streamController.add(Loading());
    final response =
        await _filterRequestInCommunityUseCase.execute(requestSearchModel);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(AllRequestList(PublicRequestResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  getSubCategories(String id) async {
    var children = await _category.findAll(id);
    streamController.sink.add(SubCategoryList(children));
  }

  void getCommunityListRequestPage(String communityId, int page) async {
    streamController.add(Loading());
    final response = await _communityRequestUseCase.execute(communityId, page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(AllRequestList(PublicRequestResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getRequestsOffers(String requestId) async {
    streamController.add(Loading());
    final response = await _requestsOffersUseCase.execute(requestId);
    switch (response.status) {
      case Status.SUCCESS:
        List<OfferItem> list = (response.data as List)
            .map((data) => OfferItem.fromJson(data))
            .toList();
        streamController.sink.add(OffersList(list));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getUserInfo(String id) async {
    streamController.add(Loading());
    final response = await _infoRequestUseCase.execute(id);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(RequestUserInfo(response.data));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getProfile() {
    UserProfile? profile = _getSavesProfileUseCase.execute();
    if (profile != null) streamController.sink.add(Profile(profile));
  }

  getCategoryNames(String idCategory, String idSubCategory) async {
    var idCategoryItem = await _category.find(idCategory);
    var idSubCategoryItem = await _category.find(idSubCategory);
    streamController.sink.add(
        CategoryNames('${idCategoryItem?.name}/${idSubCategoryItem?.name}'));
  }

  void leaveCommunity(String id) async {
    streamController.add(Loading());
    final response =
        await _leaveCommunityUseCase.execute(LeaveCommunity(id: id));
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

  void getUsers(String communityId, int page) async {
    streamController.add(Loading());
    final response =
        await _userRequestFromCommunityUseCase.execute(communityId, page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(UserRequestCommunityList(
            CommunityListUsers.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void userDecline(ApplyDeclineUser applyDeclineUser) async {
    streamController.add(Loading());
    final response =
        await _userDeclineCommunityUseCase.execute(applyDeclineUser);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(UserDeclineCommunity());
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
        streamController.sink.add(UserApplyCommunity());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getMembers(String communityId, int page) async {
    streamController.add(Loading());
    final response = await _communityMembersUseCase.execute(communityId, page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(MemberRequestCommunityList(
            CommunityListMember.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getUsersRequest(String communityId, String userId, int page) async {
    streamController.add(Loading());
    final response =
        await _usersRequestUseCase.execute(communityId, userId, page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(UsersRequest(PublicRequestResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  getCategories() async {
    var parents = await _category.getAll();
    streamController.sink.add(CategoryList(parents));
  }
}
