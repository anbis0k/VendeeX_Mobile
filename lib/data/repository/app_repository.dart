

import 'package:dio/dio.dart';
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/data/local/local_data_source.dart';
import 'package:vendeex_mobile_app/data/remote/remote_data_source.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';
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
import 'package:vendeex_mobile_app/domain/repository/repository.dart';

class AppRepository implements Repository {
  static final remoteDataSource = serviceLocator<RemoteDataSource>();
  static final localDataSource = serviceLocator<LocalDataSource>();

  @override
  Future<AppResult> getUserProfile() =>
      remoteDataSource.getProfileUser();

  @override
  String getLanguage() => localDataSource.getLanguage();

  @override
  String? getAuthToken() => localDataSource.getAuthToken();

  @override
  void saveLanguage(String lang) => localDataSource.saveLanguage(lang);

  @override
  void saveAuthToken(String token) => localDataSource.saveAuthToken(token);

  @override
  void clearAuth() => localDataSource.clearAuth();

  @override
  String getProfileUser() => localDataSource.getProfileUser();

  @override
  void saveProfileUser(String profile) =>
      localDataSource.saveProfileUser(profile);

  @override
  Future<AppResult> signIn(SignIn signIn) =>
      remoteDataSource.signIn(signIn);

  @override
  Future<AppResult> verifyCode(VerifyCode verifyCode) =>
      remoteDataSource.verifyCode(verifyCode);

  @override
  String? getAccessToken() => localDataSource.getAccessToken();

  @override
  String? getRefreshToken() => localDataSource.getRefreshToken();

  @override
  void saveAccessToken(String token) => localDataSource.saveAccessToken(token);

  @override
  void saveRefreshToken(String token) =>
      localDataSource.saveRefreshToken(token);

  @override
  Future<AppResult> register(RegisterUser registerUser) =>
      remoteDataSource.register(registerUser);

  @override
  Future<AppResult> verifyPhoneActivation() =>
      remoteDataSource.verifyPhoneActivation();

  @override
  Future<AppResult> verifyPhoneCode(VerifyCode verifyCode) =>
      remoteDataSource.verifyPhoneCode(verifyCode);

  @override
  Future<AppResult> editProfileData(EditProfileData editProfileData) =>
      remoteDataSource.editProfileData(editProfileData);

  @override
  Future<AppResult> changePassword(ChangePassword changePassword) =>
      remoteDataSource.changePassword(changePassword);

  @override
  Future<AppResult> changeEmail(ChangeEmail changeEmail) =>
      remoteDataSource.changeEmail(changeEmail);

  @override
  Future<AppResult> changePhone(ChangePhone changePhone) =>
      remoteDataSource.changePhone(changePhone);

  @override
  Future<AppResult> deleteAccount(VerifyCode verifyCode) =>
      remoteDataSource.deleteAccount(verifyCode);

  @override
  Future<AppResult> uploadAvatar(FormData body) =>
      remoteDataSource.uploadAvatar(body);

  @override
  Future<AppResult> countriesList() =>
      remoteDataSource.countriesList();

  @override
  Future<AppResult> communityAll(int page,
      {String search = "", String coordinates = ""}) =>
      remoteDataSource.communityAll(
          page, coordinates: coordinates, search: search);

  @override
  Future<AppResult> joinCommunity(JoinCommunity joinCommunity) =>
      remoteDataSource.joinCommunity(joinCommunity);

  @override
  Future<AppResult> communityMy(int page) =>
      remoteDataSource.communityMy(page);

  @override
  Future<AppResult> qwnRequestCommunity(int page) =>
      remoteDataSource.qwnRequestCommunity(page);

  @override
  Future<AppResult> createCommunity(CreateCommunity createCommunity) =>
      remoteDataSource.createCommunity(createCommunity);

  @override
  Future<AppResult> deleteCommunity(String id) =>
      remoteDataSource.deleteCommunity(id);

  @override
  Future<AppResult> leaveCommunity(LeaveCommunity leaveCommunity) =>
      remoteDataSource.leaveCommunity(leaveCommunity);

