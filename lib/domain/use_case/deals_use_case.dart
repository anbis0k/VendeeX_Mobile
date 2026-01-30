
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/domain/model/deals.dart';


abstract class NewDealsUseCase {
  Future<AppResult> execute(int page);
}

class NewDealsRequest implements NewDealsUseCase {
  final Repository repository;

  NewDealsRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.newDeals(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class PayDealsUseCase {
  Future<AppResult> execute(DealPay dealPay);
}

class PayDealsRequest implements PayDealsUseCase {
  final Repository repository;

  PayDealsRequest(this.repository);

  @override
  Future<AppResult> execute(DealPay dealPay) async {
    final response = await repository.payDeals(dealPay);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class AbortDealsUseCase {
  Future<AppResult> execute(String dealId);
}

class AbortDealsRequest implements AbortDealsUseCase {
  final Repository repository;

  AbortDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId) async {
    final response = await repository.abortDeals(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class CloseDealsUseCase {
  Future<AppResult> execute(String dealId);
}

class CloseDealsRequest implements CloseDealsUseCase {
  final Repository repository;

  CloseDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId) async {
    final response = await repository.closeDeals(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class MakeDealsUseCase {
  Future<AppResult> execute(String dealId);
}

class MakeDealsRequest implements MakeDealsUseCase {
  final Repository repository;

  MakeDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId) async {
    final response = await repository.makeDeals(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class StartDeliverDealsUseCase {
  Future<AppResult> execute(String dealId);
}

class  StartDeliverDealsRequest implements  StartDeliverDealsUseCase {
  final Repository repository;

  StartDeliverDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId) async {
    final response = await repository.startDeliverDeals(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class PickUpDealsUseCase {
  Future<AppResult> execute(String dealId);
}

class PickUpDealsRequest implements PickUpDealsUseCase {
  final Repository repository;

  PickUpDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId) async {
    final response = await repository.pickUpDeals(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class PickUpRentDealsUseCase {
  Future<AppResult> execute(String dealId);
}

class PickUpRentDealsRequest implements PickUpRentDealsUseCase {
  final Repository repository;

  PickUpRentDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId) async {
    final response = await repository.pickUpRentDeals(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class ClaimDealsUseCase {
  Future<AppResult> execute(String dealId, String description);
}

class ClaimDealsRequest implements ClaimDealsUseCase {
  final Repository repository;

  ClaimDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId, String description) async {
    final response = await repository.claimDeals(dealId, description);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class ClaimAnswerDealsUseCase {
  Future<AppResult> execute(String dealId, String description);
}

class ClaimAnswerDealsRequest implements ClaimAnswerDealsUseCase {
  final Repository repository;

  ClaimAnswerDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId, String description) async {
    final response = await repository.provideInfoDeals(dealId, description);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class InUseDealsUseCase {
  Future<AppResult> execute(String dealId);
}

class InUseDealsRequest implements InUseDealsUseCase {
  final Repository repository;

  InUseDealsRequest(this.repository);

  @override
  Future<AppResult> execute(String dealId) async {
    final response = await repository.inUseDeals(dealId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class PastDealsUseCase {
  Future<AppResult> execute(int page);
}

class PastDealsRequest implements PastDealsUseCase {
  final Repository repository;

  PastDealsRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.pastDeals(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class MyClaimDealsUseCase {
  Future<AppResult> execute(int page);
}

class MyClaimDealsRequest implements MyClaimDealsUseCase {
  final Repository repository;

  MyClaimDealsRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.myClaimDeals(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class DisputeDealsUseCase {
  Future<AppResult> execute(int page);
}

class DisputeDealsRequest implements DisputeDealsUseCase {
  final Repository repository;

  DisputeDealsRequest(this.repository);

  @override
  Future<AppResult> execute(int page) async {
    final response = await repository.disputeDeals(page);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class FeedbackDealsUseCase {
  Future<AppResult> execute(FeedBackDeal feedBackDeal);
}

class FeedbackDealsRequest implements FeedbackDealsUseCase {
  final Repository repository;

  FeedbackDealsRequest(this.repository);

  @override
  Future<AppResult> execute(FeedBackDeal feedBackDeal) async {
    final response = await repository.feedbackDeals(feedBackDeal);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
abstract class DetailOfferUseCase {
  Future<AppResult> execute(String offerId);
}

class DetailOfferRequest implements DetailOfferUseCase {
  final Repository repository;
  DetailOfferRequest(this.repository);

  @override
  Future<AppResult> execute(String offerId) async {
    final response = await repository.detailOffer(offerId);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:

        return AppResult.failure(response.message, response.codeError);
    }
  }
}