import 'dart:io';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/offers_response.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/use_case/offers_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';

abstract class CreateOfferState extends AppState {}

class CreateOfferSuccess extends CreateOfferState {
  CreateOfferResponse createOfferResponse;

  CreateOfferSuccess(
    this.createOfferResponse,
  );
}
class Profile extends CreateOfferState {
  UserProfile userProfile;

  Profile(this.userProfile);
}
class EditOfferSuccess extends CreateOfferState {}

class DeliveryPriceSuccess extends CreateOfferState {
  String deliveryPrice;
  DeliveryPriceSuccess(this.deliveryPrice);
}

class CreateOfferBloc extends Bloc {
  final CreateOfferUseCase _createOfferUseCase;
  final UploadOfferImagesUseCase _uploadImagesUseCase;
  final OfferEditUseCase _offerEditUseCase;
  final DeliveryPriceUseCase _deliveryPriceUseCase;
  final GetSavesProfileUseCase _getSavesProfileUseCase;

  CreateOfferBloc(
    this._createOfferUseCase,
    this._uploadImagesUseCase,
    this._offerEditUseCase,
    this._deliveryPriceUseCase, this._getSavesProfileUseCase,
  );

  void create(CreateOffer createOffer) async {
    streamController.add(Loading());
    final response = await _createOfferUseCase.execute(createOffer);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(
            CreateOfferSuccess(CreateOfferResponse.fromJson(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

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

  void edit(EditOffer editOffer) async {
    streamController.add(Loading());
    final response = await _offerEditUseCase.execute(editOffer);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(EditOfferSuccess());
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }

  void getDeliveryPrice(OfferBoxItem offerBoxItem) async {
    streamController.add(Loading());
    final response = await _deliveryPriceUseCase.execute(offerBoxItem);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(DeliveryPriceSuccess(response.data["cost"].toString()));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
  void getProfile() {
    UserProfile? profile = _getSavesProfileUseCase.execute();
    if (profile != null)
      streamController.sink
          .add(Profile(profile));
  }
}
