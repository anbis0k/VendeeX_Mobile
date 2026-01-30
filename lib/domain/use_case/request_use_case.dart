import 'package:dio/dio.dart';
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/data/dao/interface/common_dao.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';

abstract class MyRequestUseCase {
  Future<AppResult> execute(int page);
}

class MyRequestRequest implements MyRequestUseCase {
  final Repository repository;

  MyRequestRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.myRequest(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class AddRequestUseCase {
  Future<AppResult> execute(CreateRequest createRequest);
}

class AddRequestRequest implements AddRequestUseCase {
  final Repository repository;

  AddRequestRequest(this.repository);

  @override
  Future<AppResult> execute(CreateRequest createRequest) async {
    final response = await repository.createRequest(createRequest);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class UploadImagesUseCase {
  Future<AppResult> execute(List<dynamic> images, String id);
}

class UploadImagesRequest implements UploadImagesUseCase {
  final Repository repository;

  UploadImagesRequest(
    this.repository,
  );

  @override
  Future<AppResult> execute(List<dynamic> images, String id) async {
    FormData map = await formDataImages(images, id);
    final response = await repository.uploadImages(map);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        if (response.codeError == 403 || response.codeError == 401) {}
        return AppResult.failure(response.message, response.codeError);
    }
  }
}

abstract class CategoriesUseCase {
  Future<AppResult> execute();
}

class CategoriesRequest implements CategoriesUseCase {
  final Repository repository;
  final CommonDao<CategoryStorage> _category;

  CategoriesRequest(
    this.repository,
    this._category,
  );

  void saveCategory(List<Category> categoriesList) async {
    List<CategoryStorage> categoriesStorageList = [];
    for (Category category in categoriesList) {
      categoriesStorageList.add(CategoryStorage(
          id: category.id,
          img: category.img,
          name: category.name,
          idParent: "0"));
      for (Children children in category.children!) {
        categoriesStorageList.add(CategoryStorage(
            id: children.id,
            img: children.img,
            name: children.name,
            idParent: category.id));
      }
    }
    await _category.addAll(categoriesStorageList);
  }

  @override
  Future<AppResult> execute() async {
    final response = await repository.categories();
    switch (response.status) {
      case Status.SUCCESS:
        List<Category> categoriesList = (response.data as List)
            .map((data) => Category.fromJson(data))
            .toList();
        saveCategory(categoriesList);
        return AppResult.success(response.data);

      default:
        if (response.codeError == 403 || response.codeError == 401) {}
        return AppResult.failure(response.message, response.codeError);
    }
  }
}

abstract class DeleteRequestUseCase {
  Future<AppResult> execute(String id);
}

class DeleteRequest implements DeleteRequestUseCase {
  final Repository repository;

  DeleteRequest(
    this.repository,
  );

  @override
  Future<AppResult> execute(String id) async {
    final response = await repository.deleteRequest(id);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        if (response.codeError == 403 || response.codeError == 401) {}
        return AppResult.failure(response.message, response.codeError);
    }
  }
}

abstract class RenewRequestUseCase {
  Future<AppResult> execute(RenewRequest renewRequest);
}

class RenewRequestRequest implements RenewRequestUseCase {
  final Repository repository;

  RenewRequestRequest(
    this.repository,
  );

  @override
  Future<AppResult> execute(RenewRequest renewRequest) async {
    final response = await repository.renewRequest(renewRequest);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        if (response.codeError == 403 || response.codeError == 401) {}
        return AppResult.failure(response.message, response.codeError);
    }
  }
}

abstract class ExpiredRequestUseCase {
  Future<AppResult> execute(int page);
}

class ExpiredRequestRequest implements ExpiredRequestUseCase {
  final Repository repository;

  ExpiredRequestRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.expiredRequest(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class BoughtRequestUseCase {
  Future<AppResult> execute(int page);
}

class BoughtRequestRequest implements BoughtRequestUseCase {
  final Repository repository;

  BoughtRequestRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.boughtRequest(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class EditRequestUseCase {
  Future<AppResult> execute(EditRequest editRequest);
}

class EditRequestRequest implements EditRequestUseCase {
  final Repository repository;

  EditRequestRequest(this.repository);

  @override
  Future<AppResult> execute(EditRequest editRequest) async {
    final response = await repository.editRequest(editRequest);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class AllRequestUseCase {
  Future<AppResult> execute(int page);
}

class AllRequestRequest implements AllRequestUseCase {
  final Repository repository;

  AllRequestRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.allRequestRequest(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class FilterRequestUseCase {
  Future<AppResult> execute(RequestSearchModel requestSearchModel);
}

class FilterRequestRequest implements FilterRequestUseCase {
  final Repository repository;

  FilterRequestRequest(this.repository);

  @override
  Future<AppResult> execute(RequestSearchModel requestSearchModel) async {
    final response = await repository.searchRequestRequest(requestSearchModel);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class FilterRequestInCommunityUseCase {
  Future<AppResult> execute(RequestSearchModel requestSearchModel);
}

class FilterRequestInCommunityRequest
    implements FilterRequestInCommunityUseCase {
  final Repository repository;

  FilterRequestInCommunityRequest(this.repository);

  @override
  Future<AppResult> execute(RequestSearchModel requestSearchModel) async {
    final response =
        await repository.searchRequestInCommunity(requestSearchModel);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class CommunityRequestUseCase {
  Future<AppResult> execute(String communityId, int page);
}

class CommunityRequestRequest implements CommunityRequestUseCase {
  final Repository repository;

  CommunityRequestRequest(this.repository);

  @override
  Future<AppResult> execute(String communityId, int page) async {
    final response = await repository.communityRequests(communityId, page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message);
    }
  }
}

abstract class UserInfoRequestUseCase {
  Future<AppResult> execute(String id);
}

class UserInfoRequest implements UserInfoRequestUseCase {
  final Repository repository;

  UserInfoRequest(this.repository);

  @override
  Future<AppResult> execute(String id) async {
    final response = await repository.getUserInfo(id);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message, response.codeError);
    }
  }
}

abstract class UsersRequestUseCase {
  Future<AppResult> execute(String communityId, String userId, int page);
}

class UsersRequestRequest implements UsersRequestUseCase {
  final Repository repository;

  UsersRequestRequest(this.repository);

  @override
  Future<AppResult> execute(String communityId, String userId, int page) async {
    final response =
        await repository.usersRequestFromCommunity(communityId, userId, page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message, response.codeError);
    }
  }
}

abstract class DetailRequestUseCase {
  Future<AppResult> execute(String requestId);
}

class DetailRequestRequest implements DetailRequestUseCase {
  final Repository repository;

  DetailRequestRequest(this.repository);

  @override
  Future<AppResult> execute(String requestId) async {
    final response = await repository.detailRequest(requestId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);

      default:
        return AppResult.failure(response.message, response.codeError);
    }
  }
}
