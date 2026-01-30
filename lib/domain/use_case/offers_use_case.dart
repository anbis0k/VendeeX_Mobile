import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:dio/dio.dart';

abstract class CreateOfferUseCase {
  Future<AppResult> execute(CreateOffer createOffer);
}

class CreateOfferRequest implements CreateOfferUseCase {
  final Repository repository;
  CreateOfferRequest(this.repository);

  @override
  Future<AppResult> execute(CreateOffer createOffer) async {
    final response = await repository.createOffer(createOffer);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class MyOffersUseCase {
  Future<AppResult> execute(int page);
}

class MyOffersRequest implements MyOffersUseCase {
  final Repository repository;

  MyOffersRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.myOffers(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class MyExpiredRejectedOffersUseCase {
  Future<AppResult> execute(int page);
}

class MyExpiredRejectedOffersRequest implements MyExpiredRejectedOffersUseCase {
  final Repository repository;

  MyExpiredRejectedOffersRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.myExpiredRejected(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class SoldOffersUseCase {
  Future<AppResult> execute(int page);
}

class SoldOffersRequest implements SoldOffersUseCase {
  final Repository repository;

  SoldOffersRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.myOfferSold(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class DeleteOfferUseCase {
  Future<AppResult> execute(String id);
}
class DeleteOfferRequest implements DeleteOfferUseCase {
  final Repository repository;
  DeleteOfferRequest(this.repository,);

  @override
  Future<AppResult> execute(String id) async {
    final response = await repository.deleteOffer(id);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class UploadOfferImagesUseCase {
  Future<AppResult> execute(List<dynamic>images, String id);
}
class UploadOfferImagesRequest implements UploadOfferImagesUseCase {
  final Repository repository;
  UploadOfferImagesRequest(this.repository,);

  @override
  Future<AppResult> execute(List<dynamic>images, String id) async {
    FormData map = await formDataOfferImages(images,id);
    final response = await repository.uploadOfferImages(map);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class RequestsOffersUseCase {
  Future<AppResult> execute( String requestId);
}
class RequestsOffersRequest implements RequestsOffersUseCase {
  final Repository repository;
  RequestsOffersRequest(this.repository,);

  @override
  Future<AppResult> execute( String requestId) async {
    final response = await repository.requestsOffers(requestId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class OfferAcceptUseCase {
  Future<AppResult> execute(ActionOnOffers actionOnOffers);
}
class OfferAcceptRequest implements OfferAcceptUseCase {
  final Repository repository;
  OfferAcceptRequest(this.repository,);

  @override
  Future<AppResult> execute(ActionOnOffers actionOnOffers) async {
    final response = await repository.offerAccept(actionOnOffers);
    switch (response.status) {
      case Status.SUCCESS:
        print(response.data.toString());
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class OfferRejectUseCase {
  Future<AppResult> execute(ActionOnOffers actionOnOffers);
}
class OfferRejectRequest implements OfferRejectUseCase {
  final Repository repository;
  OfferRejectRequest(this.repository,);

  @override
  Future<AppResult> execute(ActionOnOffers actionOnOffers) async {
    final response = await repository.offerReject(actionOnOffers);
    switch (response.status) {
      case Status.SUCCESS:
        print(response.data.toString());
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class OfferEditUseCase {
  Future<AppResult> execute(EditOffer editOffer);
}
class  OfferEditRequest implements OfferEditUseCase {
  final Repository repository;
  OfferEditRequest(this.repository,);

  @override
  Future<AppResult> execute(EditOffer editOffer) async {
    final response = await repository.editOffer(editOffer);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class OfferHoldUseCase {
  Future<AppResult> execute(String offerId);
}
class  OfferHoldRequest implements OfferHoldUseCase {
  final Repository repository;
  OfferHoldRequest(this.repository,);

  @override
  Future<AppResult> execute(String offerId) async {
    final response = await repository.holdOffer(offerId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class OfferRejectNewPriceUseCase {
  Future<AppResult> execute(String offerId, num newPrice, bool isPickup);
}
class  OfferRejectNewPriceRequest implements OfferRejectNewPriceUseCase {
  final Repository repository;
  OfferRejectNewPriceRequest(this.repository,);

  @override
  Future<AppResult> execute(String offerId, num newPrice, bool isPickup) async {
    final response = await repository.offerRejectNewPrice(offerId, newPrice,isPickup);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class OfferMakeDealUseCase {
  Future<AppResult> execute(ActionOnOffers actionOnOffers);
}
class  OfferMakeDealRequest implements OfferMakeDealUseCase {
  final Repository repository;
  OfferMakeDealRequest(this.repository,);

  @override
  Future<AppResult> execute(ActionOnOffers actionOnOffers) async {
    final response = await repository.offerMakeDeal(actionOnOffers);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}
abstract class DeliveryPriceUseCase {
  Future<AppResult> execute(OfferBoxItem offerBoxItem);
}
class  DeliveryPriceRequest implements DeliveryPriceUseCase {
  final Repository repository;
  DeliveryPriceRequest(this.repository,);

  @override
  Future<AppResult> execute(OfferBoxItem offerBoxItem) async {
    final response = await repository.deliveryPrice(offerBoxItem);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        if(response.codeError == 403 || response.codeError == 401){

        }
        return AppResult.failure(response.message,response.codeError);
    }
  }
}