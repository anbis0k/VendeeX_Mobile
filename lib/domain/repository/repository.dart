import 'package:dio/dio.dart';
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/create_community.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/join_community.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/register_user.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/domain/model/deals.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';

abstract class Repository {
  // Future<AppResult> sendDeviceID(ActivationPhone activationPhone);
  Future<AppResult> getUserProfile();

  void saveAuthToken(String token);

  String? getAuthToken();

  void saveAccessToken(String token);

  String? getAccessToken();

  void saveRefreshToken(String token);

  String? getRefreshToken();

  void saveLanguage(String lang);

  void clearAuth();

  String getLanguage();

  void saveProfileUser(String profile);

  String getProfileUser();

  Future<AppResult> signIn(SignIn signIn);

  Future<AppResult> verifyCode(VerifyCode verifyCode);

  Future<AppResult> register(RegisterUser registerUser);

  Future<AppResult> verifyPhoneActivation();

  Future<AppResult> verifyPhoneCode(VerifyCode verifyCode);

  Future<AppResult> editProfileData(EditProfileData editProfileData);

  Future<AppResult> changePassword(ChangePassword changePassword);

  Future<AppResult> changePhone(ChangePhone changePhone);

  Future<AppResult> changeEmail(ChangeEmail changeEmail);

  Future<AppResult> deleteAccount(VerifyCode verifyCode);

  Future<AppResult> uploadAvatar(FormData body);

  Future<AppResult> uploadPhotoCommunity(FormData body);

  Future<AppResult> countriesList();

  Future<AppResult> communityAll(int page,{String search = "", String coordinates = ""});

  Future<AppResult> myRequest(int page);

  Future<AppResult> myOffers(int page);

  Future<AppResult> communityMy(int page);

  Future<AppResult> joinCommunity(JoinCommunity joinCommunity);

  Future<AppResult> qwnRequestCommunity(int page);

  Future<AppResult> createCommunity(CreateCommunity createCommunity);

  Future<AppResult> createRequest(CreateRequest createRequest);

  Future<AppResult> createOffer(CreateOffer createOffer);

  Future<AppResult> leaveCommunity(LeaveCommunity leaveCommunity);

  Future<AppResult> deleteCommunity(String id);

  Future<AppResult> uploadImages(FormData body);

  Future<AppResult> uploadOfferImages(FormData body);

  Future<AppResult> categories();

  Future<AppResult> deleteRequest(String id);

  Future<AppResult> renewRequest(RenewRequest renewRequest);

  Future<AppResult> expiredRequest(int page);

  Future<AppResult> editRequest(EditRequest editRequest);

  Future<AppResult> allRequestRequest(int page);

  Future<AppResult> userRequestFromCommunity(String communityId, int page);

  Future<AppResult> joinApplyCommunity(ApplyDeclineUser applyDeclineUser);

  Future<AppResult> joinDeclineCommunity(ApplyDeclineUser applyDeclineUser);

  Future<AppResult> communityRequests(String communityId, int page);

  Future<AppResult> myActiveCommunity();

  Future<AppResult> myExpiredRejected(int page);

  Future<AppResult> deleteOffer(String id);

  Future<AppResult> requestsOffers(String requestId);

  Future<AppResult> offerAccept(ActionOnOffers actionOnOffers);

  Future<AppResult> offerReject(ActionOnOffers actionOnOffers);

  Future<AppResult> getUserInfo(String id);

  Future<AppResult> editOffer(EditOffer editOffer);

  Future<AppResult> holdOffer(String offerId);

  Future<AppResult> offerRejectNewPrice(String offerId, num newPrice, bool isPickup);

  Future<AppResult> offerMakeDeal(ActionOnOffers actionOnOffers);

  Future<AppResult> newDeals(int page);

  Future<AppResult> payDeals(DealPay dealPay);

  Future<AppResult> makeDeals(String dealId);

  Future<AppResult> startDeliverDeals(String dealId);

  Future<AppResult> pickUpDeals(String dealId);

  Future<AppResult> pickUpRentDeals(String dealId);

  Future<AppResult> claimDeals(String dealId, String description);

  Future<AppResult> abortDeals(String dealId);

  Future<AppResult> inUseDeals(String dealId);

  Future<AppResult> pastDeals(int page);

  Future<AppResult> myClaimDeals(int page);

  Future<AppResult> disputeDeals(int page);

  Future<AppResult> feedbackDeals(FeedBackDeal feedBackDeal);

  Future<AppResult> communitiesCount();

  Future<AppResult> membersCommunity(String communityId, int page);

  Future<AppResult> usersRequestFromCommunity(String communityId,String userId, int page);

  Future<AppResult>  changeInfoContact(ChangeInfoContact changeInfoContact);

  Future<AppResult>  createVendor(VendorEditInfo vendorEditInfo);

  Future<AppResult> stripeLink();

  Future<AppResult> deliveryPrice(OfferBoxItem offerBoxItem);

  Future<AppResult> closeDeals(String dealId);

  Future<AppResult> myOfferSold(int page);

  Future<AppResult> boughtRequest(int page);

  Future<AppResult> forgotPassword(String email);

  Future<AppResult> detailOffer(String offerId);

  Future<AppResult> detailRequest(String requestId);

  Future<AppResult> searchRequestRequest(RequestSearchModel requestSearchModel);

  Future<AppResult> provideInfoDeals(String dealId, String description);

  Future<AppResult> searchRequestInCommunity(RequestSearchModel requestSearchModel);

  Future<AppResult> changeMyPassword(ChangeMyPassword changePassword);

  Future<AppResult> sendReport(Report report);

  Future<AppResult> setFCMToken(String token);
}
