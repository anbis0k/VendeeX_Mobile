

import 'dart:io';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/dao/interface/common_dao.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/request_use_case.dart';

abstract class AddRequestState extends AppState {}

class CreateRequestSuccess extends AddRequestState {
  RequestItem requestItem;
  CreateRequestSuccess(this.requestItem,);
}
class CategoryFromId extends AddRequestState {
  CategoryStorage? categoryStorage;
  CategoryFromId(this.categoryStorage);
}
class CommunityShotList extends AddRequestState {
  List<CommunityShot> list;
  CommunityShotList(this.list);
}
class CategoryList extends AddRequestState {
  List<CategoryStorage> list;
  CategoryList(this.list);
}
class SubCategoryList extends AddRequestState {
  List<CategoryStorage> list;
  String? firstId;
  SubCategoryList(this.list, this.firstId);
}
class Profile extends AddRequestState {
  UserProfile userProfile;

  Profile(this.userProfile);
}

class AddRequestBloc extends Bloc {
  final AddRequestUseCase _addRequestUseCase;
  final UploadImagesUseCase _uploadImagesUseCase;
  final CommonDao<CategoryStorage> _category;
  final MyActiveCommunityUseCase _activeCommunityUseCase;
  final GetSavesProfileUseCase _getSavesProfileUseCase;
  AddRequestBloc(this._addRequestUseCase, this._uploadImagesUseCase,  this._category, this._activeCommunityUseCase, this._getSavesProfileUseCase);

  void create(CreateRequest createRequest) async {
    streamController.add(Loading());
    final response = await _addRequestUseCase.execute(createRequest);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(CreateRequestSuccess(RequestItem.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void uploadImages(List<dynamic> images, String id)  async{
    streamController.add(Loading());
    final response = await _uploadImagesUseCase.execute(images,id);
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
  void getCommunity()  async{
    streamController.add(Loading());
    final response = await _activeCommunityUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        List<CommunityShot> communityList = (response.data as List)
            .map((data) => CommunityShot.fromJson(data))
            .toList();
        streamController.sink.add(CommunityShotList(communityList));

        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  getCategoriesFromId(String id) async {
    var category = await _category.find(id);
    streamController.sink.add(CategoryFromId(category));
  }
  getCategories() async {
    var parents = await _category.findAll("0");
    streamController.sink.add(CategoryList(parents));
  }
  getSubCategories(String id) async {
    var children = await _category.findAll(id);
    var firstId = children.first.id;
    streamController.sink.add(SubCategoryList(children,firstId));
  }
  void getProfile() {
    UserProfile? profile = _getSavesProfileUseCase.execute();
    if (profile != null)
      streamController.sink
          .add(Profile(profile));
  }
}
