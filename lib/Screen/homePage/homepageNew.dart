import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:websutility_unitedac/Helper/ApiBaseHelper.dart';
import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Helper/Constant.dart';
import 'package:websutility_unitedac/Provider/CategoryProvider.dart';
import 'package:websutility_unitedac/Screen/Dashboard/Dashboard.dart';
import 'package:websutility_unitedac/Screen/SQLiteData/SqliteData.dart';
import 'package:websutility_unitedac/Model/Section_Model.dart';
import 'package:websutility_unitedac/Provider/CartProvider.dart';
import 'package:websutility_unitedac/Provider/Search/SearchProvider.dart';
import 'package:websutility_unitedac/Provider/SettingProvider.dart';
import 'package:websutility_unitedac/Provider/UserProvider.dart';
import 'package:websutility_unitedac/Provider/systemProvider.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/MostLikeSection.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/SubCategory2.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/brandsListWidget.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/hideAppBarBottom.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/homePageDialog.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/horizontalCategoryList.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/section.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/slider.dart';
import 'package:websutility_unitedac/appConstants.dart';
import 'package:websutility_unitedac/cubits/brandsListCubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:version/version.dart';
import '../../Helper/String.dart';
import '../../Helper/routes.dart';
import '../../Provider/Favourite/FavoriteProvider.dart';
import '../../Provider/homePageProvider.dart';
import '../../widgets/desing.dart';
import '../Language/languageSettings.dart';
import '../../widgets/networkAvailablity.dart';
import '../../widgets/security.dart';
import '../../widgets/snackbar.dart';
import '../NoInterNetWidget/NoInterNet.dart';
import '../../AdService/AdService.dart';
import '../Profile/WhoAmI.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin<HomePage>, TickerProviderStateMixin {
  late AdHelper adHelper;
  late Animation buttonSqueezeanimation;
  late AnimationController buttonController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  var db = DatabaseHelper();
  final ScrollController _scrollBottomBarController = ScrollController();
  DateTime? currentBackPressTime;
  ApiBaseHelper apiBaseHelper = ApiBaseHelper();
  var SysCurrency = "usd";
  var SysLanguage = "";

  int count = 1, PreviousCat = 0, CurrentCat = 0, SelectedCat = -1;
  bool UpdateSubCat = true;
  List<Product>? CatSubList = [];
  String CatTitle = "", CurrentCatId = "";

  @override
  bool get wantKeepAlive => true;

  setStateNow() {
    setState(() {});
  }

  setSnackBarFunctionForCartMessage() {
    Future.delayed(const Duration(seconds: 6)).then(
      (value) {
        if (homePageSingleSellerMessage) {
          homePageSingleSellerMessage = false;
          showOverlay(
            getTranslated(context,
                'One of the product is out of stock, We are not able To Add In Cart'),
            context,
          );
        }
      },
    );
  }

  @override
  void initState() {

    WidgetsBinding.instance.addPostFrameCallback((_) {
      UserProvider user = Provider.of<UserProvider>(context, listen: false);

      SettingProvider setting =
          Provider.of<SettingProvider>(context, listen: false);
      user.setMobile(setting.mobile);
      user.setName(setting.userName);
      user.setEmail(setting.email);
      user.setProfilePic(setting.profileUrl);
      user.setLoginType(setting.loginType);
      //setUserData();
      Future.delayed(Duration.zero).then(
        (value) {
          callApi();
        },
      );

      buttonController = AnimationController(
        duration: const Duration(milliseconds: 2000),
        vsync: this,
      );

      buttonSqueezeanimation = Tween(
        begin: deviceWidth! * 0.7,
        end: 50.0,
      ).animate(
        CurvedAnimation(
          parent: buttonController,
          curve: const Interval(
            0.0,
            0.150,
          ),
        ),
      );
      setSnackBarFunctionForCartMessage();
      Future.delayed(Duration.zero).then(
        (value) {
          hideAppbarAndBottomBarOnScroll(
            _scrollBottomBarController,
            context,
          );
        },
      );
    });
    print("---- 98  initState , user : ");
    Future.delayed(Duration(seconds: 1200), () async {
      homeMainCategories();
    });

    adHelper = AdHelper(onAdLoaded: () {
      setState(() {}); // Update UI when the ad is loaded
    });
    adHelper.loadAllBannerAds();
    adHelper.loadBannerAd(1, AppConstants.BannerUnitId1, AdSize.banner);
    adHelper.loadBannerAd(2, AppConstants.BannerUnitId2, AdSize.largeBanner);
    adHelper.loadBannerAd(3, AppConstants.BannerUnitId3, AdSize.mediumRectangle);
    adHelper.loadBannerAd(4, AppConstants.BannerUnitId1, AdSize.fullBanner);
    adHelper.loadBannerAd(5, AppConstants.BannerUnitId2, AdSize.leaderboard);
    adHelper.loadInterstitialAd();

    super.initState();
  }

  UpdateCurrency(BuildContext context) {
    // if (SysCurrency == "usd") {
    Future.delayed(Duration(seconds: 00), () async {
      context
          .read<SystemProvider>()
          .getCurrency(curLng: getTranslated(context, 'CurrentLanguage'))
          .then((systemConfigData) async {
        setState(() {
          SysCurrency = systemConfigData;
          SysLanguage = getTranslated(context, 'CurrentLanguage');
        });
      });
    });
    // }
  }


  @override
  Widget build(BuildContext context) {
    super.build(context);
    if(SysLanguage != getTranslated(context, 'CurrentLanguage'))
      UpdateCurrency(context);

    print("186 , homepageNew.dart, adHelper.isBannerAdLoaded[1] : ${adHelper.isBannerAdLoaded[1]}");

    return Scaffold(
      key: _scaffoldKey,
      body: PopScope(
        canPop: !(currentBackPressTime == null ||
            DateTime.now().difference(currentBackPressTime!) >
                const Duration(seconds: 2)),
        onPopInvokedWithResult: (didPop, result) {
          if (Dashboard.dashboardScreenKey.currentState?.selBottom == 0) {
            DateTime now = DateTime.now();
            if (currentBackPressTime == null ||
                now.difference(currentBackPressTime!) >
                    const Duration(seconds: 2)) {
              currentBackPressTime = now;
              setSnackbar(
                  getTranslated(context, 'Press back again to Exit'), context);
              setState(() {});
            }
          }
        },
        child: Platform.isIOS
            ? SafeArea(
                child: isNetworkAvail
                    ? Padding(
                        padding: EdgeInsets.only(
                          top: context.watch<HomePageProvider>().getBars
                              ? 10
                              : 40,
                        ),
                        child: RefreshIndicator(
                          color: colors.primary,
                          key: _refreshIndicatorKey,
                          onRefresh: _refresh,
                          child: CustomScrollView(
                            physics: const BouncingScrollPhysics(),
                            controller: _scrollBottomBarController,
                            slivers: [
                              SliverPersistentHeader(
                                floating: false,
                                pinned: true,
                                delegate: SearchBarHeaderDelegate(),
                              ),
                              SliverToBoxAdapter(
                                child: homeMainCategories(),
                              ),
                              SliverToBoxAdapter(
                                child: PreviousCat == CurrentCat ?
                                Column(
                                  children: [
                                    //HorizontalCategoryList(),
                                    CustomSlider(adHelper: adHelper,),
                                    BrandsListWidget(adHelper: adHelper,),
                                    UpdateSubCat ? SizedBox(height: 0,) :
                                    SubCategory2(
                                      title: CatTitle,
                                      subList: CatSubList,
                                    ),
                                    (Platform.isAndroid || Platform.isIOS) &&
                                        adHelper.isBannerAdLoaded[1] == true ?
                                    Container(
                                      alignment: Alignment.center,
                                      margin: EdgeInsets.fromLTRB(0, 10, 0, 20),
                                      child: adHelper.getBannerAdWidget(1),
                                    ) : SizedBox.shrink(),

                                    (Platform.isAndroid || Platform.isIOS) &&
                                        adHelper.isBannerAdLoaded[2] == true ?
                                    Container(
                                      width: 0,
                                      height: 0,
                                      alignment: Alignment.center,
                                      margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
                                      child: adHelper.getBannerAdWidget(2),
                                    ) : SizedBox.shrink(),
                                    (Platform.isAndroid || Platform.isIOS) &&
                                        adHelper.isBannerAdLoaded[3] == true ?
                                    Container(
                                      width: 0,
                                      height: 0,
                                      alignment: Alignment.center,
                                      margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
                                      child: adHelper.getBannerAdWidget(3),
                                    ) : SizedBox.shrink(),

                                    Section(SysCurrency: SysCurrency, CategoryId: CurrentCatId,
                                        adHelpeR: adHelper),
                                    MostLikeSection(SysCurrency: SysCurrency,
                                      CategoryId: CurrentCatId,
                                      adHelpeR: adHelper,),

                                    (Platform.isAndroid || Platform.isIOS) &&
                                        adHelper.isBannerAdLoaded[4] == true ?
                                    Container(
                                      alignment: Alignment.center,
                                      margin: EdgeInsets.fromLTRB(0, 10, 0, 20),
                                      child: adHelper.getBannerAdWidget(4),
                                    ) : SizedBox.shrink(),

                                    (Platform.isAndroid || Platform.isIOS) &&
                                        adHelper.isBannerAdLoaded[5] == true ?
                                    Container(
                                      width: 0,
                                      height: 0,
                                      alignment: Alignment.center,
                                      margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
                                      child: adHelper.getBannerAdWidget(5),
                                    ) : SizedBox.shrink(),
                                  ],
                                ): homeShimmer(),
                              ),
                              // const SliverToBoxAdapter(
                              //   child: Column(
                              //     children: [
                              //       HorizontalCategoryList(),
                              //       CustomSlider(),
                              //       BrandsListWidget(),
                              //       Section(),
                              //       MostLikeSection(),
                              //     ],
                              //   ),
                              // )
                            ],
                          ),
                        ),
                      )
                    : NoInterNet(
                        buttonController: buttonController,
                        buttonSqueezeanimation: buttonSqueezeanimation,
                        setStateNoInternate: setStateNoInternate,
                      ),
              ):
              SafeArea(
                child: isNetworkAvail
                    ? Padding(
                        padding: EdgeInsets.only(
                          top: context.watch<HomePageProvider>().getBars
                              ? 10
                              : 40,
                        ),
                        child: NestedScrollView(
                          controller: _scrollBottomBarController,
                          headerSliverBuilder:
                              (BuildContext context, bool innerBoxIsScrolled) {
                            return [
                              SliverPersistentHeader(
                                delegate: SearchBarHeaderDelegate(),
                                floating: false,
                                pinned: true,
                              ),
                            ];
                          },
                          body: RefreshIndicator(
                            color: colors.primary, // Replace with your color
                            key: _refreshIndicatorKey,
                            onRefresh: _refresh,
                            child: CustomScrollView(
                              physics: const BouncingScrollPhysics(),
                              controller: _scrollBottomBarController,
                              slivers: [
                                SliverToBoxAdapter(
                                  child: PreviousCat == CurrentCat ?
                                  Column(
                                    children: [
                                      //HorizontalCategoryList(),
                                      Container(
                                        width: MediaQuery.of(context).size.width,
                                        height: 50,
                                        margin: EdgeInsets.fromLTRB(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                        10 : 0, 0, getTranslated(context, 'CurrentLanguage') == 'English' ? 0 : 10, 10),
                                        child: Text(getTranslated(context, "How may \nwe assist you ?"),
                                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600,
                                              color: Colors.black),),
                                      ),
                                      CustomSlider(adHelper: adHelper,),
                                      Container(
                                          width: MediaQuery.of(context).size.width,
                                          decoration: BoxDecoration(
                                              //color: Color.fromARGB(250, 92, 131, 229),
                                              borderRadius: BorderRadius.only(
                                                  topLeft: Radius.circular(30),
                                                  topRight: Radius.circular(30)
                                              )
                                          ),
                                          child: Column(
                                            children: <Widget>[
                                              BrandsListWidget(adHelper: adHelper,),
                                              SizedBox(height: 10,),
                                              HorizontalCategoryList(),
                                              //Section(SysCurrency: SysCurrency,),
                                              // MostLikeSection(),
                                            ],
                                          )
                                      )
                                    ],
                                  ): homeShimmer(),
                                ),
                                // const SliverToBoxAdapter(
                                //   child: Column(
                                //     children: [
                                //       HorizontalCategoryList(),
                                //       CustomSlider(),
                                //       BrandsListWidget(),
                                //       Section(),
                                //       MostLikeSection(),
                                //     ],
                                //   ),
                                // )
                              ],
                            ),

                            //child: ListView(
                            //   padding: EdgeInsets.zero,
                            //   children: const [
                            //     HorizontalCategoryList(),
                            //     CustomSlider(),
                            //     BrandsListWidget(),
                            //     Section(),
                            //     MostLikeSection(),
                            //   ],
                            // ),
                          ),
                        ),
                      )
                    : NoInterNet(
                        buttonController: buttonController,
                        buttonSqueezeanimation: buttonSqueezeanimation,
                        setStateNoInternate: setStateNoInternate,
                      ),
              ),
      ),

      floatingActionButtonLocation: CustomFABLocation(),
      floatingActionButton: FloatingActionButton(
        child: Image.asset('assets/images/png/WhatsApp_Icon.png', height: 60, width: 60,),
        backgroundColor: Colors.blueGrey.withOpacity(0.0),
        onPressed: () async {
          var whatsappAndroid =Uri.parse("whatsapp://send?phone=+966548737474&text=Hello sir, This is United AC Service, to improve our services, Star : 5");
          if (await launchUrl(whatsappAndroid)) {
            await launchUrl(whatsappAndroid);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("WhatsApp is not installed on the device"),
              ),
            );
          }
        },
      ),

    );
  }

  Widget homeMainCategories() {

    return Consumer<HomePageProvider>(
      builder: (context, categoryData, child) {
        print("---- 344  categoryData.catList.length : ${categoryData.catList.length}");
        return categoryData.catLoading
            ? SizedBox(
          width: double.infinity,
          child: Shimmer.fromColors(
            baseColor: Theme.of(context).colorScheme.simmerBase,
            highlightColor: Theme.of(context).colorScheme.simmerHigh,
            child: HorizontalCategoryList.catLoading(context),
          ),
        )
            : categoryData.catList.isEmpty
            ? Center(
            child: Text(
                getTranslated(context, 'CAT_IS_NOT_AVAILABLE_LBL'))
        ) :
        Container(
          height: 70,
          padding:
          const EdgeInsets.only(top: 15, left: 10, right: 10),
          child:
          ListView.builder(
            itemCount: categoryData.catList.length < 9
                ? categoryData.catList.length
                : 9,
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              print("homepageNew.dart   line  492 index : ${index} , categoryData.catList[index].name : ${categoryData.catList[index].name}");
              if(SelectedCat == -1) {
                int j = 0,
                    TotalCat = categoryData.catList.length < 9 ?
                    categoryData.catList.length : 9;
                CurrentCatId = "1";       //categoryData.catList[1].id!;
                CatTitle =
                (getTranslated(context, 'CurrentLanguage') == 'English'
                    ?
                categoryData.catList[1].name
                    :
                categoryData.catList[1].motherTongue == null ? "" :
                categoryData.catList[1].motherTongue)!;
                CatSubList?.clear();
                for (j = 1; j < TotalCat; j++) {
                  print("-- 420 -- homepageNew.dart , sub cate list : ${categoryData.catList[j].subList![0].catParentId}");
                  CatSubList!.addAll(
                      categoryData.catList[j].subList as Iterable<
                          Product>);
                }
                Future.delayed(Duration(seconds: 0), () async {
                  setState(() {
                    UpdateSubCat = false;
                    SelectedCat = 1;
                  });
                });
              }
              print("homepageNew.dart   line  497 CatSubList : ${CatSubList}");
              print("--------------  521 homepageNew.dart , -------------- CurrentCatId : ${CurrentCatId}");
              print("--------------  522 homepageNew.dart , -------------- UpdateSubCat : ${UpdateSubCat}");

              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 18),
                child: GestureDetector(
                  onTap: () async {
                    setState(() {
                      UpdateSubCat = true;
                      CurrentCat = index;
                      CatSubList = [];
                      SelectedCat = 1;
                    });
                    print("------- homepageNew.dart,  535 ,  UpdateSubCat : ${UpdateSubCat}}");
                    print("homepageNew.dart   line  532 index : ${index} , categoryData.catList[index].name : ${categoryData.catList[index].name}");
                    print("homepageNew.dart   line  533 index : ${index} , CurrentCat : ${CurrentCat}");
                    if(index == 0){
                      int j = 0,
                          TotalCat = categoryData.catList.length < 9 ?
                          categoryData.catList.length : 9;
                      setState(() {
                        CurrentCatId = "1";
                      });
                      for (j = 1; j < TotalCat; j++) {
                        CatTitle =
                        (getTranslated(context, 'CurrentLanguage') == 'English'
                            ?
                        categoryData.catList[1].name
                            :
                        categoryData.catList[1].motherTongue == null ? "" :
                        categoryData.catList[1].motherTongue)!;
                        CatSubList!.addAll(
                            categoryData.catList[j].subList as Iterable<
                                Product>);
                      }
                    }else {
                      setState(() {
                        CurrentCatId = categoryData.catList[index].id!;
                        CatTitle =
                        (getTranslated(context, 'CurrentLanguage') ==
                            'English' ?
                        categoryData.catList[index].name :
                        categoryData.catList[index].motherTongue == null
                            ? ""
                            :
                        categoryData.catList[index].motherTongue)!;
                      });
                      CatSubList!.addAll(
                          categoryData.catList[index].subList as Iterable<
                              Product>);
                    }
                    print("--------------  569 homepageNew.dart , -------------- CurrentCatId : ${CurrentCatId}");
                    Future.delayed(const Duration(seconds: 1)).then(
                            (_) async {
                          setState(() {
                            UpdateSubCat = false;
                          });
                          print("------- homepageNew.dart,  571 ,  UpdateSubCat : ${UpdateSubCat} , CurrentCatId : ${CurrentCatId}");
                        }
                    );

                    print("------- homepageNew.dart,  576 ,  CatSubList : ${CatSubList}, index : ${index}");


                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // ClipRRect(
                      //   borderRadius: BorderRadius.circular(
                      //       circularBorderRadius25),
                      //   child: DesignConfiguration
                      //       .getCacheNotworkImage(
                      //     boxFit: BoxFit.cover,
                      //     context: context,
                      //     heightvalue: 50.0,
                      //     widthvalue: 50.0,
                      //     placeHolderSize: 50,
                      //     imageurlString:
                      //     categoryData.catList[index].image!,
                      //   ),
                      // ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: SizedBox(
                          width: 65,
                          child:
                          Text(index == 0 ? getTranslated(context, 'All'):
                          getTranslated(context, 'CurrentLanguage') == 'English' ?
                          categoryData.catList[index].name! :
                          categoryData.catList[index].motherTongue == null ? "" :
                          categoryData.catList[index].motherTongue!,
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(
                              fontFamily: 'ubuntu',
                              color: CurrentCat == index ?
                              Theme.of(context).colorScheme.blue :
                              Theme.of(context).colorScheme.fontColor,
                              fontWeight: FontWeight.w600,
                              fontSize: textFontSize18,
                              decoration: CurrentCat == index ?
                              TextDecoration.underline : TextDecoration.none,
                            ),
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

  }

  Future<void> _refresh() {
    context.read<HomePageProvider>().catLoading = true;
    context.read<HomePageProvider>().secLoading = true;
    context.read<HomePageProvider>().sliderLoading = true;
    context.read<HomePageProvider>().mostLikeLoading = true;
    context.read<HomePageProvider>().offerLoading = true;
    context.read<HomePageProvider>().proIds.clear();
    context.read<HomePageProvider>().sliderList.clear();
    context.read<HomePageProvider>().offerImagesList.clear();
    context.read<CategoryProvider>().setCurSelected(0);
    context.read<HomePageProvider>().sectionList.clear();
    return callApi();
  }

  Future<void> callApi({bool isrefresh = true}) async {
    isNetworkAvail = await isNetworkAvailable();
    if (isNetworkAvail) {
      getSetting();
      context.read<BrandsListCubit>().getBrandsList();
      context.read<HomePageProvider>().getSliderImages();
      context.read<HomePageProvider>().getCategories(context);
      context.read<HomePageProvider>().getOfferImages();

      if (isrefresh) {
        context.read<HomePageProvider>().getSections(
              context: context,
            );
      }

      context.read<HomePageProvider>().getMostLikeProducts();
      context.read<HomePageProvider>().getMostFavouriteProducts();
    } else {
      if (mounted) {
        setState(
          () {
            isNetworkAvail = false;
          },
        );
      }
    }
    return;
  }

  void getSetting() {
    context
        .read<SystemProvider>()
        .getSystemSettings(userID: context.read<UserProvider>().userId)
        .then(
      (systemConfigData) async {
        if (!systemConfigData['error']) {
          //
          //Tag list from system API
          if (systemConfigData['tagList'] != null) {
            context.read<SearchProvider>().tagList =
                systemConfigData['tagList'];
          }
          //check whether app is under maintenance
          if (systemConfigData['isAppUnderMaintenance'] == '1') {
            HomePageDialog.showUnderMaintenanceDialog(context);
          }

          if (context.read<UserProvider>().userId != '') {
            context
                .read<UserProvider>()
                .setCartCount(systemConfigData['cartCount']);
            context
                .read<UserProvider>()
                .setBalance(systemConfigData['userBalance']);
            context
                .read<UserProvider>()
                .setPincode(systemConfigData['pinCode']);

            if (systemConfigData['referCode'] == null ||
                systemConfigData['referCode'] == '' ||
                systemConfigData['referCode']!.isEmpty) {
              generateReferral();
            } else {
              context
                  .read<UserProvider>()
                  .setReferCode(systemConfigData['referCode']);
              context
                  .read<SettingProvider>()
                  .setPrefrence(REFERCODE, systemConfigData['referCode']);
            }

            context.read<HomePageProvider>().getFav(context);
            context
                .read<CartProvider>()
                .getUserCart(save: '0', context: context);
          } else {
            context.read<CartProvider>().getUserOfflineCart(context);
            _getOffFav();
          }
          if (systemConfigData['isVersionSystemOn'] == '1') {
            String? androidVersion = systemConfigData['androidVersion'];
            String? iOSVersion = systemConfigData['iOSVersion'];

            PackageInfo packageInfo = await PackageInfo.fromPlatform();

            String version = packageInfo.version;

            final Version currentVersion = Version.parse(version);
            final Version latestVersionAnd = Version.parse(androidVersion!);
            final Version latestVersionIos = Version.parse(iOSVersion!);

            if ((Platform.isAndroid && latestVersionAnd > currentVersion) ||
                (Platform.isIOS && latestVersionIos > currentVersion)) {
              HomePageDialog.showAppUpdateDialog(context);
            }
          }
          setState(() {});
        } else {
          setSnackbar(systemConfigData['message']!, context);
        }
      },
    ).onError(
      (error, stackTrace) {
        print("742 , homepageNew.dart, error : ${error.toString()}");
        //setSnackbar(error.toString(), context);
      },
    );
  }

/*  Future<void>? getDialogForClearCart() {
    HomePageDialog.clearYouCartDialog(context);
    return null;
  }*/

  Future<void> _getOffFav() async {
    if (context.read<UserProvider>().userId == '') {
      List<String>? proIds = (await db.getFav())!;
      if (proIds.isNotEmpty) {
        isNetworkAvail = await isNetworkAvailable();

        if (isNetworkAvail) {
          try {
            var parameter = {'product_ids': proIds.join(',')};

            Response response =
                await post(getProductApi, body: parameter, headers: headers)
                    .timeout(const Duration(seconds: timeOut));

            var getdata = json.decode(response.body);
            bool error = getdata['error'];
            if (!error) {
              var data = getdata['data'];

              List<Product> tempList =
                  (data as List).map((data) => Product.fromJson(data)).toList();

              context.read<FavoriteProvider>().setFavlist(tempList);
            }
            if (mounted) {
              setState(() {
                context.read<FavoriteProvider>().setLoading(false);
              });
            }
          } on TimeoutException catch (_) {
            setSnackbar(getTranslated(context, 'somethingMSg'), context);
            context.read<FavoriteProvider>().setLoading(false);
          }
        } else {
          if (mounted) {
            setState(() {
              isNetworkAvail = false;
              context.read<FavoriteProvider>().setLoading(false);
            });
          }
        }
      } else {
        context.read<FavoriteProvider>().setFavlist([]);
        setState(() {
          context.read<FavoriteProvider>().setLoading(false);
        });
      }
    }
  }

  final _chars =
      'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
  final Random _rnd = Random();

  String getRandomString(int length) => String.fromCharCodes(Iterable.generate(
      length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))));

  Future<void> generateReferral() async {
    String refer = getRandomString(8);

    Map parameter = {
      REFERCODE: refer,
    };

    apiBaseHelper.postAPICall(validateReferalApi, parameter).then(
      (getdata) {
        bool error = getdata['error'];
        if (!error) {
          context.read<UserProvider>().setReferCode(refer);
          context.read<SettingProvider>().setPrefrence(REFERCODE, refer);

          Map parameter = {
            // USER_ID: context.read<UserProvider>().userId,
            REFERCODE: refer,
          };

          apiBaseHelper.postAPICall(getUpdateUserApi, parameter);
        } else {
          if (count < 5) generateReferral();
          count++;
        }

        context.read<HomePageProvider>().secLoading = false;
      },
      onError: (error) {
        setSnackbar(error.toString(), context);
        context.read<HomePageProvider>().secLoading = false;
      },
    );
  }

  Widget homeShimmer() {
    Future.delayed(const Duration(seconds: 1)).then(
            (_) async {
          setState(() {
            PreviousCat = CurrentCat;
          });
        }
    );

    return SizedBox(
      width: double.infinity,
      child: Shimmer.fromColors(
        baseColor: Theme.of(context).colorScheme.simmerBase,
        highlightColor: Theme.of(context).colorScheme.simmerHigh,
        child: SingleChildScrollView(
            child: Column(
          children: [
            HorizontalCategoryList.catLoading(context),
            sliderLoading(),
            Section.sectionLoadingShimmer(context),
          ],
        )),
      ),
    );
  }

  Widget sliderLoading() {
    double width = deviceWidth!;
    double height = width / 2;
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.simmerBase,
      highlightColor: Theme.of(context).colorScheme.simmerHigh,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        width: double.infinity,
        height: height,
        color: Theme.of(context).colorScheme.white,
      ),
    );
  }

  setStateNoInternate() async {
    context.read<HomePageProvider>().catLoading = true;
    context.read<HomePageProvider>().secLoading = true;
    context.read<HomePageProvider>().offerLoading = true;
    context.read<HomePageProvider>().mostLikeLoading = true;
    context.read<HomePageProvider>().sliderLoading = true;
    _playAnimation();

    Future.delayed(const Duration(seconds: 2)).then(
      (_) async {
        isNetworkAvail = await isNetworkAvailable();
        if (isNetworkAvail) {
          if (mounted) {
            setState(
              () {
                isNetworkAvail = true;
              },
            );
          }
          callApi();
        } else {
          await buttonController.reverse();
          if (mounted) setState(() {});
        }
      },
    );
  }

  Future<void> _playAnimation() async {
    try {
      await buttonController.forward();
    } on TickerCanceled {}
  }

  @override
  void dispose() {
    _scrollBottomBarController.removeListener(() {});
    super.dispose();
  }
}

class SearchBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        10,
        0,
        10,
        0,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.white,
              borderRadius: BorderRadius.circular(circularBorderRadius10),
              border: Border.all(
                color: Theme.of(context).colorScheme.fontColor.withOpacity(0.2),
              )),
          padding: const EdgeInsetsDirectional.only(start: 10, end: 10),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  child: Row(children: [
                    SvgPicture.asset(
                      DesignConfiguration.setSvgPath('homepage_search'),
                      height: 15,
                      width: 15,
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 15),
                      child: Text(getTranslated(context, 'searchHint'),
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                                color: Theme.of(context).colorScheme.lightBlack,
                                fontSize: textFontSize12,
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.normal,
                              )),
                    )
                  ]),
                  onTap: () {
                    Routes.navigateToSearchScreen(context);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: InkWell(
                  onTap: () {
                    context.read<HomePageProvider>().setMicClickBtn(true);
                    Routes.navigateToSearchScreen(context);
                  },
                  child: SvgPicture.asset(
                    DesignConfiguration.setSvgPath('voice_search'),
                    height: 25,
                    width: 25,
                    colorFilter: ColorFilter.mode(
                        Theme.of(context).colorScheme.lightBlack,
                        BlendMode.srcIn),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  double get maxExtent => 50;

  @override
  double get minExtent => 50;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}

class CustomFABLocation extends FloatingActionButtonLocation {
  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final double fabX = scaffoldGeometry.scaffoldSize.width - 65; // From right
    final double fabY = scaffoldGeometry.scaffoldSize.height - 60; // From bottom
    return Offset(fabX, fabY);
  }
}
