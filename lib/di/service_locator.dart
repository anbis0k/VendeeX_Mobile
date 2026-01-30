import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendeex_mobile_app/data/dao/category_dao.dart';
import 'package:vendeex_mobile_app/data/dao/interface/common_dao.dart';
import 'package:vendeex_mobile_app/data/http_manager/app_http_manager.dart';
import 'package:vendeex_mobile_app/data/http_manager/http_manager.dart';
import 'package:vendeex_mobile_app/data/local/app_local_data_source.dart';
import 'package:vendeex_mobile_app/data/local/local_data_source.dart';
import 'package:vendeex_mobile_app/data/remote/app_remote_data_source.dart';
import 'package:vendeex_mobile_app/data/remote/remote_data_source.dart';
import 'package:vendeex_mobile_app/data/repository/app_repository.dart';
import 'package:vendeex_mobile_app/data/service/app_remote_service.dart';
import 'package:vendeex_mobile_app/data/service/remote_service.dart';
import 'package:vendeex_mobile_app/data/storage/app_storage.dart';
import 'package:vendeex_mobile_app/data/storage/storage.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/domain/use_case/community_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/countries_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/deals_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/edit_profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/offers_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/profile_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/register_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/report_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/request_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/save_tokens_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/sign_in_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/verify_code_use_case.dart';
import 'package:vendeex_mobile_app/ui/auth/confirm_code_bloc.dart';
import 'package:vendeex_mobile_app/ui/community/user_request_community_bloc.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/ui/home/home_bloc.dart';
import 'package:vendeex_mobile_app/ui/auth/register_bloc.dart';
import 'package:vendeex_mobile_app/ui/auth/sign_in_bloc.dart';
import 'package:vendeex_mobile_app/ui/community/add_community_bloc.dart';
import 'package:vendeex_mobile_app/ui/community/all_community_bloc.dart';
import 'package:vendeex_mobile_app/ui/community/community_main_bloc.dart';
import 'package:vendeex_mobile_app/ui/community/own_request_community_bloc.dart';
import 'package:vendeex_mobile_app/ui/community/my_community_bloc.dart';
import 'package:vendeex_mobile_app/ui/offers/create_offer_bloc.dart';
import 'package:vendeex_mobile_app/ui/offers/my_offers_bloc.dart';
import 'package:vendeex_mobile_app/ui/offers/offers_main_bloc.dart';
import 'package:vendeex_mobile_app/ui/profile/change_password_bloc.dart';
import 'package:vendeex_mobile_app/ui/profile/edit_my_contacts_bloc.dart';
import 'package:vendeex_mobile_app/ui/profile/edit_profile_bloc.dart';
import 'package:vendeex_mobile_app/ui/profile/profile_bloc.dart';
import 'package:vendeex_mobile_app/ui/request/edit_request_bloc.dart';
import 'package:vendeex_mobile_app/ui/request/my_request_bloc.dart';
import 'package:vendeex_mobile_app/ui/request/add_request_bloc.dart';
import 'package:vendeex_mobile_app/ui/request/request_main_bloc.dart';
import 'package:vendeex_mobile_app/ui/request/select_cantry_bloc.dart';

GetIt serviceLocator = GetIt.instance;

