import 'dart:convert';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/dao/interface/common_dao.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/create_community.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';

abstract class AddCommunityState extends AppState {

}
class CreateCommunitySuccess extends AddCommunityState {
    String? idCommunity;
    CreateCommunitySuccess(this.idCommunity);
}
class CategoryList extends AddCommunityState {
  List<CategoryStorage> list;
  CategoryList(this.list);
}
class SubCategoryList extends AddCommunityState {
  List<CategoryStorage> list;
  String? firstId;
  SubCategoryList(this.list, this.firstId);
}
class AddCommunityBloc extends Bloc {
  final AddCommunityUseCase _addCommunityUseCase;
  final UploadPhotoUseCase _uploadPhotoUseCase;
  final CommonDao<CategoryStorage> _category;
  AddCommunityBloc(this._addCommunityUseCase, this._uploadPhotoUseCase, this._category, );

  void create(CreateCommunity createCommunity) async {
    streamController.add(Loading());
    final response = await _addCommunityUseCase.execute(createCommunity);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(CreateCommunitySuccess(Community.fromJson(response.data).id));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void uploadPhoto(String filePath, String fileName,String id)  async{
    streamController.add(Loading());
    final response = await _uploadPhotoUseCase.execute(filePath, fileName, id);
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
  getCategories() async {
    var parents = await _category.findAll("0");
    streamController.sink.add(CategoryList(parents));
  }
  getSubCategories(String id) async {
    var children = await _category.findAll(id);
    var firstId = children.first.id;
    streamController.sink.add(SubCategoryList(children,firstId));
  }
}