  @override
  Future<AppResult> myRequest(int page) =>
      remoteDataSource.myRequest(page);

  @override
  Future<AppResult> createRequest(CreateRequest createRequest) =>
      remoteDataSource.createRequest(createRequest);

  @override
  Future<AppResult> uploadImages(FormData body) =>
      remoteDataSource.uploadImages(body);

  @override
  Future<AppResult> categories() =>
      remoteDataSource.categories();

  @override
  Future<AppResult> deleteRequest(String id) =>
      remoteDataSource.deleteRequest(id);

  @override
  Future<AppResult> renewRequest(RenewRequest renewRequest) =>
      remoteDataSource.renewRequest(renewRequest);

  @override
  Future<AppResult> expiredRequest(int page) =>
      remoteDataSource.expiredRequest(page);

  @override
  Future<AppResult> editRequest(EditRequest editRequest) =>
      remoteDataSource.editRequest(editRequest);

  @override
  Future<AppResult> allRequestRequest(int page) =>
      remoteDataSource.allRequestRequest(page);

  @override
  Future<AppResult> userRequestFromCommunity(String communityId, int page) =>
      remoteDataSource.userRequestFromCommunity(communityId, page);

  @override
  Future<AppResult> joinApplyCommunity(ApplyDeclineUser applyDeclineUser) =>
      remoteDataSource.joinApplyCommunity(applyDeclineUser);

  @override
  Future<AppResult> joinDeclineCommunity(ApplyDeclineUser applyDeclineUser) =>
      remoteDataSource.joinDeclineCommunity(applyDeclineUser);

  @override
  Future<AppResult> communityRequests(String communityId, int page) =>
      remoteDataSource.communityRequests(communityId, page);

  @override
  Future<AppResult> myActiveCommunity() =>
      remoteDataSource.myActiveCommunity();

  @override
  Future<AppResult> createOffer(CreateOffer createOffer) =>
      remoteDataSource.createOffer(createOffer);

  @override
  Future<AppResult> myOffers(int page) =>
      remoteDataSource.myOffers(page);

  @override
  Future<AppResult> myExpiredRejected(int page) =>
      remoteDataSource.myExpiredRejected(page);

  @override
  Future<AppResult> deleteOffer(String id) =>
      remoteDataSource.deleteOffer(id);

  @override
  Future<AppResult> uploadOfferImages(FormData body) =>
      remoteDataSource.uploadOfferImages(body);

  @override
  Future<AppResult> requestsOffers(String requestId) =>
      remoteDataSource.requestsOffers(requestId);

  @override
  Future<AppResult> offerAccept(ActionOnOffers actionOnOffers) =>
      remoteDataSource.offerAccept(actionOnOffers);

  @override
  Future<AppResult> offerReject(ActionOnOffers actionOnOffers) =>
      remoteDataSource.offerReject(actionOnOffers);

  @override
  Future<AppResult> uploadPhotoCommunity(FormData body) =>
      remoteDataSource.uploadPhotoCommunity(body);

  @override
  Future<AppResult> getUserInfo(String id) =>
      remoteDataSource.getUserInfo(id);

  @override
  Future<AppResult> editOffer(EditOffer editOffer) =>
      remoteDataSource.editOffer(editOffer);

  @override
  Future<AppResult> holdOffer(String offerId) =>
      remoteDataSource.holdOffer(offerId);

  @override
  Future<AppResult> offerRejectNewPrice(String offerId, num newPrice,
      bool isPickup) =>
      remoteDataSource.offerRejectNewPrice(offerId, newPrice, isPickup);

  @override
  Future<AppResult> offerMakeDeal(ActionOnOffers actionOnOffers) =>
      remoteDataSource.offerMakeDeal(actionOnOffers);

  @override
  Future<AppResult> newDeals(int page) =>
      remoteDataSource.newDeals(page);

  @override
  Future<AppResult> payDeals(DealPay dealPay) =>
      remoteDataSource.payDeals(dealPay);