Future<void> setupLocator() async {
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  serviceLocator.registerSingleton<SharedPreferences>(preferences);

  serviceLocator.registerSingleton<Repository>(AppRepository());

  serviceLocator.registerLazySingleton<HttpManager>(() => AppHttpManager());
  serviceLocator
      .registerLazySingleton<RemoteDataSource>(() => AppRemoteDataSource());

  serviceLocator.registerLazySingleton<RemoteService>(() => AppRemoteService());

  serviceLocator.registerLazySingleton<Storage>(() => AppStorage());
  serviceLocator
      .registerLazySingleton<CommonDao<CategoryStorage>>(() => CategoryDao());
  serviceLocator
      .registerLazySingleton<LocalDataSource>(() => AppLocalDataSource());
  serviceLocator.registerFactory<PhoneVerificationUseCase>(
      () => PhoneVerification(serviceLocator.get()));

  serviceLocator.registerFactory<VerifyPhoneCodeUseCase>(() =>
      VerifyPhoneCodeRequest(
          serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory(() => HomeBloc(serviceLocator.get(),
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory(() => ChangePasswordBloc(
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory(() => ProfileBloc(
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get()));
  serviceLocator.registerFactory(() => SignInBloc(
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));
  serviceLocator
      .registerFactory(() => SelectCategoryBloc(serviceLocator.get()));
  serviceLocator.registerFactory(
      () => EditProfileBloc(serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory(() => EditMyContactsBloc(serviceLocator.get(),
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory(
      () => RegisterBloc(serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory(() => DealsMainBloc(
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get()));
  serviceLocator.registerFactory(() => CommunityMainBloc(serviceLocator.get()));
  serviceLocator.registerFactory(() => AddRequestBloc(
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get()));
  serviceLocator
      .registerFactory(() => OwnRequestCommunityBloc(serviceLocator.get()));
  serviceLocator.registerFactory(() => AddCommunityBloc(
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));

  serviceLocator.registerFactory(() => RequestMainBloc());
  serviceLocator.registerFactory(() => UserRequestCommunityBloc(
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory(() => EditRequestBloc(
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
      ));
  serviceLocator.registerFactory(() => MyRequestBloc(
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get()));
  serviceLocator.registerFactory(() => MyCommunityBloc(
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory(() => MyOffersBloc(
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
      ));
  serviceLocator.registerFactory(() => OffersMainBloc());
  serviceLocator.registerFactory(() => ConfirmCodeBloc(
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
      ));
  serviceLocator.registerFactory(() => CreateOfferBloc(
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
        serviceLocator.get(),
      ));
  serviceLocator.registerFactory(() => AllCommunityBloc(
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get()));
  serviceLocator.registerFactory<SignInUseCase>(() => SignInRequest(
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));

  serviceLocator.registerFactory<VerifyCodeUseCase>(() => VerifyCodeRequest(
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get(),
      serviceLocator.get()));
  serviceLocator.registerFactory<RegisterUseCase>(
      () => RegisterRequest(serviceLocator.get()));
  serviceLocator.registerFactory<DeleteOfferUseCase>(
      () => DeleteOfferRequest(serviceLocator.get()));
  serviceLocator.registerFactory<MyExpiredRejectedOffersUseCase>(
      () => MyExpiredRejectedOffersRequest(serviceLocator.get()));
  serviceLocator.registerFactory<ChangePasswordUseCase>(
      () => ChangePasswordRequest(serviceLocator.get()));
  serviceLocator.registerFactory<SaveAuthTokenUseCase>(
      () => SaveAuthToken(serviceLocator.get()));
  serviceLocator.registerFactory<SaveAccessTokenUseCase>(
      () => SaveAccessToken(serviceLocator.get()));
  serviceLocator.registerFactory<SaveRefreshTokenUseCase>(
      () => SaveRefreshToken(serviceLocator.get()));
  serviceLocator.registerFactory<GetProfileUseCase>(() => ProfileRequest(
      serviceLocator.get(), serviceLocator.get(), serviceLocator.get()));
  serviceLocator
      .registerFactory<ClearAuthUseCase>(() => ClearAuth(serviceLocator.get()));
  serviceLocator.registerFactory<EditProfileUseCase>(
      () => EditProfileRequest(serviceLocator.get()));
  serviceLocator.registerFactory<ChangePhoneUseCase>(
      () => ChangePhoneRequest(serviceLocator.get()));
  serviceLocator.registerFactory<OfferAcceptUseCase>(
      () => OfferAcceptRequest(serviceLocator.get()));
  serviceLocator.registerFactory<OfferRejectUseCase>(
      () => OfferRejectRequest(serviceLocator.get()));
  serviceLocator.registerFactory<ChangeEmailUseCase>(
      () => ChangeEmailRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UploadOfferImagesUseCase>(
      () => UploadOfferImagesRequest(serviceLocator.get()));
  serviceLocator.registerFactory<DeleteAccountUseCase>(
      () => DeleteAccountRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UploadAvatarUseCase>(
      () => UploadAvatarRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CountriesUseCase>(
      () => CountriesRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CommunityAllUseCase>(
      () => CommunityAllRequest(serviceLocator.get()));
  serviceLocator.registerFactory<JoinCommunityUseCase>(
      () => JoinCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<MyCommunityUseCase>(
      () => MyCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<OwnRequestCommunityUseCase>(
      () => OwnRequestCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<AddCommunityUseCase>(
      () => AddCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<AddRequestUseCase>(
      () => AddRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<DeleteCommunityUseCase>(
      () => DeleteCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<LeaveCommunityUseCase>(
      () => LeaveCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<SaveProfileUseCase>(
      () => SaveProfile(serviceLocator.get()));
  serviceLocator.registerFactory<GetSavesProfileUseCase>(
      () => GetSavesProfile(serviceLocator.get()));
  serviceLocator.registerFactory<MyRequestUseCase>(
      () => MyRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UploadImagesUseCase>(
      () => UploadImagesRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CategoriesUseCase>(
      () => CategoriesRequest(serviceLocator.get(), serviceLocator.get()));
  serviceLocator.registerFactory<DeleteRequestUseCase>(
      () => DeleteRequest(serviceLocator.get()));
  serviceLocator.registerFactory<RenewRequestUseCase>(
      () => RenewRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<ExpiredRequestUseCase>(
      () => ExpiredRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<EditRequestUseCase>(
      () => EditRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<AllRequestUseCase>(
      () => AllRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UserRequestFromCommunityUseCase>(
      () => UserRequestFromCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UserDeclineCommunityUseCase>(
      () => UserDeclineCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UserApplyCommunityUseCase>(
      () => UserApplyCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CommunityRequestUseCase>(
      () => CommunityRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<MyActiveCommunityUseCase>(
      () => MyActiveCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CreateOfferUseCase>(
      () => CreateOfferRequest(serviceLocator.get()));
  serviceLocator.registerFactory<MyOffersUseCase>(
      () => MyOffersRequest(serviceLocator.get()));
  serviceLocator.registerFactory<RequestsOffersUseCase>(
      () => RequestsOffersRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UploadPhotoUseCase>(
      () => UploadPhotoRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UserInfoRequestUseCase>(
      () => UserInfoRequest(serviceLocator.get()));
  serviceLocator.registerFactory<OfferEditUseCase>(
      () => OfferEditRequest(serviceLocator.get()));
  serviceLocator.registerFactory<OfferHoldUseCase>(
      () => OfferHoldRequest(serviceLocator.get()));
  serviceLocator.registerFactory<OfferRejectNewPriceUseCase>(
      () => OfferRejectNewPriceRequest(serviceLocator.get()));
  serviceLocator.registerFactory<OfferMakeDealUseCase>(
      () => OfferMakeDealRequest(serviceLocator.get()));
  serviceLocator.registerFactory<NewDealsUseCase>(
      () => NewDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<PayDealsUseCase>(
      () => PayDealsRequest(serviceLocator.get()));

  serviceLocator.registerFactory<AbortDealsUseCase>(
      () => AbortDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<MakeDealsUseCase>(
      () => MakeDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<StartDeliverDealsUseCase>(
      () => StartDeliverDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<PickUpDealsUseCase>(
      () => PickUpDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<PickUpRentDealsUseCase>(
      () => PickUpRentDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<ClaimDealsUseCase>(
      () => ClaimDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<InUseDealsUseCase>(
      () => InUseDealsRequest(serviceLocator.get()));

  serviceLocator.registerFactory<PastDealsUseCase>(
      () => PastDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<MyClaimDealsUseCase>(
      () => MyClaimDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<DisputeDealsUseCase>(
      () => DisputeDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<FeedbackDealsUseCase>(
      () => FeedbackDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CommunitiesCountUseCase>(
      () => CommunitiesCountRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CommunityMembersUseCase>(
      () => CommunityMembersRequest(serviceLocator.get()));
  serviceLocator.registerFactory<UsersRequestUseCase>(
      () => UsersRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<EditInfoContactUseCase>(
      () => EditInfoContactRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CreateVendorUseCase>(
      () => CreateVendorRequest(serviceLocator.get()));
  serviceLocator.registerFactory<GetStripeLinkUseCase>(
      () => GetStripeLinkRequest(serviceLocator.get()));
  serviceLocator.registerFactory<DeliveryPriceUseCase>(
      () => DeliveryPriceRequest(serviceLocator.get()));
  serviceLocator.registerFactory<CloseDealsUseCase>(
      () => CloseDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<BoughtRequestUseCase>(
      () => BoughtRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<SoldOffersUseCase>(
      () => SoldOffersRequest(serviceLocator.get()));
  serviceLocator.registerFactory<ForgotPasswordUseCase>(
      () => ForgotPasswordRequest(serviceLocator.get()));
  serviceLocator.registerFactory<DetailRequestUseCase>(
      () => DetailRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<DetailOfferUseCase>(
      () => DetailOfferRequest(serviceLocator.get()));
  serviceLocator.registerFactory<FilterRequestUseCase>(
      () => FilterRequestRequest(serviceLocator.get()));
  serviceLocator.registerFactory<ClaimAnswerDealsUseCase>(
      () => ClaimAnswerDealsRequest(serviceLocator.get()));
  serviceLocator.registerFactory<FilterRequestInCommunityUseCase>(
      () => FilterRequestInCommunityRequest(serviceLocator.get()));
  serviceLocator.registerFactory<ChangeMyPasswordUseCase>(
      () => ChangeMyPasswordRequest(serviceLocator.get()));
  serviceLocator.registerFactory<SendReportUseCase>(
      () => SendReportRequest(serviceLocator.get()));
  serviceLocator.registerFactory<SetFCMTokenUseCase>(
      () => SetFCMTokenRequest(serviceLocator.get()));
}
