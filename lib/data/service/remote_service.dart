import 'package:dio/dio.dart';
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
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/model/deals.dart';

abstract class RemoteService {
  //Future<dynamic> sendDeviceID(ActivationPhone activationPhone);
  Future<dynamic> getUserProfile();

  Future<dynamic> signIn(SignIn signIn);

  Future<dynamic> verifyPhoneActivation();

  Future<dynamic> verifyCode(VerifyCode verifyCode);

  Future<dynamic> verifyPhoneCode(VerifyCode verifyCode);

  Future<dynamic> register(RegisterUser registerUser);

  Future<dynamic> editProfileData(EditProfileData editProfileData);

  Future<dynamic> changePassword(ChangePassword changePassword);

  Future<dynamic> changePhone(ChangePhone changePhone);

  Future<dynamic> changeEmail(ChangeEmail changeEmail);

  Future<dynamic> deleteAccount(VerifyCode verifyCode);

  Future<dynamic> uploadAvatar(FormData body);

  Future<dynamic> uploadImages(FormData body);

  Future<dynamic> countriesList();

  Future<dynamic> communityAll(int page,{String search = "", String coordinates = ""});

  Future<dynamic> communityMy(int page);

  Future<dynamic> joinCommunity(JoinCommunity joinCommunity);

  Future<dynamic> qwnRequestCommunity(int page);

  Future<dynamic> createCommunity(CreateCommunity createCommunity);

  Future<dynamic> leaveCommunity(LeaveCommunity leaveCommunity);

  Future<dynamic> deleteCommunity(String id);

  Future<dynamic> myRequest(int page);

  Future<dynamic> expiredRequest(int page);

  Future<dynamic> createRequest(CreateRequest createRequest);

  Future<dynamic> categories();

  Future<dynamic> deleteRequest(String id);

  Future<dynamic> renewRequest(RenewRequest renewRequest);

  Future<dynamic> editRequest(EditRequest editRequest);

  Future<dynamic> allRequestRequest(int page);

  Future<dynamic> userRequestFromCommunity(String communityId, int page);

  Future<dynamic> joinApplyCommunity(ApplyDeclineUser applyDeclineUser);

  Future<dynamic> joinDeclineCommunity(ApplyDeclineUser applyDeclineUser);

  Future<dynamic> communityRequests(String communityId, int page);

  Future<dynamic> myActiveCommunity();

  Future<dynamic> createOffer(CreateOffer createOffer);

  Future<dynamic> myOffers(int page);

  Future<dynamic> myExpiredRejected(int page);

  Future<dynamic> deleteOffer(String id);

  Future<dynamic> uploadOfferImages(FormData body);

  Future<dynamic> requestsOffers(String requestId);

  Future<dynamic> offerAccept(ActionOnOffers actionOnOffers);

  Future<dynamic> offerReject(ActionOnOffers actionOnOffers);

  Future<dynamic> uploadPhotoCommunity(FormData body);

  Future<dynamic> getUserInfo(String id);

  Future<dynamic> editOffer(EditOffer editOffer);

  Future<dynamic> holdOffer(String offerId);

  Future<dynamic> offerRejectNewPrice(String offerId, num newPrice, bool isPickup);

  Future<dynamic> offerMakeDeal(ActionOnOffers actionOnOffers);

  Future<dynamic> newDeals(int page);

  Future<dynamic> payDeals(DealPay dealPay);

  Future<dynamic> makeDeals(String dealId);

  Future<dynamic> startDeliverDeals(String dealId);

  Future<dynamic> pickUpDeals(String dealId);

  Future<dynamic> pickUpRentDeals(String dealId);

  Future<dynamic> claimDeals(String dealId, String description);

  Future<dynamic> abortDeals(String dealId);

  Future<dynamic> inUseDeals(String dealId);

  Future<dynamic> pastDeals(int page);

  Future<dynamic> myClaimDeals(int page);

  Future<dynamic> disputeDeals(int page);

  Future<dynamic> feedbackDeals(FeedBackDeal feedBackDeal);

  Future<dynamic> communitiesCount();

  Future<dynamic> changeInfoContact(ChangeInfoContact changeInfoContact);

  Future<dynamic> membersCommunity(String communityId, int page);

  Future<dynamic> usersRequestFromCommunity(
      String communityId, String userId, int page);

  Future<dynamic> createVendor(VendorEditInfo vendorEditInfo);

  Future<dynamic> stripeLink();

  Future<dynamic> deliveryPrice(OfferBoxItem offerBoxItem);

  Future<dynamic> closeDeals(String dealId);

  Future<dynamic> myOfferSold(int page);

  Future<dynamic> boughtRequest(int page);

  Future<dynamic> forgotPassword(String email);

  Future<dynamic> detailOffer(String offerId);

  Future<dynamic> detailRequest(String requestId);

  Future<dynamic> searchRequestRequest(RequestSearchModel requestSearchModel);

  Future<dynamic> provideInfoDeals(String dealId, String description);

  Future<dynamic> searchRequestInCommunity(RequestSearchModel requestSearchModel);

  Future<dynamic> changeMyPassword(ChangeMyPassword changePassword);

  Future<dynamic> sendReport(Report report);

  Future<dynamic> setFCMToken(String token);
}
