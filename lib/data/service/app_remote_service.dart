import 'package:dio/dio.dart';
import 'package:vendeex_mobile_app/data/http_manager/http_manager.dart';
import 'package:vendeex_mobile_app/data/service/remote_service.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';
import 'package:vendeex_mobile_app/domain/model/create_community.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/domain/model/join_community.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/model/register_user.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/provider/locale_model.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/deals.dart';

class AppRemoteService implements RemoteService {
  static final httpManager = serviceLocator<HttpManager>();

//
//
//  @override
//  Future sendDeviceID(ActivationPhone activationPhone) async => await httpManager.post(
//      url: 'device/activation-phone',
//      body: activationPhone.toJson());
  @override
  Future verifyCode(VerifyCode verifyCode) async => await httpManager.post(
      url: '3000/auth/verify', body: verifyCode.toJson());

  @override
  Future getUserProfile() async =>
      await httpManager.get(url: '3000/users', query: {});

  @override
  Future getUserInfo(String id) async =>
      await httpManager.get(url: '3000/users/details/$id', query: {});

  @override
  Future signIn(SignIn signIn) async =>
      await httpManager.post(url: '3000/auth/signin', body: signIn.toJson());

  @override
  Future register(RegisterUser registerUser) async => await httpManager.post(
      url: '3000/auth/signup', body: registerUser.toJson());

  @override
  Future verifyPhoneActivation() async =>
      await httpManager.get(url: '3000/users/phone-verification', query: {});

  @override
  Future verifyPhoneCode(VerifyCode verifyCode) async => await httpManager.post(
      url: '3000/users/phone-verification', body: verifyCode.toJson());

  @override
  Future editProfileData(EditProfileData editProfileData) async =>
      await httpManager.put(url: '3000/users', body: editProfileData.toJson());

  @override
  Future changeInfoContact(ChangeInfoContact changeInfoContact) async =>
      await httpManager.put(
          url: '3000/users', body: changeInfoContact.toJson());

  @override
  Future changePassword(ChangePassword changePassword) async =>
      await httpManager.post(
          url: '3000/users/change-password', body: changePassword.toJson());

  @override
  Future changeMyPassword(ChangeMyPassword changePassword) async =>
      await httpManager.post(
          url: '3000/users/change-my-password', body: changePassword.toJson());

  @override
  Future changePhone(ChangePhone changePhone) async => await httpManager.put(
      url: '3000/users/change-phone', body: changePhone.toJson());

  @override
  Future changeEmail(ChangeEmail changeEmail) async => await httpManager.put(
      url: '3000/users/change-email', body: changeEmail.toJson());

  @override
  Future deleteAccount(VerifyCode verifyCode) async =>
      await httpManager.delete(url: '3000/users',
          //body: verifyCode.toJson());
          query: {});

  @override
  Future uploadAvatar(FormData body) async {
    return await httpManager.postAvatar(
        url: '3000/users/profile-image', body: body);
  }

  @override
  Future countriesList() async => await httpManager
      .get(url: '3000/users/countries/${LocaleModel().localeIndex}', query: {});

