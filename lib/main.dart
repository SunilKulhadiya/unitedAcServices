import 'dart:io';
import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Helper/Constant.dart';
import 'package:websutility_unitedac/Provider/CartProvider.dart';
import 'package:websutility_unitedac/Provider/CategoryProvider.dart';
import 'package:websutility_unitedac/Provider/Favourite/UpdateFavProvider.dart';
import 'package:websutility_unitedac/Provider/NotificationProvider.dart';
import 'package:websutility_unitedac/Provider/ProductProvider.dart';
import 'package:websutility_unitedac/Provider/RequestListProvider.dart';
import 'package:websutility_unitedac/Provider/Search/SearchProvider.dart';
import 'package:websutility_unitedac/Provider/UserProvider.dart';
import 'package:websutility_unitedac/Provider/explore_provider.dart';
import 'package:websutility_unitedac/Provider/authenticationProvider.dart';
import 'package:websutility_unitedac/Provider/myWalletProvider.dart';
import 'package:websutility_unitedac/Provider/paymentProvider.dart';
import 'package:websutility_unitedac/Screen/SplashScreen/Splash.dart';
import 'package:websutility_unitedac/Screen/Language/languageSettings.dart';
import 'package:websutility_unitedac/cubits/appSettingsCubit.dart';
import 'package:websutility_unitedac/cubits/brandsListCubit.dart';
import 'package:websutility_unitedac/cubits/personalConverstationsCubit.dart';
import 'package:websutility_unitedac/repository/brandsRepository.dart';
import 'package:websutility_unitedac/repository/chatRepository.dart';
//import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Helper/String.dart';
import 'Screen/Language/Demo_Localization.dart';
import 'Provider/FaqsProvider.dart';
import 'Provider/Favourite/FavoriteProvider.dart';
import 'Provider/ManageAddressProvider.dart';
import 'Provider/Order/OrderProvider.dart';
import 'Provider/Order/UpdateOrderProvider.dart';
import 'Provider/addressProvider.dart';
import 'Provider/chatProvider.dart';
import 'Provider/customerSupportProvider.dart';
import 'Provider/homePageProvider.dart';
import 'Provider/productDetailProvider.dart';
import 'Provider/ReviewGallleryProvider.dart';
import 'Provider/ReviewPreviewProvider.dart';
import 'Provider/Theme.dart';
import 'Provider/SettingProvider.dart';
import 'Provider/faqProvider.dart';
import 'Provider/productListProvider.dart';
import 'Provider/promoCodeProvider.dart';
import 'Provider/pushNotificationProvider.dart';
import 'Provider/sellerDetailProvider.dart';
import 'Provider/systemProvider.dart';
import 'Provider/userWalletProvider.dart';
import 'Provider/writeReviewProvider.dart';
import 'Screen/Dashboard/Dashboard.dart';
import 'firebase_options.dart';

GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Initialize plugin globally
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

// Android notification channel (used only once)
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'This channel is used for important notifications.',
  importance: Importance.high,
);

// Background FCM handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("🌙 Background Message: ${message.messageId}");
}

// Setup local notification plugin & channel
Future<void> setupFlutterNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings initializationSettings =
  InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      // Handle notification tapped
      debugPrint('🔔 Notification payload: ${response.payload}');
    },
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

