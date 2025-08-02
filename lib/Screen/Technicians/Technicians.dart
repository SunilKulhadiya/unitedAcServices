import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Helper/Constant.dart';
import 'package:websutility_unitedac/Model/Technicial_Model.dart';
import 'package:websutility_unitedac/Provider/UserProvider.dart';
import 'package:websutility_unitedac/Screen/Technicians/TechniciansListWidget.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../../Helper/String.dart';
import '../../Provider/explore_provider.dart';
import '../../Provider/productListProvider.dart';
import '../../widgets/ButtonDesing.dart';
import '../../widgets/appBar.dart';
import '../../widgets/desing.dart';
import '../../widgets/simmerEffect.dart';
import '../Language/languageSettings.dart';
import '../../widgets/networkAvailablity.dart';
import '../../widgets/snackbar.dart';
import '../NoInterNetWidget/NoInterNet.dart';
import '../Product_Detail/Widget/commanFiledsofProduct.dart';

class Technicians extends StatefulWidget {
  const Technicians({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _Technicians();
}

String? totalProduct;
bool isProgress = false;
final List<TextEditingController> controllerText = [];
RangeValues? currentRangeValues;

class _Technicians extends State<Technicians> with TickerProviderStateMixin {
  bool _isLoading = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<TechnicianModel> productList = [];

//  List<Product> tempList = [];
  String sortBy = '', orderBy = 'DESC';
  int offset = 0;
  int total = 0;

  bool isLoadingmore = true;
  ScrollController controller = ScrollController();
  List filterList = [];
  String minPrice = '0', maxPrice = '0';
  List<String>? attnameList;
  List<String>? attsubList;
  List<String>? attListId;
  List<String> selectedId = [];
  bool _isFirstLoad = true;
  String selId = '';
  Animation? buttonSqueezeanimation;
  AnimationController? buttonController;
  bool listType = true;

  List<String>? tagList = [];
  ChoiceChip? tagChip, choiceChip;

  AnimationController? _animationController;
  AnimationController? _animationController1;

  late AnimationController listViewIconController;

  late StateSetter setStater;
  String query = '';
  String lastWords = '';
  String lastStatus = '';
  FocusNode searchFocusNode = FocusNode();
  Timer? _debounce;
  bool _hasSpeech = false;
  double level = 0.0;
  double minSoundLevel = 50000;
  double maxSoundLevel = -50000;
  final SpeechToText speech = SpeechToText();
  final TextEditingController searchController = TextEditingController();
  bool notificationisnodata = false;
  List<LocaleName> _localeNames = [];
  String _currentLocaleId = '';

  @override
  void initState() {
    super.initState();
    print(
        "66666666666666666----------6666666666666666666666666666666666666666666666666666666");
    getTechnicians('0');
    //print("--------- title : ${widget.name}");
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print(
          "66666666666666666----------ProductList.dart, productList.isEmpty : ${productList.length}");
      offset = 0;
      controller.addListener(_scrollListener);
      searchController.addListener(
            () {
          if (searchController.text.isEmpty) {
            print(
                ">>>>>>>> 66666666666666666----------ProductList.dart, productList.isEmpty : ${productList.length}");
            setState(() {
              query = '';
              offset = 0;
              isLoadingmore = true;
              getTechnicians('0');
            });
          } else {
            print(
                "????????????  66666666666666666----------ProductList.dart, productList.isEmpty : ${productList.length}");

            query = searchController.text;
            offset = 0;
            notificationisnodata = false;

            if (query.trim().isNotEmpty) {
              if (_debounce?.isActive ?? false) _debounce!.cancel();
              _debounce = Timer(
                const Duration(milliseconds: 500),
                    () {
                  if (query.trim().isNotEmpty) {
                    isLoadingmore = true;
                    offset = 0;
                    getTechnicians('0');
                  }
                },
              );
            }
          }
          ScaffoldMessenger.of(context).clearSnackBars();
        },
      );
      print("5555555555555555 --------- _isLoading : ${_isLoading}");
      getTechnicians('0');
    });
    //print("7777777777777777777777777777 --------- _isLoading : ${_isLoading}");

    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200));
    _animationController1 = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200));

    listViewIconController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));

    buttonController = AnimationController(
        duration: const Duration(milliseconds: 2000), vsync: this);

    buttonSqueezeanimation = Tween(
      begin: deviceWidth! * 0.7,
      end: 50.0,
    ).animate(CurvedAnimation(
      parent: buttonController!,
      curve: const Interval(
        0.0,
        0.150,
      ),
    ));
  }

  _scrollListener() {
    if (controller.offset >= controller.position.maxScrollExtent &&
        !controller.position.outOfRange) {
      if (mounted) {
        if (mounted) {
          setState(
                () {
              isLoadingmore = true;
              if (offset < total) getTechnicians('0');
            },
          );
        }
      }
    }
  }

  @override
  void dispose() {
    //print("888888888888888888 --------- _isLoading : ${_isLoading}");
    buttonController!.dispose();
    _animationController!.dispose();
    _animationController1!.dispose();
    listViewIconController.dispose();
    controller.removeListener(() {});
    searchController.dispose();

    super.dispose();
  }

  Future<void> _playAnimation() async {
    try {
      await buttonController!.forward();
    } on TickerCanceled {}
  }

  setStateNow() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: getAppBar(
      //   getTranslated(context, "Technicians"),
      //   context,
      //   setStateNow,
      // ),
      key: _scaffoldKey,
      body: isNetworkAvail
          ? Stack(
        children: <Widget>[
          _showForm(),
          DesignConfiguration.showCircularProgress(
            isProgress,
            colors.primary,
          ),
        ],
      )
          : NoInterNet(
        setStateNoInternate: setStateNoInternate,
        buttonSqueezeanimation: buttonSqueezeanimation,
        buttonController: buttonController,
      ),
    );
  }

  setStateNoInternate() async {
    _playAnimation();
    Future.delayed(const Duration(seconds: 2)).then(
          (_) async {
        isNetworkAvail = await isNetworkAvailable();
        if (isNetworkAvail) {
          //print("33333333333>>>>>>>>>>>>>>>>>>>>>>>>>>>>>----------ProductList.dart, isNetworkAvail : ${isNetworkAvail}");
          offset = 0;
          total = 0;
          getTechnicians('0');
        } else {
          await buttonController!.reverse();
          if (mounted) {
            setState(
                  () {},
            );
          }
        }
      },
    );
  }

  void getTechnicians(String top) {
    if (mounted) {
      setState(
            () {
          if (searchController.hasListeners &&
              searchController.text.isNotEmpty) {
            _isLoading = true;
          }
        },
      );
    }

    Map parameter = {
      SEARCH: query.trim(),
      LIMIT: perPage.toString(),
      OFFSET: offset.toString(),
      TOP_RETAED: top,
    };
    if (context.read<UserProvider>().userId != '') {
      parameter[USER_ID] = context.read<UserProvider>().userId!;
    }

    if (currentRangeValues != null &&
        currentRangeValues!.start.round().toString() != '0') {
      parameter[MINPRICE] = currentRangeValues!.start.round().toString();
    }

    if (currentRangeValues != null &&
        currentRangeValues!.end.round().toString() != '0') {
      parameter[MAXPRICE] = currentRangeValues!.end.round().toString();
    }
    print("305 ,------Technicians.dart, parameter : ${parameter}");
    context.read<ProductListProvider>().setTechnicianListParameter(parameter);

    Future.delayed(Duration.zero).then((value) =>
        context.read<ProductListProvider>().getTechnicianList().then(
              (value) async {
            print("310 ,------Technicians.dart, value : ${value}");
            bool error = value['error'];
            String? msg = value['message'];

            if (offset == 0) notificationisnodata = error;
            if (!error) {
              var data = value['data'];
              if (data.isNotEmpty) {
                List<TechnicianModel> tempList = (data as List)
                    .map((data) => TechnicianModel.fromJson(data))
                    .toList();
                print("342 ----- Technicians.dart, tempList : ${tempList}");

                getAvailVarient(tempList);
              } else {
                print(
                    "-11111111111111---------->>>>>>>>>> ProductList.dart, Line 371, msg : ${msg}");
                if (msg != 'Products Not Found !') setSnackbar(msg!, context);

              }
              print("360 ,------Technicians.dart, value : ${value}");
              isLoadingmore = false;
            } else {
              print(
                  "-222222222222222222222---------->>>>>>>>>> ProductList.dart, Line 378, msg : ${msg}");
              if (msg != 'Products Not Found !') {
                setSnackbar(msg!, context);
                notificationisnodata = true;
              }
              print("369 ,------Technicians.dart, value : ${value}");
              isLoadingmore = false;
            }

            print("373 ,------Technicians.dart, value : ${value}");
            setState(
                  () {
                _isLoading = false;
              },
            );
          },
        ),
    );
  }

  void getAvailVarient(List<TechnicianModel> tempList) {
    productList = [];
    productList.addAll(tempList);
    isLoadingmore = false;
    offset = offset + perPage;
    print("404 , Technicians.dart , Technicians : ${productList}");
    setState(() {
      _isLoading = false;
    });
  }

  void sortDialog() {
    showModalBottomSheet(
      backgroundColor: Theme.of(context).colorScheme.white,
      context: context,
      enableDrag: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(circularBorderRadius25),
          topRight: Radius.circular(circularBorderRadius25),
        ),
      ),
      builder: (builder) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 19.0,
                        bottom: 16.0,
                      ),
                      child: Text(
                        getTranslated(context, 'SORT_BY'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.fontColor,
                          fontSize: textFontSize18,
                        ),
                      ),
                    ),
                  ),
                  getDivider(3, context),
                  InkWell(
                    onTap: () {
                      sortBy = '';
                      orderBy = 'DESC';
                      if (mounted) {
                        setState(
                              () {
                            _isLoading = true;
                            total = 0;
                            offset = 0;
                            productList.clear();
                          },
                        );
                      }
                      getTechnicians('1');
                      Navigator.pop(context, 'option 1');
                    },
                    child: Container(
                      width: deviceWidth,
                      color: sortBy == ''
                          ? colors.primary
                          : Theme.of(context).colorScheme.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      child: Text(
                        getTranslated(context, 'TOP_RATED'),
                        style: TextStyle(
                          color: sortBy == ''
                              ? Theme.of(context).colorScheme.white
                              : Theme.of(context).colorScheme.fontColor,
                          fontSize: textFontSize16,
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    child: Container(
                      width: deviceWidth,
                      color: sortBy == 'p.date_added' && orderBy == 'DESC'
                          ? colors.primary
                          : Theme.of(context).colorScheme.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      child: Text(
                        getTranslated(context, 'F_NEWEST'),
                        style: TextStyle(
                          color: sortBy == 'p.date_added' && orderBy == 'DESC'
                              ? Theme.of(context).colorScheme.white
                              : Theme.of(context).colorScheme.fontColor,
                          fontSize: textFontSize16,
                        ),
                      ),
                    ),
                    onTap: () {
                      sortBy = 'p.date_added';
                      orderBy = 'DESC';
                      if (mounted) {
                        setState(
                              () {
                            _isLoading = true;
                            total = 0;
                            offset = 0;
                            productList.clear();
                          },
                        );
                      }
                      getTechnicians('0');
                      Navigator.pop(context, 'option 1');
                    },
                  ),
                  InkWell(
                    child: Container(
                      width: deviceWidth,
                      color: sortBy == 'p.date_added' && orderBy == 'ASC'
                          ? colors.primary
                          : Theme.of(context).colorScheme.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      child: Text(
                        getTranslated(context, 'F_OLDEST'),
                        style: TextStyle(
                          color: sortBy == 'p.date_added' && orderBy == 'ASC'
                              ? Theme.of(context).colorScheme.white
                              : Theme.of(context).colorScheme.fontColor,
                          fontSize: textFontSize16,
                        ),
                      ),
                    ),
                    onTap: () {
                      sortBy = 'p.date_added';
                      orderBy = 'ASC';
                      if (mounted) {
                        setState(
                              () {
                            _isLoading = true;
                            total = 0;
                            offset = 0;
                            productList.clear();
                          },
                        );
                      }
                      getTechnicians('0');
                      Navigator.pop(context, 'option 2');
                    },
                  ),
                  InkWell(
                    child: Container(
                      width: deviceWidth,
                      color: sortBy == 'pv.price' && orderBy == 'ASC'
                          ? colors.primary
                          : Theme.of(context).colorScheme.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      child: Text(
                        getTranslated(context, 'F_LOW'),
                        style: TextStyle(
                          color: sortBy == 'pv.price' && orderBy == 'ASC'
                              ? Theme.of(context).colorScheme.white
                              : Theme.of(context).colorScheme.fontColor,
                          fontSize: textFontSize16,
                        ),
                      ),
                    ),
                    onTap: () {
                      sortBy = 'pv.price';
                      orderBy = 'ASC';
                      if (mounted) {
                        setState(
                              () {
                            _isLoading = true;
                            total = 0;
                            offset = 0;
                            productList.clear();
                          },
                        );
                      }
                      getTechnicians('0');
                      Navigator.pop(context, 'option 3');
                    },
                  ),
                  InkWell(
                    child: Container(
                      width: deviceWidth,
                      color: sortBy == 'pv.price' && orderBy == 'DESC'
                          ? colors.primary
                          : Theme.of(context).colorScheme.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      child: Text(
                        getTranslated(context, 'F_HIGH'),
                        style: TextStyle(
                          color: sortBy == 'pv.price' && orderBy == 'DESC'
                              ? Theme.of(context).colorScheme.white
                              : Theme.of(context).colorScheme.fontColor,
                          fontSize: textFontSize16,
                        ),
                      ),
                    ),
                    onTap: () {
                      sortBy = 'pv.price';
                      orderBy = 'DESC';
                      if (mounted) {
                        setState(
                              () {
                            _isLoading = true;
                            total = 0;
                            offset = 0;
                            productList.clear();
                          },
                        );
                      }
                      getTechnicians('0');
                      Navigator.pop(context, 'option 4');
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  _showForm() {
    print("626 ---Technicians.dart, Tech : ${productList.isEmpty}, ${notificationisnodata}");
    print("627 ---Technicians.dart, View : ${context.watch<ExploreProvider>().getCurrentView}");

    return Column(
      children: [
        Container(
          color: Theme.of(context).colorScheme.white,
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Container(
                  color: Theme.of(context).colorScheme.white,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius:
                        BorderRadius.circular(circularBorderRadius25),
                      ),
                      height: 44,
                      child: TextField(
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.fontColor,
                          fontWeight: FontWeight.normal,
                        ),
                        controller: searchController,
                        autofocus: false,
                        focusNode: searchFocusNode,
                        enabled: true,
                        textAlign: TextAlign.left,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Theme.of(context).colorScheme.gray),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(circularBorderRadius10),
                            ),
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.transparent),
                            borderRadius: BorderRadius.all(
                              Radius.circular(circularBorderRadius10),
                            ),
                          ),
                          contentPadding:
                          const EdgeInsets.fromLTRB(15.0, 5.0, 0, 5.0),
                          border: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.transparent),
                            borderRadius: BorderRadius.all(
                              Radius.circular(circularBorderRadius10),
                            ),
                          ),
                          fillColor: Theme.of(context).colorScheme.lightWhite,
                          filled: true,
                          isDense: true,
                          hintText: getTranslated(context, 'searchHint'),
                          hintStyle: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                            color: Theme.of(context).colorScheme.fontColor,
                            fontSize: textFontSize15,
                            fontWeight: FontWeight.w400,
                            fontStyle: FontStyle.normal,
                          ),
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(15.0),
                            child: Icon(Icons.search),
                          ),
                          suffixIcon: searchController.text != ''
                              ? IconButton(
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              searchController.text = '';
                              query = '';
                              offset = 0;
                              isLoadingmore = true;
                              setState(() {});
                            },
                            icon: const Icon(
                              Icons.close,
                              color: colors.primary,
                            ),
                          )
                              : InkWell(
                            child: const Icon(
                              Icons.mic,
                              color: colors.primary,
                            ),
                            onTap: () {
                              lastWords = '';
                              if (!_hasSpeech) {
                                initSpeechState();
                              } else {
                                showSpeechDialog();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // if (widget.fromSeller!) const SizedBox() else _tags(),
              // sortAndFilterOption(),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const ShimmerEffect()
              : productList.isEmpty || notificationisnodata
              ? DesignConfiguration.getNoItem(context)
              : context.watch<ExploreProvider>().getCurrentView !=
              'GridView'
              ? NotificationListener<OverscrollIndicatorNotification>(
            onNotification: (overscroll) {
              overscroll.disallowIndicator();
              //print("??????????????? 44444444444444----------ProductList.dart, productList.isEmpty : ${productList.length}");
              return true;
            },
            child: ListView.builder(
              controller: controller,
              shrinkWrap: true,
              itemCount: (offset < total)
                  ? productList.length + 1
                  : productList.length,
              physics: const AlwaysScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                print("765 ---ProductList.dart, productList : ${productList[index].Image}");
                return (index == productList.length &&
                    isLoadingmore)
                    ? const SingleItemSimmer()
                    : TechniciansListWidget(
                  index: index,
                  productList: productList,
                  length: productList.length,
                  setState: setStateNow,
                );
              },
            ),
          )
              : NotificationListener<OverscrollIndicatorNotification>(
            onNotification: (overscroll) {
              overscroll.disallowIndicator();
              return true;
            },
            child: Text (""),
            // GridView.count(
            //   padding: const EdgeInsetsDirectional.only(top: 5),
            //   crossAxisCount: 2,
            //   controller: controller,
            //   childAspectRatio: 0.6,
            //   physics: const AlwaysScrollableScrollPhysics(),
            //   children: List.generate(
            //     (offset < total)
            //         ? productList.length + 1
            //         : productList.length,
            //     (index) {
            //       return (index == productList.length &&
            //               isLoadingmore)
            //           ? const SimmerSingleProduct()
            //           : GridViewProductListWidget(
            //               pad: index % 2 == 0 ? true : false,
            //               index: index,
            //               productList: productList,
            //               setState: setStateNow,
            //             );
            //     },
            //   ),
            // ),
          ),
        ),
      ],
    );
  }

  // Widget _tags() {
  //   if (!widget.tag!) {
  //     if (tagList != null && tagList!.isNotEmpty) {
  //       List<Widget> chips = [];
  //       for (int i = 0; i < tagList!.length; i++) {
  //         tagChip = ChoiceChip(
  //           selected: false,
  //           label: Text(tagList![i],
  //               style: TextStyle(color: Theme.of(context).colorScheme.white)),
  //           backgroundColor: colors.primary,
  //           materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  //           shape: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.all(
  //               Radius.circular(
  //                 circularBorderRadius25,
  //               ),
  //             ),
  //           ),
  //           onSelected: (bool selected) {
  //             if (mounted) {
  //               Navigator.push(
  //                   context,
  //                   CupertinoPageRoute(
  //                     builder: (context) => ProductList(
  //                       name: tagList![i],
  //                       tag: true,
  //                       fromSeller: false,
  //                     ),
  //                   ));
  //             }
  //           },
  //         );
  //
  //         chips.add(Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 5),
  //             child: tagChip));
  //       }
  //
  //       return Container(
  //         height: 50,
  //         padding: const EdgeInsets.only(bottom: 8.0),
  //         child: ListView(
  //           scrollDirection: Axis.horizontal,
  //           shrinkWrap: true,
  //           children: chips,
  //         ),
  //       );
  //     } else {
  //       return const SizedBox();
  //     }
  //   } else {
  //     return const SizedBox();
  //   }
  // }

  sortAndFilterOption() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.0),
      child: Container(
        color: Theme.of(context).colorScheme.white,
        height: 45,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 20),
                child: GestureDetector(
                  onTap: sortDialog,
                  child: Row(
                    children: [
                      Text(
                        getTranslated(context, 'SORT_BY'),
                        style: const TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.normal,
                          fontSize: textFontSize12,
                        ),
                        textAlign: TextAlign.start,
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_sharp,
                        size: 16,
                      )
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: 3.0,
                    ),
                    child: InkWell(
                      child: AnimatedIcon(
                        textDirection: TextDirection.ltr,
                        icon: AnimatedIcons.list_view,
                        progress: listViewIconController,
                      ),
                      onTap: () {
                        if (productList.isNotEmpty) {
                          if (context.read<ExploreProvider>().view ==
                              'ListView') {
                            context
                                .read<ExploreProvider>()
                                .changeViewTo('GridView');
                          } else {
                            context
                                .read<ExploreProvider>()
                                .changeViewTo('ListView');
                          }
                        }
                        context.read<ExploreProvider>().view == 'ListView'
                            ? listViewIconController.forward()
                            : listViewIconController.reverse();
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  const Text(' | '),
                  GestureDetector(
                    onTap: () {
                      if (filterList.isNotEmpty) {
                        filterDialog();
                      } else {
                        print(
                            "-33333333333333--------->>>>>>>>>> ProductList.dart, Line 954, msg : ${getTranslated(context, 'noItem')}");

                        setSnackbar(getTranslated(context, 'noItem'), context);
                      }
                    },
                    child: Row(
                      children: [
                        const Icon(
                          Icons.filter_alt_outlined,
                        ),
                        Text(
                          getTranslated(context, 'FILTER'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.fontColor,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> initSpeechState() async {
    var hasSpeech = await speech.initialize(
        onError: errorListener,
        onStatus: statusListener,
        debugLogging: false,
        finalTimeout: const Duration(milliseconds: 0));
    if (hasSpeech) {
      _localeNames = await speech.locales();

      var systemLocale = await speech.systemLocale();
      _currentLocaleId = systemLocale?.localeId ?? '';
    }

    if (!mounted) return;

    setState(() {
      _hasSpeech = hasSpeech;
    });
    if (hasSpeech) showSpeechDialog();
  }

  void cancelListening() {
    speech.cancel();
    setStater(() {
      level = 0.0;
    });
  }

  void resultListener(SpeechRecognitionResult result) {
    setStater(() {
      lastWords = result.recognizedWords;
      query = lastWords.replaceAll(' ', '');
    });

    if (result.finalResult) {
      Future.delayed(const Duration(seconds: 1)).then(
            (_) async {
          clearAll();

          searchController.text = lastWords;
          searchController.selection = TextSelection.fromPosition(
              TextPosition(offset: searchController.text.length));

          setState(() {});
          Navigator.of(context).pop();
        },
      );
    }
  }

  clearAll() {
    setState(() {
      query = searchController.text;
      offset = 0;
      isLoadingmore = true;
      productList.clear();
    });
  }

  void errorListener(SpeechRecognitionError error) {
    setState(() {
      print(
          "-44444444444444444--------->>>>>>>>>> ProductList.dart, Line 1043, msg : ${error.errorMsg}");

      setSnackbar(error.errorMsg, context);
    });
  }

  void statusListener(String status) {
    setStater(() {
      lastStatus = status;
    });
  }

  void startListening() {
    lastWords = '';
    speech.listen(
        onResult: resultListener,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        localeId: _currentLocaleId,
        onSoundLevelChange: soundLevelListener,
        cancelOnError: true,
        listenMode: ListenMode.confirmation);
    setStater(() {});
  }

  void soundLevelListener(double level) {
    minSoundLevel = min(minSoundLevel, level);
    maxSoundLevel = max(maxSoundLevel, level);

    setStater(() {
      this.level = level;
    });
  }

  void stopListening() {
    speech.stop();
    setStater(() {
      level = 0.0;
    });
  }

  showSpeechDialog() {
    return DesignConfiguration.dialogAnimate(
      context,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setStater1) {
          setStater = setStater1;
          return AlertDialog(
            backgroundColor: Theme.of(context).colorScheme.lightWhite,
            title: Text(
              getTranslated(context, 'SEarchHint'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(color: Theme.of(context).colorScheme.fontColor),
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                          blurRadius: .26,
                          spreadRadius: level * 1.5,
                          color: Theme.of(context)
                              .colorScheme
                              .black
                              .withOpacity(.05))
                    ],
                    color: Theme.of(context).colorScheme.white,
                    borderRadius: const BorderRadius.all(
                        Radius.circular(circularBorderRadius50)),
                  ),
                  child: IconButton(
                      icon: const Icon(
                        Icons.mic,
                        color: colors.primary,
                      ),
                      onPressed: () {
                        if (!_hasSpeech) {
                          initSpeechState();
                        } else {
                          !_hasSpeech || speech.isListening
                              ? null
                              : startListening();
                        }
                      }),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(lastWords),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  color:
                  Theme.of(context).colorScheme.fontColor.withOpacity(0.1),
                  child: Center(
                    child: speech.isListening
                        ? Text(
                      getTranslated(context, "I'm listening..."),
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall!
                          .copyWith(
                          color:
                          Theme.of(context).colorScheme.fontColor,
                          fontWeight: FontWeight.bold),
                    )
                        : Text(
                      getTranslated(context, 'Not listening'),
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall!
                          .copyWith(
                        color:
                        Theme.of(context).colorScheme.fontColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void filterDialog() {
    showModalBottomSheet(
      context: context,
      enableDrag: false,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(circularBorderRadius10),
      ),
      builder: (builder) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 30.0),
                  child: AppBar(
                    title: Text(
                      getTranslated(context, 'FILTER'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.fontColor,
                      ),
                    ),
                    centerTitle: true,
                    elevation: 5,
                    backgroundColor: Theme.of(context).colorScheme.white,
                    leading: Builder(
                      builder: (BuildContext context) {
                        return Container(
                          margin: const EdgeInsets.all(10),
                          child: InkWell(
                            borderRadius:
                            BorderRadius.circular(circularBorderRadius4),
                            onTap: () => Navigator.of(context).pop(),
                            child: const Padding(
                              padding: EdgeInsetsDirectional.only(end: 4.0),
                              child: Icon(
                                Icons.arrow_back_ios_rounded,
                                color: colors.primary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    color: Theme.of(context).colorScheme.lightWhite,
                    padding: const EdgeInsetsDirectional.only(
                      start: 7.0,
                      end: 7.0,
                      top: 7.0,
                    ),
                    child: filterList != null
                        ? ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      padding:
                      const EdgeInsetsDirectional.only(top: 10.0),
                      itemCount: filterList.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Column(
                            children: [
                              if (currentRangeValues != null)
                                SizedBox(
                                  width: deviceWidth,
                                  child: Card(
                                    elevation: 0,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        "${getTranslated(context, 'Price Range')} ($CUR_CURRENCY${currentRangeValues!.start.round().toString()} - $CUR_CURRENCY${currentRangeValues!.end.round().toString()})",
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .lightBlack,
                                            fontWeight:
                                            FontWeight.normal),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              currentRangeValues != null
                                  ? RangeSlider(
                                values: currentRangeValues!,
                                min: double.parse(minPrice),
                                max: double.parse(maxPrice),
                                onChanged: (RangeValues values) {
                                  currentRangeValues = values;
                                  setState(() {});
                                },
                              )
                                  : const SizedBox(),
                            ],
                          );
                        } else {
                          index = index - 1;
                          attsubList = filterList[index]
                          ['attribute_values']
                              .split(',');

                          attListId = filterList[index]
                          ['attribute_values_id']
                              .split(',');

                          List<Widget?> chips = [];
                          List<String> att = filterList[index]
                          ['attribute_values']!
                              .split(',');

                          List<String> attSType = filterList[index]
                          ['swatche_type']
                              .split(',');

                          List<String> attSValue = filterList[index]
                          ['swatche_value']
                              .split(',');

                          for (int i = 0; i < att.length; i++) {
                            Widget itemLabel;
                            if (attSType[i] == '1') {
                              String clr = (attSValue[i].substring(1));

                              String color = '0xff$clr';

                              itemLabel = Container(
                                width: 25,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(
                                    int.parse(
                                      color,
                                    ),
                                  ),
                                ),
                              );
                            } else if (attSType[i] == '2') {
                              itemLabel = ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    circularBorderRadius10),
                                child: Image.network(
                                  attSValue[i],
                                  width: 80,
                                  height: 80,
                                  errorBuilder:
                                      (context, error, stackTrace) =>
                                      DesignConfiguration.erroWidget(
                                        80,
                                      ),
                                ),
                              );
                            } else {
                              itemLabel = Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: Text(
                                  att[i],
                                  style: TextStyle(
                                    color:
                                    selectedId.contains(attListId![i])
                                        ? Theme.of(context)
                                        .colorScheme
                                        .white
                                        : Theme.of(context)
                                        .colorScheme
                                        .fontColor,
                                  ),
                                ),
                              );
                            }

                            choiceChip = ChoiceChip(
                              selected:
                              selectedId.contains(attListId![i]),
                              label: itemLabel,
                              labelPadding: const EdgeInsets.all(0),
                              selectedColor: colors.primary,
                              backgroundColor:
                              Theme.of(context).colorScheme.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  attSType[i] == '1'
                                      ? circularBorderRadius100
                                      : circularBorderRadius10,
                                ),
                                side: BorderSide(
                                    color:
                                    selectedId.contains(attListId![i])
                                        ? colors.primary
                                        : colors.secondary,
                                    width: 1.5),
                              ),
                              onSelected: (bool selected) {
                                attListId = filterList[index]
                                ['attribute_values_id']
                                    .split(',');

                                if (mounted) {
                                  setState(
                                        () {
                                      if (selected == true) {
                                        selectedId.add(attListId![i]);
                                      } else {
                                        selectedId.remove(attListId![i]);
                                      }
                                    },
                                  );
                                }
                              },
                            );

                            chips.add(choiceChip);
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: deviceWidth,
                                child: Card(
                                  elevation: 0,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      filterList[index]['name'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium!
                                          .copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .fontColor,
                                        fontWeight: FontWeight.normal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                  ),
                                ),
                              ),
                              chips.isNotEmpty
                                  ? Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Wrap(
                                  children: chips.map<Widget>(
                                        (Widget? chip) {
                                      return Padding(
                                        padding:
                                        const EdgeInsets.all(
                                          2.0,
                                        ),
                                        child: chip,
                                      );
                                    },
                                  ).toList(),
                                ),
                              )
                                  : const SizedBox()
                            ],
                          );
                        }
                      },
                    )
                        : const SizedBox(),
                  ),
                ),
                Container(
                  color: Theme.of(context).colorScheme.white,
                  child: Row(
                    children: <Widget>[
                      Container(
                        margin: const EdgeInsetsDirectional.only(start: 20),
                        width: deviceWidth! * 0.4,
                        child: OutlinedButton(
                          onPressed: () {
                            selectedId = [];
                            currentRangeValues = RangeValues(
                                double.parse(minPrice), double.parse(maxPrice));
                            setState(() {});
                            if (mounted) {}
                          },
                          child: Text(
                            getTranslated(context, 'DISCARD'),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 20),
                        child: SimBtn(
                          borderRadius: circularBorderRadius5,
                          size: 0.4,
                          title: getTranslated(context, 'APPLY'),
                          onBtnSelected: () {
                            selId = selectedId.join(',');

                            if (mounted) {
                              setState(
                                    () {
                                  _isLoading = true;
                                  total = 0;
                                  offset = 0;
                                  isLoadingmore = true;
                                  productList.clear();
                                },
                              );
                            }
                            getTechnicians('0');
                            Navigator.pop(context, 'Product Filter');
                          },
                        ),
                      ),
                    ],
                  ),
                )
              ],
            );
          },
        );
      },
    );
  }
}
