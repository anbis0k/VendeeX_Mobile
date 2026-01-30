import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/dao/interface/common_dao.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/request_use_case.dart';

abstract class EditRequestState extends AppState {}

class CommunityShotList extends EditRequestState {
  List<CommunityShot> list;

  CommunityShotList(this.list);
}

class EditRequestSuccess extends EditRequestState {}

class CategoryList extends EditRequestState {
  List<CategoryStorage> list;

  CategoryList(this.list);
}

class SubCategoryList extends EditRequestState {
  List<CategoryStorage> list;
  String? firstId;

  SubCategoryList(this.list, this.firstId);
}

class CategoryFromId extends EditRequestState {
  CategoryStorage? categoryStorage;

  CategoryFromId(this.categoryStorage);
}

class EditRequestBloc extends Bloc {
  final AddRequestUseCase _addRequestUseCase;
  final UploadImagesUseCase _uploadImagesUseCase;
  final CommonDao<CategoryStorage> _category;
  final EditRequestUseCase _editRequestUseCase;
  final MyActiveCommunityUseCase _activeCommunityUseCase;

  EditRequestBloc(
    this._addRequestUseCase,
    this._uploadImagesUseCase,
    this._category,
    this._editRequestUseCase,
    this._activeCommunityUseCase,
  );

  void uploadImages(List<dynamic> images, String id) async {
    streamController.add(Loading());
    final response = await _uploadImagesUseCase.execute(images, id);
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
    streamController.sink.add(SubCategoryList(children, firstId));
  }

  void getCommunity() async {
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

  void editRequest(EditRequest editRequest) async {
    streamController.add(Loading());
    final response = await _editRequestUseCase.execute(editRequest);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(EditRequestSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
}