// Show notification when app is in foreground
Future<void> showFlutterNotification(RemoteMessage message) async {
  RemoteNotification? notification = message.notification;
  AndroidNotification? android = message.notification?.android;

  if (notification != null && android != null) {
    final NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        icon: '@mipmap/ic_launcher',
        importance: Importance.high,
        // priority is optional; high is default with Importance.high
      ),
    );

    await flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      notificationDetails,
      payload: message.data.toString(), // Optional: data
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );


  // ✅ Local Notifications Setup
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  // analytics.logEvent(name: 'app_started');

  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings initializationSettings =
  InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Initialize Firebase App Check
  await FirebaseAppCheck.instance.activate(
    //webProvider: ReCaptchaV3Provider('your-recaptcha-site-key'),
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.debug,
  );


  // await FirebaseAppCheck.instance.activate(
  //   //webProvider: ReCaptchaV3Provider('your-recaptcha-site-key'),      //your-recaptcha-site-key
  //   androidProvider: kReleaseMode ? AndroidProvider.playIntegrity : AndroidProvider.debug,
  //   appleProvider: kReleaseMode ? AppleProvider.appAttest : AppleProvider.debug,
  // );

  MobileAds.instance.initialize();
  // if (Firebase.apps.isNotEmpty) {
  //   await Firebase.initializeApp(
  //     options: DefaultFirebaseOptions.currentPlatform,
  //   );
  // } else {
  //   await Firebase.initializeApp();
  // }

  // Register background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Setup local notifications
  await setupFlutterNotifications();

  // try {
  //   FirebaseMessaging.onBackgroundMessage(BackGHandle);
  //   foregroundFirebaseMessagingListener();
  //
  //   /// ✅ NEW: Handle notification tap when app is launched from terminated state
  //   RemoteMessage? initialMessage =
  //   await FirebaseMessaging.instance.getInitialMessage();
  //
  //   if (initialMessage != null) {
  //     print("🟢 App opened from terminated state via notification");
  //     print("Title: ${initialMessage.notification?.title}");
  //     print("Body: ${initialMessage.notification?.body}");
  //     print("Data: ${initialMessage.data}");
  //
  //     // Optional: Handle navigation based on notification payload
  //     // Example:
  //     // if (initialMessage.data['type'] == 'chat') {
  //     //   navigatorKey.currentState?.pushNamed('/chat');
  //     // }
  //   }
  // } catch (e) {
  //   print("*********************-----------Error in Firebase setup: $e");
  // }

  if (kReleaseMode) {
    ErrorWidget.builder = (FlutterErrorDetails flutterErrorDetails) => Center(
          child: Text(
            flutterErrorDetails.toString(),
          ),
        );
  }
  initializedDownload();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  SharedPreferences prefs = await SharedPreferences.getInstance();

  HttpOverrides.global = MyHttpOverrides();

  runApp(MultiProvider(providers: [
    ChangeNotifierProvider<ThemeNotifier>(
      create: (BuildContext context) {
        String? theme = prefs.getString(APP_THEME);

        if (theme == DARK) {
          ISDARK = 'true';
        } else if (theme == LIGHT) {
          ISDARK = 'false';
        }

        if (theme == null || theme == '' || theme == DEFAULT_SYSTEM) {
          prefs.setString(APP_THEME, DEFAULT_SYSTEM);
          var brightness =
              SchedulerBinding.instance.platformDispatcher.platformBrightness;
          ISDARK = (brightness == Brightness.dark).toString();

          return ThemeNotifier(ThemeMode.system);
        }

        return ThemeNotifier(theme == LIGHT ? ThemeMode.light : ThemeMode.dark);
      },
    ),
    Provider<SettingProvider>(
      create: (context) => SettingProvider(prefs),
    ),
    ChangeNotifierProvider<UserProvider>(create: (context) => UserProvider()),
    ChangeNotifierProvider<HomePageProvider>(
        create: (context) => HomePageProvider()),
    ChangeNotifierProvider<CategoryProvider>(
        create: (context) => CategoryProvider()),
    ChangeNotifierProvider<ProductDetailProvider>(
        create: (context) => ProductDetailProvider()),
    ChangeNotifierProvider<FavoriteProvider>(
        create: (context) => FavoriteProvider()),
    ChangeNotifierProvider<OrderProvider>(create: (context) => OrderProvider()),
    ChangeNotifierProvider<CartProvider>(create: (context) => CartProvider()),
    ChangeNotifierProvider<ExploreProvider>(
        create: (context) => ExploreProvider()),
    ChangeNotifierProvider<RequestListProvider>(
        create: (context) => RequestListProvider()),
    ChangeNotifierProvider<ProductProvider>(
        create: (context) => ProductProvider()),
    ChangeNotifierProvider<FaqsProvider>(create: (context) => FaqsProvider()),
    ChangeNotifierProvider<PromoCodeProvider>(
        create: (context) => PromoCodeProvider()),
    ChangeNotifierProvider<SystemProvider>(
        create: (context) => SystemProvider()),
    ChangeNotifierProvider<ThemeProvider>(create: (context) => ThemeProvider()),
    ChangeNotifierProvider<ProductListProvider>(
        create: (context) => ProductListProvider()),
    ChangeNotifierProvider<AuthenticationProvider>(
        create: (context) => AuthenticationProvider()),
    ChangeNotifierProvider<FaQProvider>(create: (context) => FaQProvider()),
    ChangeNotifierProvider<ReviewGallaryProvider>(
        create: (context) => ReviewGallaryProvider()),
    ChangeNotifierProvider<ReviewPreviewProvider>(
        create: (context) => ReviewPreviewProvider()),
    ChangeNotifierProvider<UpdateFavProvider>(
        create: (context) => UpdateFavProvider()),
    ChangeNotifierProvider<UserTransactionProvider>(
        create: (context) => UserTransactionProvider()),
    ChangeNotifierProvider<MyWalletProvider>(
        create: (context) => MyWalletProvider()),
    ChangeNotifierProvider<PaymentProvider>(
        create: (context) => PaymentProvider()),
    ChangeNotifierProvider<SellerDetailProvider>(
        create: (context) => SellerDetailProvider()),
    ChangeNotifierProvider<SearchProvider>(
        create: (context) => SearchProvider()),
    ChangeNotifierProvider<PushNotificationProvider>(
        create: (context) => PushNotificationProvider()),
    ChangeNotifierProvider<NotificationProvider>(
        create: (context) => NotificationProvider()),
    ChangeNotifierProvider<ManageAddrProvider>(
        create: (context) => ManageAddrProvider()),
    ChangeNotifierProvider<UpdateOrdProvider>(
        create: (context) => UpdateOrdProvider()),
    ChangeNotifierProvider<WriteReviewProvider>(
        create: (context) => WriteReviewProvider()),
    ChangeNotifierProvider<AddressProvider>(
        create: (context) => AddressProvider()),
    ChangeNotifierProvider<CustomerSupportProvider>(
        create: (context) => CustomerSupportProvider()),
    ChangeNotifierProvider<ChatProvider>(create: (context) => ChatProvider()),

    ///
    ///Chat feature related provides
    ///
    BlocProvider<PersonalConverstationsCubit>(
        create: (context) => PersonalConverstationsCubit(ChatRepository())),
    //cubit to get brand details on home page
    BlocProvider<BrandsListCubit>(
      create: (context) => BrandsListCubit(
        brandsRepository: BrandsRepository(),
      ),
    ),
    //cubit for global app-settings management
    BlocProvider<AppSettingsCubit>(
      create: (context) => AppSettingsCubit(),
    ),
  ], child: MyApp(sharedPreferences: prefs)));
}




