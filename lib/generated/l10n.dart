// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Check your internet connection and try again!`
  String get network_exception {
    return Intl.message(
      'Check your internet connection and try again!',
      name: 'network_exception',
      desc: '',
      args: [],
    );
  }

  /// `The field cannot be empty`
  String get fieldCannotBeEmpty {
    return Intl.message(
      'The field cannot be empty',
      name: 'fieldCannotBeEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message(
      'Login',
      name: 'login',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message(
      'Password',
      name: 'password',
      desc: '',
      args: [],
    );
  }

  /// `By signing up, you agree with the`
  String get agreementTitle {
    return Intl.message(
      'By signing up, you agree with the',
      name: 'agreementTitle',
      desc: '',
      args: [],
    );
  }

  /// `Terms of Service and Privacy Policy`
  String get agreementTitleClick {
    return Intl.message(
      'Terms of Service and Privacy Policy',
      name: 'agreementTitleClick',
      desc: '',
      args: [],
    );
  }

  /// `Sign In`
  String get signIn {
    return Intl.message(
      'Sign In',
      name: 'signIn',
      desc: '',
      args: [],
    );
  }

  /// `Need an account?`
  String get neddAccount {
    return Intl.message(
      'Need an account?',
      name: 'neddAccount',
      desc: '',
      args: [],
    );
  }

  /// `Value must have a length less than or equal to %d`
  String get lessThanOrEqual {
    return Intl.message(
      'Value must have a length less than or equal to %d',
      name: 'lessThanOrEqual',
      desc: '',
      args: [],
    );
  }

  /// `Required`
  String get necessarilyField {
    return Intl.message(
      'Required',
      name: 'necessarilyField',
      desc: '',
      args: [],
    );
  }

  /// `First Name`
  String get firstName {
    return Intl.message(
      'First Name',
      name: 'firstName',
      desc: '',
      args: [],
    );
  }

  /// `Last Name`
  String get lastName {
    return Intl.message(
      'Last Name',
      name: 'lastName',
      desc: '',
      args: [],
    );
  }

  /// `eMail for correspondence`
  String get eMailForCorrespondence {
    return Intl.message(
      'eMail for correspondence',
      name: 'eMailForCorrespondence',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get userNameForDisplay {
    return Intl.message(
      'Username',
      name: 'userNameForDisplay',
      desc: '',
      args: [],
    );
  }

  /// `Phone number`
  String get mobileNumber {
    return Intl.message(
      'Phone number',
      name: 'mobileNumber',
      desc: '',
      args: [],
    );
  }

  /// `Create a Strong password*`
  String get createPassword {
    return Intl.message(
      'Create a Strong password*',
      name: 'createPassword',
      desc: '',
      args: [],
    );
  }

  /// `Re-type password*`
  String get reTypePassword {
    return Intl.message(
      'Re-type password*',
      name: 'reTypePassword',
      desc: '',
      args: [],
    );
  }

  /// `This field requires a valid email address`
  String get emailError {
    return Intl.message(
      'This field requires a valid email address',
      name: 'emailError',
      desc: '',
      args: [],
    );
  }

  /// `Registration`
  String get registration {
    return Intl.message(
      'Registration',
      name: 'registration',
      desc: '',
      args: [],
    );
  }

  /// `Invalid phone number`
  String get invalidPhoneNumber {
    return Intl.message(
      'Invalid phone number',
      name: 'invalidPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Need to verify email address`
  String get needVerifyEmail {
    return Intl.message(
      'Need to verify email address',
      name: 'needVerifyEmail',
      desc: '',
      args: [],
    );
  }

  /// `Password mismatch`
  String get passwordMismatch {
    return Intl.message(
      'Password mismatch',
      name: 'passwordMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Already have an account?`
  String get haveAccount {
    return Intl.message(
      'Already have an account?',
      name: 'haveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Basic information`
  String get personalData {
    return Intl.message(
      'Basic information',
      name: 'personalData',
      desc: '',
      args: [],
    );
  }

  /// `First name`
  String get nameUser {
    return Intl.message(
      'First name',
      name: 'nameUser',
      desc: '',
      args: [],
    );
  }

  /// `Last name`
  String get surnameUser {
    return Intl.message(
      'Last name',
      name: 'surnameUser',
      desc: '',
      args: [],
    );
  }

  /// `User name`
  String get userName {
    return Intl.message(
      'User name',
      name: 'userName',
      desc: '',
      args: [],
    );
  }

  /// `Personal Details`
  String get contacts {
    return Intl.message(
      'Personal Details',
      name: 'contacts',
      desc: '',
      args: [],
    );
  }

  /// `Phone`
  String get yourPhoneNumber {
    return Intl.message(
      'Phone',
      name: 'yourPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get email {
    return Intl.message(
      'Email',
      name: 'email',
      desc: '',
      args: [],
    );
  }

  /// `Edit data`
  String get editProfile {
    return Intl.message(
      'Edit data',
      name: 'editProfile',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message(
      'Save',
      name: 'save',
      desc: '',
      args: [],
    );
  }

  /// `Save Changes`
  String get change {
    return Intl.message(
      'Save Changes',
      name: 'change',
      desc: '',
      args: [],
    );
  }

  /// `Edit contacts`
  String get changeContacts {
    return Intl.message(
      'Edit contacts',
      name: 'changeContacts',
      desc: '',
      args: [],
    );
  }

  /// `Safety`
  String get security {
    return Intl.message(
      'Safety',
      name: 'security',
      desc: '',
      args: [],
    );
  }

  /// `Change password`
  String get changePassword {
    return Intl.message(
      'Change password',
      name: 'changePassword',
      desc: '',
      args: [],
    );
  }

  /// `Delete account`
  String get deleteAccount {
    return Intl.message(
      'Delete account',
      name: 'deleteAccount',
      desc: '',
      args: [],
    );
  }

  /// `Enter a new password`
  String get enterNewPassword {
    return Intl.message(
      'Enter a new password',
      name: 'enterNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Repeat the new password`
  String get repeatNewPassword {
    return Intl.message(
      'Repeat the new password',
      name: 'repeatNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Country`
  String get country {
    return Intl.message(
      'Country',
      name: 'country',
      desc: '',
      args: [],
    );
  }

  /// `VendeeX Values and Community\nWe are a community-based platform that is designed to help people get the things that they need, at the price that they can afford. Our community of members is built around the idea of the consumer rather than the seller. On our platform you, the Member, place a Request and other members will respond to your request and make an offer. Key to our success is the community. In order to maintain the community-based platform there are some rules, terms and conditions, and promises that we make and expect you to also keep when using VendeeX. We know that most people never read the fine print. So on this page we provide a short description of each of the detailed agreements. We provide a link so that you can read the fine print if you want to. We do recommend that you read everything because we will ask you to confirm your acceptance of rules, terms, and policies before proceeding to use the VendeeX community platform.\nGeneral Terms and Conditions\nThe general terms and conditions explain the rules, governing law, terms and conditions under which your agreement with Vendee Labs Pt Ltd will operate. These are the rules by which your use of the VendeeX platform is governed.\nNot Allowed List\nThere are a number of items, products, services that are simply not allowed to be posted as a Request and not allowed to be offered to fulfil a Request. The stuff (a technical term) that is not allowed are generally those things which would be illegal or dangerous. Some of the stuff we do not allow is just plain offensive. The full list of what is Not Allowed is in this link All Requests and Offers will be checked for compliance with this list which will be updated\nfrom time to time.\nPrivacy and Personal Data Protection\nWe collect your personal data when you use the VendeeX Community Platform, create a new VendeeX account, provide us with information via a web form, add or update information in your VendeeX Member Account, participate in online community discussions or otherwise interact with us. Our objective is to only collect information that is needed to facilitate your effective use of the platform. We have attempted to provide a comprehensive description of all data we collect and how we collect and use that information here – Privacy and Personal Data Usage.`
  String get legalStaffText {
    return Intl.message(
      'VendeeX Values and Community\nWe are a community-based platform that is designed to help people get the things that they need, at the price that they can afford. Our community of members is built around the idea of the consumer rather than the seller. On our platform you, the Member, place a Request and other members will respond to your request and make an offer. Key to our success is the community. In order to maintain the community-based platform there are some rules, terms and conditions, and promises that we make and expect you to also keep when using VendeeX. We know that most people never read the fine print. So on this page we provide a short description of each of the detailed agreements. We provide a link so that you can read the fine print if you want to. We do recommend that you read everything because we will ask you to confirm your acceptance of rules, terms, and policies before proceeding to use the VendeeX community platform.\nGeneral Terms and Conditions\nThe general terms and conditions explain the rules, governing law, terms and conditions under which your agreement with Vendee Labs Pt Ltd will operate. These are the rules by which your use of the VendeeX platform is governed.\nNot Allowed List\nThere are a number of items, products, services that are simply not allowed to be posted as a Request and not allowed to be offered to fulfil a Request. The stuff (a technical term) that is not allowed are generally those things which would be illegal or dangerous. Some of the stuff we do not allow is just plain offensive. The full list of what is Not Allowed is in this link All Requests and Offers will be checked for compliance with this list which will be updated\nfrom time to time.\nPrivacy and Personal Data Protection\nWe collect your personal data when you use the VendeeX Community Platform, create a new VendeeX account, provide us with information via a web form, add or update information in your VendeeX Member Account, participate in online community discussions or otherwise interact with us. Our objective is to only collect information that is needed to facilitate your effective use of the platform. We have attempted to provide a comprehensive description of all data we collect and how we collect and use that information here – Privacy and Personal Data Usage.',
      name: 'legalStaffText',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