  @override
  Future communityAll(int page,
          {String search = "", String coordinates = ""}) async =>
      await httpManager.get(url: '3000/communities', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
        if (search.isNotEmpty) 'search': search,
        if (coordinates.isNotEmpty) 'coordinates': coordinates,
      });

  @override
  Future joinCommunity(JoinCommunity joinCommunity) async =>
      await httpManager.post(
          url: '3000/communities/join-community', body: joinCommunity.toJson());

  @override
  Future communityMy(int page) async =>
      await httpManager.get(url: '3000/communities/my', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20
      });

  @override
  Future qwnRequestCommunity(int page) async =>
      await httpManager.get(url: '3000/communities/own', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20
      });

  @override
  Future createCommunity(CreateCommunity createCommunity) async =>
      await httpManager.post(
          url: '3000/communities', body: createCommunity.toJson());

  @override
  Future deleteCommunity(String id) async =>
      await httpManager.delete(url: '3000/communities/$id',
          //body: verifyCode.toJson());
          query: {});

  @override
  Future leaveCommunity(LeaveCommunity leaveCommunity) async =>
      await httpManager.post(
          url: '3000/communities/leave-community',
          body: leaveCommunity.toJson());

  @override
  Future myRequest(int page) async =>
      await httpManager.get(url: '3001/request/my', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future createRequest(CreateRequest createRequest) async =>
      await httpManager.post(url: '3001/request', body: createRequest.toJson());

  @override
  Future uploadImages(FormData body) async {
    return await httpManager.postAvatar(url: '3001/request/images', body: body);
  }

  @override
  Future categories() async {
    return await httpManager.get(url: '3001/category', query: {});
  }

  @override
  Future deleteRequest(String id) async =>
      await httpManager.delete(url: '3001/request/$id', query: {});

  @override
  Future renewRequest(RenewRequest renewRequest) async => await httpManager.put(
      url: '3001/request/renew', body: renewRequest.toJson());

  @override
  Future expiredRequest(int page) async =>
      await httpManager.get(url: '3001/request/expired', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future boughtRequest(int page) async =>
      await httpManager.get(url: '3001/request/bought', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });
  @override
  Future myOfferSold(int page) async =>
      await httpManager.get(url: '3001/offer/sold', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });
  @override
  Future editRequest(EditRequest editRequest) async =>
      await httpManager.put(url: '3001/request', body: editRequest.toJson());

  @override
  Future allRequestRequest(int page) async =>
      await httpManager.get(url: '3001/request/public', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future userRequestFromCommunity(String communityId, int page) async =>
      await httpManager
          .get(url: '3000/communities/join-users-requests', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
        "communityId": communityId
      });

  @override
  Future usersRequestFromCommunity(
          String communityId, String userId, int page) async =>
      await httpManager.get(url: '3000/users/request', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "userId": userId,
        "rows": 20,
        "communityId": communityId
      });

  @override
  Future joinApplyCommunity(ApplyDeclineUser applyDeclineUser) async =>
      await httpManager.post(
          url: '3000/communities/join-apply-community',
          body: applyDeclineUser.toJson());

  @override
  Future joinDeclineCommunity(ApplyDeclineUser applyDeclineUser) async =>
      await httpManager.post(
          url: '3000/communities/join-decline-community',
          body: applyDeclineUser.toJson());

  @override
  Future communityRequests(String communityId, int page) async =>
      await httpManager.get(url: '3001/request/community', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
        "communityId": communityId
      });

  @override
  Future myActiveCommunity() async =>
      await httpManager.get(url: '3000/communities/list', query: {});

  @override
  Future createOffer(CreateOffer createOffer) async =>
      await httpManager.post(url: '3001/offer', body: createOffer.toJson());

  @override
  Future editOffer(EditOffer editOffer) async =>
      await httpManager.put(url: '3001/offer', body: editOffer.toJson());

  @override
  Future myOffers(int page) async =>
      await httpManager.get(url: '3001/offer/my', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future myExpiredRejected(int page) async =>
      await httpManager.get(url: '3001/offer/my-expired-rejected', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future deleteOffer(String id) async =>
      await httpManager.delete(url: '3001/offer/$id', query: {});

  @override
  Future uploadOfferImages(FormData body) async {
    return await httpManager.postAvatar(url: '3001/offer/images', body: body);
  }

  @override
  Future requestsOffers(String requestId) async =>
      await httpManager.get(url: '3001/request/offers/$requestId', query: {});

  @override
  Future offerAccept(ActionOnOffers actionOnOffers) async => await httpManager
      .put(url: '3001/offer/accept', body: actionOnOffers.toJson());

  @override
  Future offerMakeDeal(ActionOnOffers actionOnOffers) async => await httpManager
      .post(url: '3001/offer/make-deal', body: actionOnOffers.toJson());

  @override
  Future offerReject(ActionOnOffers actionOnOffers) async => await httpManager
      .put(url: '3001/offer/reject', body: actionOnOffers.toJson());

  @override
  Future uploadPhotoCommunity(FormData body) async {
    return await httpManager.postAvatar(
        url: '3000/communities/profile-image', body: body);
  }

  @override
  Future holdOffer(String offerId) async =>
      await httpManager.put(url: '3001/offer/hold', body: {"offerId": offerId});

  @override
  Future offerRejectNewPrice(String offerId, num newPrice, bool isPickup) async =>
      await httpManager.put(
          url: '3001/offer/reject-new-price',
          body: {"offerId": offerId, "newPrice": newPrice, "isPickup":isPickup?1:0});

  @override
  Future newDeals(int page) async =>
      await httpManager.get(url: '3001/deal/my', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future payDeals(DealPay dealPay) async =>
      await httpManager.post(url: '3000/payment/pay', body: dealPay.toJson());

  @override
  Future makeDeals(String dealId) async => await httpManager
      .put(url: '3001/deal/make-deal', body: {'dealId': dealId});

  @override
  Future startDeliverDeals(String dealId) async => await httpManager
      .put(url: '3001/deal/start-deliver', body: {'dealId': dealId});

  @override
  Future pickUpDeals(String dealId) async =>
      await httpManager.put(url: '3001/deal/pick-up', body: {'dealId': dealId});

  @override
  Future pickUpRentDeals(String dealId) async => await httpManager
      .put(url: '3001/deal/pick-up-rent', body: {'dealId': dealId});

  @override
  Future claimDeals(String dealId, String description) async =>
      await httpManager.put(url: '3001/deal/claim', body: {'dealId': dealId, "description": description});

  @override
  Future provideInfoDeals(String dealId, String description) async =>
      await httpManager.post(url: '3001/deal/provide-info', body: {'id': dealId, "message": description});

  @override
  Future abortDeals(String dealId) async =>
      await httpManager.put(url: '3001/deal/abort', body: {'dealId': dealId});

  @override
  Future closeDeals(String dealId) async =>
      await httpManager.put(url: '3001/deal/close', body: {'dealId': dealId});

  @override
  Future inUseDeals(String dealId) async =>
      await httpManager.put(url: '3001/deal/in-use', body: {'dealId': dealId});

  @override
  Future pastDeals(int page) async =>
      await httpManager.get(url: '3001/deal/past', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future myClaimDeals(int page) async =>
      await httpManager.get(url: '3001/deal/my-claim', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future disputeDeals(int page) async =>
      await httpManager.get(url: '3001/deal/my-dispute', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
      });

  @override
  Future feedbackDeals(FeedBackDeal feedBackDeal) async => await httpManager
      .post(url: '3001/deal/feedback', body: feedBackDeal.toJson());


  @override
  Future communitiesCount() async => await httpManager
      .get(url: '3000/communities/communities-count', query: {});

  @override
  Future membersCommunity(String communityId, int page) async =>
      await httpManager.get(url: '3000/communities/users', query: {
        'orderField': "createdAt",
        'orderDirection': 1,
        'page': page,
        "rows": 20,
        "communityId": communityId
      });

  @override
  Future createVendor(VendorEditInfo vendorEditInfo) async => await httpManager
      .post(url: '3000/payment/create-account', body: vendorEditInfo.toJson());

  @override
  Future stripeLink() async =>
      await httpManager.get(url: '3000/payment/dashboard-link', query: {});

  @override
  Future deliveryPrice(OfferBoxItem offerBoxItem) async =>
      await httpManager.get(url: '3001/auspost', query: offerBoxItem.toJson());

  @override
  Future forgotPassword(String email) async => await httpManager
      .post(url: '3000/users/forgot-password', body: {"email": email});

  @override
  Future detailOffer(String offerId) async =>
      await httpManager.get(url: '3001/offer/details/$offerId', query: {});

  @override
  Future detailRequest(String requestId) async =>
      await httpManager.get(url: '3001/request/details/$requestId', query: {});

  @override
  Future searchRequestRequest(RequestSearchModel requestSearchModel) async =>
      await httpManager.get(url: '3001/request/search', query: requestSearchModel.toJson());

  @override
  Future searchRequestInCommunity(RequestSearchModel requestSearchModel) async =>
      await httpManager.get(url: '3001/request/community', query: requestSearchModel.toJson());

  @override
  Future sendReport(Report report) async => await httpManager
      .post(url: '3001/zendesk/report', body: report.toJson());

  @override
  Future setFCMToken(String token) async => await httpManager.put(
      url: '3000/users/mobile-push-token',
      body: {'token':token});
}