Future<void> initializedDownload() async {
  await FlutterDownloader.initialize(debug: false);
}

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

//to get token without using context
SettingProvider? globalSettingsProvider;

class MyApp extends StatefulWidget {
  final SharedPreferences sharedPreferences;

  const MyApp({Key? key, required this.sharedPreferences}) : super(key: key);

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState state = context.findAncestorStateOfType<_MyAppState>()!;
    state.setLocale(newLocale);
  }

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  setLocale(Locale locale) {
    if (mounted) {
      setState(
        () {
          _locale = locale;
        },
      );
    }
  }

  @override
  void didChangeDependencies() {
    getLocale().then(
      (locale) {
        if (mounted) {
          setState(
            () {
              _locale = locale;
            },
          );
        }
      },
    );
    super.didChangeDependencies();
  }

  @override
  void initState() {
    globalSettingsProvider = SettingProvider(widget.sharedPreferences);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Theme.of(context).colorScheme.lightWhite, // Change to your desired color
        statusBarIconBrightness: Brightness.dark, // For white icons on the status bar
      ),
    );
    // systemOverlayStyle: SystemUiOverlayStyle(
    //                 statusBarColor: Theme.of(context).colorScheme.lightWhite),
    //             toolbarHeight: 0,
    //             elevation: 0,
    //             backgroundColor: Theme.of(context).colorScheme.lightWhite,
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    if (_locale == null) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color?>(
            colors.primary,
          ),
        ),
      );
    } else {
      return MaterialApp(
        locale: _locale,
        supportedLocales: const [
          Locale('en', 'US'),
          Locale('zh', 'CN'),
          Locale('es', 'ES'),
          Locale('hi', 'IN'),
          Locale('fr', 'FR'),
          Locale('ar', 'DZ'),
          Locale('ru', 'RU'),
          Locale('ja', 'JP'),
          Locale('de', 'DE'),
        ],
        localizationsDelegates: const [
          DemoLocalization.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        localeResolutionCallback: (locale, supportedLocales) {
          for (var supportedLocale in supportedLocales) {
            if (supportedLocale.languageCode == locale!.languageCode &&
                supportedLocale.countryCode == locale.countryCode) {
              return supportedLocale;
            }
          }
          return supportedLocales.first;
        },
        navigatorKey: navigatorKey,
        title: appName,
        theme: ThemeData(
          useMaterial3: false,
          colorScheme: ColorScheme.fromSwatch(
            primarySwatch: colors.primary_app,
          ).copyWith(
            secondary: colors.darkIcon,
            brightness: Brightness.light,
            surface: colors.primary
          ),
          canvasColor: Theme.of(context).colorScheme.lightWhite,
          cardColor: Theme.of(context).colorScheme.white,
          dialogBackgroundColor: Theme.of(context).colorScheme.white,
          iconTheme: Theme.of(context).iconTheme.copyWith(
                color: colors.primary,
              ),
          primarySwatch: colors.primary_app,
          primaryColor: Theme.of(context).colorScheme.lightWhite,
          fontFamily: 'ubuntu',
          brightness: Brightness.light,
          textTheme: TextTheme(
            titleLarge: TextStyle(
              color: Theme.of(context).colorScheme.fontColor,
              fontWeight: FontWeight.w600,
            ),
            titleMedium: TextStyle(
              color: Theme.of(context).colorScheme.fontColor,
              fontWeight: FontWeight.bold,
            ),
          ).apply(
            bodyColor: Theme.of(context).colorScheme.fontColor,
          ),
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const Splash(),
          '/home': (context) {
            return Dashboard(
              key: Dashboard.dashboardScreenKey,
            );
          }
        },
        darkTheme: ThemeData(
          useMaterial3: false,
          canvasColor: colors.darkColor,
          cardColor: colors.darkColor2,
          dialogBackgroundColor: colors.darkColor2,
          primaryColor: colors.darkColor,
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: colors.darkIcon,
            selectionColor: colors.darkIcon,
            selectionHandleColor: colors.darkIcon,
          ),
          fontFamily: 'ubuntu',
          brightness: Brightness.dark,
          hintColor: colors.white10,
          iconTheme: Theme.of(context).iconTheme.copyWith(
                color: colors.secondary,
              ),
          textTheme: TextTheme(
            titleLarge: TextStyle(
              color: Theme.of(context).colorScheme.fontColor,
              fontWeight: FontWeight.w600,
            ),
            titleMedium: TextStyle(
              color: Theme.of(context).colorScheme.fontColor,
              fontWeight: FontWeight.bold,
            ),
          ).apply(
            bodyColor: Theme.of(context).colorScheme.fontColor,
          ),
          colorScheme: ColorScheme.fromSwatch(
            primarySwatch: colors.primary_app,
          ).copyWith(
            secondary: colors.darkIcon,
            brightness: Brightness.dark,
          ),
          checkboxTheme: CheckboxThemeData(
            fillColor: WidgetStateProperty.resolveWith<Color?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return null;
              }
              if (states.contains(WidgetState.selected)) {
                return colors.primary;
              }
              return null;
            }),
          ),
          radioTheme: RadioThemeData(
            fillColor: WidgetStateProperty.resolveWith<Color?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return null;
              }
              if (states.contains(WidgetState.selected)) {
                return colors.primary;
              }
              return null;
            }),
          ),
          switchTheme: SwitchThemeData(
            thumbColor: WidgetStateProperty.resolveWith<Color?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return null;
              }
              if (states.contains(WidgetState.selected)) {
                return colors.primary;
              }
              return null;
            }),
            trackColor: WidgetStateProperty.resolveWith<Color?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return null;
              }
              if (states.contains(WidgetState.selected)) {
                return colors.primary;
              }
              return null;
            }),
          ),
        ),
        themeMode: themeNotifier.getThemeMode(),
      );
    }
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

