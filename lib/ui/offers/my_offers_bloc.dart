import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/offers_response.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/use_case/offers_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/request_use_case.dart';

abstract class MyOffersState extends AppState {}

class MyOffersList extends MyOffersState {
  OffersResponse offersResponse;

  MyOffersList(this.offersResponse);
}

class SuccessAcceptOffer extends MyOffersState {}

class SuccessRejectOffer extends MyOffersState {}

class SuccessMakeDealOffer extends MyOffersState {}

class SuccessHoldOffer extends MyOffersState {}

class SuccessNewPriceOffer extends MyOffersState {}

class SuccessDelete extends MyOffersState {}

class VendorInfo extends MyOffersState {
  UserProfile userProfile;

  VendorInfo(this.userProfile);
}

class Profile extends MyOffersState {
  UserProfile userProfile;

  Profile(this.userProfile);
}

class ExpiredOffersList extends MyOffersState {
  OffersResponse offersResponse;

  ExpiredOffersList(this.offersResponse);
}
class SoldOffersList extends MyOffersState {
  OffersResponse offersResponse;

  SoldOffersList(this.offersResponse);
}
class MyOffersBloc extends Bloc {
  final MyOffersUseCase _myOfferstUseCase;
  final MyExpiredRejectedOffersUseCase _myExpiredRejectedOffersUseCase;
  final DeleteOfferUseCase _deleteOfferUseCase;
  final SoldOffersUseCase _soldOffersUseCase;
  final GetSavesProfileUseCase _getSavesProfileUseCase;
  final OfferRejectUseCase _offerRejectUseCase;
  final OfferAcceptUseCase _offerAcceptUseCase;
  final UserInfoRequestUseCase _infoRequestUseCase;
  final OfferRejectNewPriceUseCase _offerRejectNewPriceUseCase;
  final OfferMakeDealUseCase _offerMakeDealUseCase;
  final OfferHoldUseCase _offerHoldUseCase;

  MyOffersBloc(
    this._myOfferstUseCase,
    this._myExpiredRejectedOffersUseCase,
    this._deleteOfferUseCase,
    this._getSavesProfileUseCase,
    this._offerRejectUseCase,
    this._offerAcceptUseCase,
    this._infoRequestUseCase,
    this._offerRejectNewPriceUseCase,
    this._offerHoldUseCase,
    this._offerMakeDealUseCase,
    this._soldOffersUseCase,
  );

  void getNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _myOfferstUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(MyOffersList(OffersResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void deleteOffer(String id) async {
    streamController.add(Loading());
    final response = await _deleteOfferUseCase.execute(id);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(SuccessDelete());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getExpiredNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _myExpiredRejectedOffersUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(ExpiredOffersList(OffersResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void getSoldNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _soldOffersUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(SoldOffersList(OffersResponse.fromJson(response.data)));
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

  void acceptOffer(ActionOnOffers actionOnOffers) async {
    streamController.add(Loading());
    final response = await _offerAcceptUseCase.execute(actionOnOffers);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(SuccessAcceptOffer());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void rejectOffer(ActionOnOffers actionOnOffers) async {
    streamController.add(Loading());
    final response = await _offerRejectUseCase.execute(actionOnOffers);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(SuccessRejectOffer());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void makeDealOffer(ActionOnOffers actionOnOffers) async {
    streamController.add(Loading());
    final response = await _offerMakeDealUseCase.execute(actionOnOffers);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(SuccessMakeDealOffer());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getVendorInfo(String id) async {
    streamController.add(Loading());
    final response = await _infoRequestUseCase.execute(id);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(VendorInfo(response.data));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void holdOffer(String offerId) async {
    streamController.add(Loading());
    final response = await _offerHoldUseCase.execute(offerId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(SuccessHoldOffer());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void newPriceOffer(String offerId, num newPrice, bool isPickup) async {
    streamController.add(Loading());
    final response =
        await _offerRejectNewPriceUseCase.execute(offerId, newPrice,isPickup);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(SuccessNewPriceOffer());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
}
