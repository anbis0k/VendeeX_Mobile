

//ActivationCode mapPhoneResponseToMessageId(
//        PhoneResponse response, ActivationPhone activationPhone) =>
//    ActivationCode(
//        messageId: response.data.messageId,
//        deviceId: activationPhone.deviceId,
//        phoneNumber: activationPhone.phoneNumber);
//
//TokenAndTypeUser mapActivationCodeResponseToToken(
//        ActivationCodeResponse codeResponse, String deviceId) =>
//    TokenAndTypeUser(
//        token: codeResponse.data.token,
//        typeUser: codeResponse.data.isUserRegistered,
//        deviceID: deviceId);
//
//bool mapOperationCompleteToBool(OperationComplete operationComplete) =>
//    operationComplete.data.operationComplete;

import 'package:vendeex_mobile_app/data/response/login_response.dart';
import 'package:vendeex_mobile_app/data/response/register_response.dart';
import 'package:vendeex_mobile_app/data/response/verify_response.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';

LoginResponse? mapLoginResponseToToken(LoginResponse? loginResponse) =>
    loginResponse;

VerifyResponse mapVerifyResponseToCodes(VerifyResponse verifyResponse) =>
    verifyResponse;

RegisterResponse mapRegisterResponseToUser(RegisterResponse registerResponse) =>
    registerResponse;

UserProfile mapUserProfileResponseToUserProfile(UserProfile userProfile) =>
    userProfile;