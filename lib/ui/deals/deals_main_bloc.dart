import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/deal_detail_response.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/use_case/deals_use_case.dart';
import 'package:vendeex_mobile_app/domain/model/deals.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/request_use_case.dart';

abstract class DealsMainState extends AppState {}

class NewDealsList extends DealsMainState {
  DealDetailResponse newDealsResponse;

  NewDealsList(this.newDealsResponse);
}

class PastDealsList extends DealsMainState {
  DealDetailResponse newDealsResponse;

  PastDealsList(this.newDealsResponse);
}

class MyClaimDealsList extends DealsMainState {
  DealDetailResponse newDealsResponse;

  MyClaimDealsList(this.newDealsResponse);
}

class DisputeDealsList extends DealsMainState {
  DealDetailResponse newDealsResponse;

  DisputeDealsList(this.newDealsResponse);
}

class PayDealSuccess extends DealsMainState {
  String? token;

  PayDealSuccess(this.token);
}
class DetailRequestSuccess extends DealsMainState {
  RequestItem requestItem;

  DetailRequestSuccess(this.requestItem);
}
class DetailOfferSuccess extends DealsMainState {
  OfferItem offerItem;

  DetailOfferSuccess(this.offerItem);
}

class UserInfo extends DealsMainState {
  UserProfile userProfile;

  UserInfo(this.userProfile);
}

class AbortDealsSuccess extends DealsMainState {}

class FeedbackDealsSuccess extends DealsMainState {}

class CloseDealsSuccess extends DealsMainState {}

class MakeDealsSuccess extends DealsMainState {}

class StartDeliverDealsSuccess extends DealsMainState {}

class PickUpDealsSuccess extends DealsMainState {}

class PickUpRentDealsSuccess extends DealsMainState {}

class ClaimDealsSuccess extends DealsMainState {}

class InUseDealsSuccess extends DealsMainState {}
class Profile extends DealsMainState {
  UserProfile userProfile;

  Profile(this.userProfile);
}
class DealsMainBloc extends Bloc {
  final NewDealsUseCase _newDealsUseCase;
  final PayDealsUseCase _payDealsUseCase;
  final AbortDealsUseCase _abortDealsUseCase;
  final CloseDealsUseCase _closeDealsUseCase;
  final MakeDealsUseCase _makeDealsUseCase;
  final StartDeliverDealsUseCase _startDeliverDealsUseCase;
  final PickUpDealsUseCase _pickUpDealsUseCase;
  final PickUpRentDealsUseCase _pickUpRentDealsUseCase;
  final ClaimDealsUseCase _claimDealsUseCase;
  final ClaimAnswerDealsUseCase _claimAnswerDealsUseCase;
  final InUseDealsUseCase _inUseDealsUseCase;
  final PastDealsUseCase _pastDealsUseCase;
  final MyClaimDealsUseCase _myClaimDealsUseCase;
  final DisputeDealsUseCase _disputeDealsUseCase;
  final FeedbackDealsUseCase _feedbackDealsUseCase;
  final DetailOfferUseCase _detailOfferUseCase;
  final DetailRequestUseCase _detailRequestUseCase;
  final UserInfoRequestUseCase _infoRequestUseCase;
  final GetSavesProfileUseCase _getSavesProfileUseCase;

  DealsMainBloc(
      this._newDealsUseCase,
      this._payDealsUseCase,
      this._abortDealsUseCase,
      this._makeDealsUseCase,
      this._startDeliverDealsUseCase,
      this._pickUpDealsUseCase,
      this._pickUpRentDealsUseCase,
      this._claimDealsUseCase,
      this._inUseDealsUseCase,
      this._pastDealsUseCase,
      this._myClaimDealsUseCase,
      this._disputeDealsUseCase,
      this._feedbackDealsUseCase,
      this._closeDealsUseCase,
      this._detailOfferUseCase,
      this._detailRequestUseCase, this._claimAnswerDealsUseCase, this._infoRequestUseCase, this._getSavesProfileUseCase);

  void getProfile() {
    UserProfile? profile = _getSavesProfileUseCase.execute();
    if (profile != null) streamController.sink.add(Profile(profile));
  }

  void getNextListPage(int page) async {
    streamController.add(Loading());
    final response = await _newDealsUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(NewDealsList(DealDetailResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void payDeal(DealPay dealPay) async {
    streamController.add(Loading());
    final response = await _payDealsUseCase.execute(dealPay);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(PayDealSuccess(TokenToStripe.fromJson(response.data).id));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void loading() {
    streamController.add(Loading());
  }

  void hideLoading() {
    streamController.add(Success());
  }

  void makeDeal(String dealId) async {
    streamController.add(Loading());
    final response = await _makeDealsUseCase.execute(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(MakeDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void startDeliverDeal(String dealId) async {
    streamController.add(Loading());
    final response = await _startDeliverDealsUseCase.execute(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(StartDeliverDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void pickUpDeal(String dealId) async {
    streamController.add(Loading());
    final response = await _pickUpDealsUseCase.execute(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(PickUpDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void pickUpRentDeal(String dealId) async {
    streamController.add(Loading());
    final response = await _pickUpRentDealsUseCase.execute(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(PickUpRentDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void inUseDeal(String dealId) async {
    streamController.add(Loading());
    final response = await _inUseDealsUseCase.execute(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(InUseDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void claimDeal(String dealId, String description) async {
    streamController.add(Loading());
    final response = await _claimDealsUseCase.execute(dealId, description);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(ClaimDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void claimAnswerDeal(String dealId, String description) async {
    streamController.add(Loading());
    final response = await _claimAnswerDealsUseCase.execute(dealId, description);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(ClaimDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void abortDeal(String dealId) async {
    streamController.add(Loading());
    final response = await _abortDealsUseCase.execute(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(AbortDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void closeDeal(String dealId) async {
    streamController.add(Loading());
    final response = await _closeDealsUseCase.execute(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(CloseDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getPastDeals(int page) async {
    streamController.add(Loading());
    final response = await _pastDealsUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(PastDealsList(DealDetailResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getMyClaimDeals(int page) async {
    streamController.add(Loading());
    final response = await _myClaimDealsUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(MyClaimDealsList(DealDetailResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getDisputeDeals(int page) async {
    streamController.add(Loading());
    final response = await _disputeDealsUseCase.execute(page);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(DisputeDealsList(DealDetailResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void feedbackDeals(FeedBackDeal feedBackDeal) async {
    streamController.add(Loading());
    final response = await _feedbackDealsUseCase.execute(feedBackDeal);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(FeedbackDealsSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void detailRequest(String requestId) async {
    streamController.add(Loading());
    final response = await _detailRequestUseCase.execute(requestId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(DetailRequestSuccess(RequestItem.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void detailOffer(String offerId) async {
    streamController.add(Loading());
    final response = await _detailOfferUseCase.execute(offerId);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(DetailOfferSuccess(OfferItem.fromJson(response.data)));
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
        streamController.sink.add(UserInfo(response.data));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

}
