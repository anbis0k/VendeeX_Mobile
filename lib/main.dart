import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_analytics/observer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/data/local/app_local_data_source.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/provider/locale_model.dart';
import 'package:vendeex_mobile_app/ui/auth/AllRequestUnloginUserPage.dart';
import 'package:vendeex_mobile_app/ui/home/HomePage.dart';
import 'package:vendeex_mobile_app/utils/my_theme_options.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  await Firebase.initializeApp();
  print("Handling a background message ${message.messageId}");
}

/// Create a [AndroidNotificationChannel] for heads up notifications
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel', // id
  'High Importance Notifications', // title
  'This channel is used for important notifications.', // description
  importance: Importance.high,
  enableVibration: true,
  playSound: true,
);
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
      ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  runZonedGuarded(() async {
    runApp(MyApp());
  }, (Object error, StackTrace stack) async {
    print(error);
  });
}

class MyApp extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.white,
    ));
    return ScreenUtilInit(
        designSize: Size(375, 778),
        builder: () => ThemeProvider(
          saveThemesOnChange: true,
          loadThemeOnInit: true,
          themes: [
            AppTheme(
              id: "light_theme", // Id(or name) of the theme(Has to be unique)
              description: "Light Theme",
              data: ThemeData(
                // Real theme data
                  brightness: Brightness.light,
                  fontFamily: 'Nunito',
                  primaryColor: primaryDark),
              options: MyThemeOptions(),
            ),
            AppTheme(
              id: "dark_theme", // Id(or name) of the theme(Has to be unique)
              description: "Dark Theme",
              data: ThemeData(
                // Real theme data
                  brightness: Brightness.light,
                  fontFamily: 'Nunito',
                  primaryColor: Colors.black),
              options: MyThemeOptions(),
            ),
          ],
          defaultThemeId: "light_theme",
          child: MultiProvider(
            providers: <SingleChildWidget>[
              ChangeNotifierProvider.value(value: LocaleModel()),
            ],
            child: Consumer<LocaleModel>(
              builder: (context, localeModel, child) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  localizationsDelegates: [
                    S.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  locale: localeModel.locale,
                  supportedLocales: S.delegate.supportedLocales,
                  home: ThemeConsumer(
                    child: isRegisterFunction(),
                  ),
                  navigatorObservers: [
                    FirebaseAnalyticsObserver(analytics: analytics),
                  ],
                );
              },
            ),
          ),
        ));

  }
}

Widget isRegisterFunction() {
  String? token = AppLocalDataSource.storage.getAccessToken();
  if (token != null)
    return HomePage();
  else
    return MainPage();
}