  @override
  Future<AppResult> abortDeals(String dealId) =>
      remoteDataSource.abortDeals(dealId);

  @override
  Future<AppResult> claimDeals(String dealId, String description) =>
      remoteDataSource.claimDeals(dealId, description);

  @override
  Future<AppResult> inUseDeals(String dealId) =>
      remoteDataSource.inUseDeals(dealId);

  @override
  Future<AppResult> makeDeals(String dealId) =>
      remoteDataSource.makeDeals(dealId);

  @override
  Future<AppResult> pickUpDeals(String dealId) =>
      remoteDataSource.pickUpDeals(dealId);

  @override
  Future<AppResult> pickUpRentDeals(String dealId) =>
      remoteDataSource.pickUpRentDeals(dealId);

  @override
  Future<AppResult> startDeliverDeals(String dealId) =>
      remoteDataSource.startDeliverDeals(dealId);

  @override
  Future<AppResult> disputeDeals(int page) =>
      remoteDataSource.disputeDeals(page);

  @override
  Future<AppResult> myClaimDeals(int page) =>
      remoteDataSource.myClaimDeals(page);

  @override
  Future<AppResult> pastDeals(int page) =>
      remoteDataSource.pastDeals(page);

  @override
  Future<AppResult> feedbackDeals(FeedBackDeal feedBackDeal) =>
      remoteDataSource.feedbackDeals(feedBackDeal);

  @override
  Future<AppResult> communitiesCount() =>
      remoteDataSource.communitiesCount();

  @override
  Future<AppResult> membersCommunity(String communityId, int page) =>
      remoteDataSource.membersCommunity(communityId, page);

  @override
  Future<AppResult> usersRequestFromCommunity(String communityId, String userId,
      int page) =>
      remoteDataSource.usersRequestFromCommunity(communityId, userId, page);

  @override
  Future<AppResult> changeInfoContact(ChangeInfoContact changeInfoContact) =>
      remoteDataSource.changeInfoContact(changeInfoContact);

  @override
  Future<AppResult> createVendor(VendorEditInfo vendorEditInfo) =>
      remoteDataSource.createVendor(vendorEditInfo);

  @override
  Future<AppResult> stripeLink() =>
      remoteDataSource.stripeLink();

  @override
  Future<AppResult> deliveryPrice(OfferBoxItem offerBoxItem) =>
      remoteDataSource.deliveryPrice(offerBoxItem);

  @override
  Future<AppResult> closeDeals(String dealId) =>
      remoteDataSource.closeDeals(dealId);

  @override
  Future<AppResult> boughtRequest(int page) =>
      remoteDataSource.boughtRequest(page);

  @override
  Future<AppResult> myOfferSold(int page) =>
      remoteDataSource.myOfferSold(page);

  @override
  Future<AppResult> forgotPassword(String email) =>
      remoteDataSource.forgotPassword(email);

  @override
  Future<AppResult> detailOffer(String offerId) =>
      remoteDataSource.detailOffer(offerId);

  @override
  Future<AppResult> detailRequest(String requestId) =>
      remoteDataSource.detailRequest(requestId);

  @override
  Future<AppResult> searchRequestRequest(
      RequestSearchModel requestSearchModel) =>
      remoteDataSource.searchRequestRequest(requestSearchModel);

  @override
  Future<AppResult> provideInfoDeals(String dealId, String description) =>
      remoteDataSource.provideInfoDeals(dealId, description);

  @override
  Future<AppResult> searchRequestInCommunity(
      RequestSearchModel requestSearchModel) =>
      remoteDataSource.searchRequestInCommunity(requestSearchModel);

  @override
  Future<AppResult> changeMyPassword(ChangeMyPassword changePassword) =>
      remoteDataSource.changeMyPassword(changePassword);

  @override
  Future<AppResult> sendReport(Report report) =>
      remoteDataSource.sendReport(report);

  @override
  Future<AppResult> setFCMToken(String token) =>
      remoteDataSource.setFCMToken(token);
}
