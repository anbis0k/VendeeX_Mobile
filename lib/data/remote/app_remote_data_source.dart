import 'package:dio/dio.dart';
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/data/mapper/remote_mappers.dart';
import 'package:vendeex_mobile_app/data/remote/remote_data_source.dart';
import 'package:vendeex_mobile_app/data/response/login_response.dart';
import 'package:vendeex_mobile_app/data/response/verify_response.dart';
import 'package:vendeex_mobile_app/data/service/remote_service.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';
import 'package:vendeex_mobile_app/domain/exceptions/app_exceptions.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/create_community.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/domain/model/deals.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/join_community.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/register_user.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';

class AppRemoteDataSource implements RemoteDataSource {
  static final service = serviceLocator<RemoteService>();

  @override
  Future<AppResult> getProfileUser() async {
    try {
      final response = UserProfile.fromJson(await service.getUserProfile());
      return AppResult.success(mapUserProfileResponseToUserProfile(response));
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> signIn(SignIn signIn) async {
    try {
      final response = LoginResponse.fromJson(await service.signIn(signIn));
      return AppResult.success(mapLoginResponseToToken(response));
    } on AppException catch (error) {
      return AppResult.failure(error.message);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> verifyCode(VerifyCode verifyCode) async {
    try {
      final response =
          VerifyResponse.fromJson(await service.verifyCode(verifyCode));
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> register(RegisterUser registerUser) async {
    try {
      final response = await service.register(registerUser);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> verifyPhoneActivation() async {
    try {
      final response =
          LoginResponse.fromJson(await service.verifyPhoneActivation());
      return AppResult.success(mapLoginResponseToToken(response));
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> verifyPhoneCode(VerifyCode verifyCode) async {
    try {
      final response =
      await service.verifyPhoneCode(verifyCode);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> editProfileData(EditProfileData editProfileData) async {
    try {
      final response =
          UserProfile.fromJson(await service.editProfileData(editProfileData));
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> changePassword(ChangePassword changePassword) async {
    try {
      final response =
          VerifyResponse.fromJson(await service.changePassword(changePassword));
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> changeEmail(ChangeEmail changeEmail) async {
    try {
      final response =
          VerifyResponse.fromJson(await service.changeEmail(changeEmail));
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> changePhone(ChangePhone changePhone) async {
    try {
      final response =
          VerifyResponse.fromJson(await service.changePhone(changePhone));
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> deleteAccount(VerifyCode verifyCode) async {
    try {
      final response =
          VerifyResponse.fromJson(await service.deleteAccount(verifyCode));
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> uploadAvatar(FormData  body) async {
    try {
      final response = await service.uploadAvatar(body);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> countriesList() async {
    try {
      final response = await service.countriesList();
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> communityAll(int page,{String search = "", String coordinates = ""}) async {
    try {
      final response = await service.communityAll(page,search: search,coordinates: coordinates);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> joinCommunity(JoinCommunity joinCommunity) async {
    try {
      final response = await service.joinCommunity(joinCommunity);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> communityMy(int page) async {
    try {
      final response = await service.communityMy(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> qwnRequestCommunity(int page) async {
    try {
      final response = await service.qwnRequestCommunity(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> createCommunity(CreateCommunity createCommunity) async {
    try {
      final response = await service.createCommunity(createCommunity);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> deleteCommunity(String id) async {
    try {
      final response = await service.deleteCommunity(id);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> leaveCommunity(LeaveCommunity leaveCommunity) async {
    try {
      final response = await service.leaveCommunity(leaveCommunity);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> myRequest(int page) async {
    try {
      final response = await service.myRequest(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> createRequest(CreateRequest createRequest) async {
    try {
      final response = await service.createRequest(createRequest);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> uploadImages(FormData body) async {
    try {
      final response = await service.uploadImages(body);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> categories() async {
    try {
      final response = await service.categories();
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> deleteRequest(String id) async {
    try {
      final response = await service.deleteRequest(id);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> renewRequest(RenewRequest renewRequest) async {
    try {
      final response = await service.renewRequest(renewRequest);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> expiredRequest(int page) async {
    try {
      final response = await service.expiredRequest(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> editRequest(EditRequest editRequest)  async {
    try {
      final response = await service.editRequest(editRequest);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> allRequestRequest(int page) async {
    try {
      final response = await service.allRequestRequest(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> userRequestFromCommunity(String communityId, int page) async {
    try {
      final response = await service.userRequestFromCommunity(communityId, page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> joinApplyCommunity(ApplyDeclineUser applyDeclineUser) async {
    try {
      final response = await service.joinApplyCommunity(applyDeclineUser);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> joinDeclineCommunity(ApplyDeclineUser applyDeclineUser) async {
    try {
      final response = await service.joinDeclineCommunity(applyDeclineUser);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> communityRequests(String communityId, int page) async {
    try {
      final response = await service.communityRequests(communityId, page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> myActiveCommunity() async {
    try {
      final response = await service.myActiveCommunity();
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> createOffer(CreateOffer createOffer) async {
    try {
      final response = await service.createOffer(createOffer);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> myOffers(int page) async {
    try {
      final response = await service.myOffers(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> myExpiredRejected(int page) async {
    try {
      final response = await service.myExpiredRejected(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> deleteOffer(String id) async {
    try {
      final response = await service.deleteOffer(id);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> uploadOfferImages(FormData body) async {
    try {
      final response = await service.uploadOfferImages(body);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> requestsOffers(String requestId) async {
    try {
      final response = await service.requestsOffers(requestId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> offerAccept(ActionOnOffers actionOnOffers) async {
    try {
      final response = await service.offerAccept(actionOnOffers);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }
  @override
  Future<AppResult> offerReject(ActionOnOffers actionOnOffers) async {
    try {
      final response = await service.offerReject(actionOnOffers);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> uploadPhotoCommunity(FormData body) async {
    try {
      final response = await service.uploadPhotoCommunity(body);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> getUserInfo(String id) async {
    try {
      final response = UserProfile.fromJson(await service.getUserInfo(id));
      return AppResult.success(mapUserProfileResponseToUserProfile(response));
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> editOffer(EditOffer editOffer) async {
    try {
      final response = await service.editOffer(editOffer);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> holdOffer(String offerId) async {
    try {
      final response = await service.holdOffer(offerId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> offerRejectNewPrice(String offerId, num newPrice, bool isPickup) async {
    try {
      final response = await service.offerRejectNewPrice(offerId, newPrice, isPickup);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> offerMakeDeal(ActionOnOffers actionOnOffers) async {
    try {
      final response = await service.offerMakeDeal(actionOnOffers);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> newDeals(int page) async {
    try {
      final response = await service.newDeals(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> payDeals(DealPay dealPay) async {
    try {
      final response = await service.payDeals(dealPay);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> abortDeals(String dealId) async {
    try {
      final response = await service.abortDeals(dealId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> claimDeals(String dealId, String description)async {
    try {
      final response = await service.claimDeals(dealId, description);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> inUseDeals(String dealId) async {
    try {
      final response = await service.inUseDeals(dealId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> makeDeals(String dealId) async {
    try {
      final response = await service.makeDeals(dealId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> pickUpDeals(String dealId) async {
    try {
      final response = await service.pickUpDeals(dealId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> pickUpRentDeals(String dealId) async {
    try {
      final response = await service.pickUpRentDeals(dealId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> startDeliverDeals(String dealId) async {
    try {
      final response = await service.startDeliverDeals(dealId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> disputeDeals(int page) async {
    try {
      final response = await service.disputeDeals(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> myClaimDeals(int page) async {
    try {
      final response = await service.myClaimDeals(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> pastDeals(int page) async {
    try {
      final response = await service.pastDeals(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> feedbackDeals(FeedBackDeal feedBackDeal) async {
    try {
      final response = await service.feedbackDeals(feedBackDeal);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> communitiesCount() async {
    try {
      final response = await service.communitiesCount();
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> membersCommunity(String communityId, int page) async {
    try {
      final response = await service.membersCommunity(communityId, page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> usersRequestFromCommunity(String communityId, String userId, int page) async {
    try {
      final response = await service.usersRequestFromCommunity(communityId, userId, page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> changeInfoContact(ChangeInfoContact changeInfoContact) async {
    try {
      final response =
      UserProfile.fromJson(await service.changeInfoContact(changeInfoContact));
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> createVendor(VendorEditInfo vendorEditInfo) async {
    try {
      final response = await service.createVendor(vendorEditInfo);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> stripeLink() async {
    try {
      final response = await service.stripeLink();
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> deliveryPrice(OfferBoxItem offerBoxItem) async {
    try {
      final response = await service.deliveryPrice(offerBoxItem);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> closeDeals(String dealId)async {
    try {
      final response = await service.closeDeals(dealId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> boughtRequest(int page)  async{
    try {
      final response = await service.boughtRequest(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> myOfferSold(int page)  async{
    try {
      final response = await service.myOfferSold(page);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> forgotPassword(String email) async{
    try {
      final response = await service.forgotPassword(email);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> detailOffer(String offerId) async{
    try {
      final response = await service.detailOffer(offerId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }
  @override
  Future<AppResult> detailRequest(String requestId) async{
    try {
      final response = await service.detailRequest(requestId);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> searchRequestRequest(RequestSearchModel requestSearchModel) async {
    try {
      final response = await service.searchRequestRequest(requestSearchModel);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> provideInfoDeals(String dealId, String description) async {
    try {
      final response = await service.provideInfoDeals(dealId, description);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> searchRequestInCommunity(RequestSearchModel requestSearchModel) async {
    try {
      final response = await service.searchRequestInCommunity(requestSearchModel);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> changeMyPassword(ChangeMyPassword changePassword) async {
    try {
      final response = await service.changeMyPassword(changePassword);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> sendReport(Report report) async {
    try {
      final response = await service.sendReport(report);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }

  @override
  Future<AppResult> setFCMToken(String token) async {
    try {
      final response = await service.setFCMToken(token);
      return AppResult.success(response);
    } on AppException catch (error) {
      return AppResult.failure(error.message, error.codeError);
    } catch (e) {
      return AppResult.failure();
    }
  }
//  @override
//  Future<AppResult> sendDeviceID(ActivationPhone activationPhone) async {
//    try {
//      final response =
//          PhoneResponse.fromJson(await service.sendDeviceID(activationPhone));
//      return AppResult.success(
//          mapPhoneResponseToMessageId(response, activationPhone));
//    } on AppException catch (error) {
//      return AppResult.failure(error.message);
//    } catch (e) {
//      return AppResult.failure();
//    }

}
