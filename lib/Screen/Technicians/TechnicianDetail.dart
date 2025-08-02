import 'dart:async';
import 'package:websutility_unitedac/Model/Technicial_Model.dart';
import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Helper/Constant.dart';
import 'package:websutility_unitedac/Provider/CartProvider.dart';
//import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../Helper/String.dart';
import '../../Provider/Favourite/FavoriteProvider.dart';
import '../../Provider/systemProvider.dart';
import '../../widgets/desing.dart';
import '../Language/languageSettings.dart';
import '../../widgets/networkAvailablity.dart';
import '../NoInterNetWidget/NoInterNet.dart';
import '../Product_Detail/Widget/ProductHighLight.dart';
import '../Product_Detail/Widget/allQuestionButton.dart';
import '../Product_Detail/Widget/commanFiledsofProduct.dart';
import '../Product_Detail/Widget/productItemList.dart';
import '../Product_Detail/Widget/postFaq.dart';
import '../Product_Detail/Widget/productMoreDetail.dart';
import '../Product_Detail/Widget/reviewUI.dart';
import '../Product_Detail/Widget/sellerDetail.dart';
import '../Product_Detail/Widget/specialExtraOfferBtn.dart';

class TechnicianDetail extends StatefulWidget {
  final TechnicianModel? TechDetail;
  final PageTitle;
  final int Index;

  const TechnicianDetail(
      {Key? key,
        this.TechDetail,
        this.PageTitle,
        required this.Index})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => TechnicianItem();
}

TextEditingController qtyController = TextEditingController();

class TechnicianItem extends State<TechnicianDetail> with TickerProviderStateMixin {
  FocusNode searchFocusNode = FocusNode();
  //final TextEditingController _controller1 = TextEditingController();
  String SysCurrency = "USD";
  Animation? buttonSqueezeanimation;
  AnimationController? buttonController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isBottom = false;

  Future<void> _playAnimation() async {
    try {
      await buttonController!.forward();
    } on TickerCanceled {}
  }

  setStateNoInternate() async {
    _playAnimation();

    Future.delayed(const Duration(seconds: 2)).then(
          (_) async {
        isNetworkAvail = await isNetworkAvailable();
        if (isNetworkAvail) {
          Navigator.pushReplacement(
            context,
            CupertinoPageRoute(
              builder: (BuildContext context) => super.widget,
            ),
          );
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

  UpdateCurrency(BuildContext context) {
    context
        .read<SystemProvider>()
        .getCurrency(curLng: getTranslated(context, 'CurrentLanguage'))
        .then((systemConfigData) async {
      setState(() {
        SysCurrency = systemConfigData;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    deviceHeight = MediaQuery.of(context).size.height;
    deviceWidth = MediaQuery.of(context).size.width;
    UpdateCurrency(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isBottom
          ? Colors.transparent.withOpacity(0.5)
          : Theme.of(context).canvasColor,
      body: isNetworkAvail
          ? Stack(
        children: <Widget>[
          _showContent(),
          Selector<CartProvider, bool>(
            builder: (context, data, child) {
              return DesignConfiguration.showCircularProgress(
                data,
                colors.primary,
              );
            },
            selector: (_, provider) => provider.isProgress,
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


  getSilverAppBar() {
    return SliverAppBar(
      systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Theme.of(context).colorScheme.white),
      expandedHeight: MediaQuery.of(context).size.height * 0.05,
      floating: false,
      pinned: true,
      backgroundColor: Theme.of(context).colorScheme.white,
      stretch: true,
      leading: Material(
        color: Colors.transparent,
        child: Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height * 0.1,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  margin: EdgeInsets.fromLTRB(10, 0, 0, 0),
                  decoration: BoxDecoration(
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1a0400ff),
                        offset: Offset(0, 0),
                        blurRadius: 30,
                      )
                    ],
                    color: Theme.of(context).colorScheme.white,
                    borderRadius: BorderRadius.circular(circularBorderRadius7),
                  ),
                  width: 33,
                  height: 33,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.arrow_back_ios_rounded,
                      color: colors.primary,
                    ),
                  ),
                ),
                // Container(
                //   width: MediaQuery.of(context).size.width * 0.8,
                //   child: Text(widget.PageTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),),
                // )
              ],
            )

        ),
      ),
      actions: [
        Selector<FavoriteProvider, List<String?>>(
          builder: (context, data, child) {
            return Padding(
              padding: const EdgeInsets.only(
                right: 10.0,
                bottom: 10.0,
                top: 10.0,
              ),
            );
          },
          selector: (_, provider) => provider.favIdList,
        ),
      ],
    );
  }

  _showContent() {
    double width = deviceWidth! * 0.45;
    print("-------------------- :::::::::::: image : ${widget.TechDetail!.Image}");
    return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: <Widget>[
                getSilverAppBar(),
                SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Container(
                            child: DesignConfiguration.getCacheNotworkImage(
                              boxFit: BoxFit.cover,
                              context: context,
                              heightvalue: MediaQuery.of(context).size.height * 0.35,
                              widthvalue: MediaQuery.of(context).size.width * 0.6,
                              placeHolderSize: deviceWidth! * 1,
                              imageurlString: widget.TechDetail!.Image,
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.fromLTRB(0, 10, 0, 0),
                            child: Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                            widget.TechDetail!.Name : widget.TechDetail!.Name_MT,
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600,),),
                          ),
                          Container(
                            margin: EdgeInsets.fromLTRB(0, 20, 0, 0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  height: MediaQuery.of(context).size.height * 0.1,
                                  width: MediaQuery.of(context).size.width/3.7,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.white,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(15.0),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        offset: Offset(0, 0),
                                        blurRadius: 2,
                                        spreadRadius: 2,
                                        color: Color.fromARGB(250, 191, 191, 191),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        child: Icon(Icons.calendar_month_outlined,
                                          color: Color.fromARGB(250, 191, 191, 191),),
                                      ),
                                      Container(
                                        child: Text(getTranslated(context, "Date Joined"),
                                          style: TextStyle(fontSize: 14, color: Colors.black),),
                                      ),
                                      Container(
                                          child: Text(widget.TechDetail!.JoiningDate,
                                            style: TextStyle(fontSize: 18, color: Colors.black),)
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 20,),
                                Container(
                                  height: MediaQuery.of(context).size.height * 0.1,
                                  width: MediaQuery.of(context).size.width/3.7,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.white,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(15.0),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        offset: Offset(0, 0),
                                        blurRadius: 2,
                                        spreadRadius: 2,
                                        color: Color.fromARGB(250, 191, 191, 191),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        child: Icon(Icons.calendar_month_rounded,
                                          color: Color.fromARGB(250, 191, 191, 191),),
                                      ),
                                      Container(
                                        child: Text(getTranslated(context, "Experience"),
                                          style: TextStyle(fontSize: 14, color: Colors.black),),
                                      ),
                                      Container(
                                          child: Text(widget.TechDetail!.Experience,
                                            style: TextStyle(fontSize: 18, color: Colors.black),)
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 20,),
                                Container(
                                  height: MediaQuery.of(context).size.height * 0.1,
                                  width: MediaQuery.of(context).size.width/3.7,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.white,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(15.0),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        offset: Offset(0, 0),
                                        blurRadius: 2,
                                        spreadRadius: 2,
                                        color: Color.fromARGB(250, 191, 191, 191),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        child: Icon(Icons.calendar_month_outlined,
                                          color: Color.fromARGB(250, 191, 191, 191),),
                                      ),
                                      Container(
                                        child: Text(getTranslated(context, "Work Type"),
                                          style: TextStyle(fontSize: 14, color: Colors.black),),
                                      ),
                                      Container(
                                          child: Text(widget.TechDetail!.WorkType,
                                            style: TextStyle(fontSize: 18, color: Colors.black),)
                                      ),
                                    ],
                                  ),
                                ),

                              ],
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.fromLTRB(0, 20, 0, 0),
                            height: MediaQuery.of(context).size.height * 0.27,
                            width: MediaQuery.of(context).size.width * 0.9,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.white,
                              borderRadius: BorderRadius.all(
                                Radius.circular(15.0),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  offset: Offset(0, 0),
                                  blurRadius: 2,
                                  spreadRadius: 2,
                                  color: Color.fromARGB(250, 92, 131, 229),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  margin: EdgeInsets.fromLTRB(0, 10, 0, 0),
                                  child: Text(getTranslated(context, 'Contact Detail'),
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),),
                                ),
                                SizedBox(height: 30,),
                                Container(
                                  margin: EdgeInsets.fromLTRB(
                                      getTranslated(context, 'CurrentLanguage') == 'English' ? 10 : 0, 0,
                                      getTranslated(context, 'CurrentLanguage') == 'English' ? 0 : 10, 0),
                                  child: Row(
                                    children: [
                                      Icon(Icons.email_outlined, size: 30,
                                        color: Color.fromARGB(250, 191, 191, 191),),
                                      SizedBox(width: 15,),
                                      Text(widget.TechDetail!.Email,
                                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 15,),
                                Container(
                                  margin: EdgeInsets.fromLTRB(
                                      getTranslated(context, 'CurrentLanguage') == 'English' ? 10 : 0, 0,
                                      getTranslated(context, 'CurrentLanguage') == 'English' ? 0 : 10, 0),
                                  child: Row(
                                    children: [
                                      Icon(Icons.phone, size: 30,
                                        color: Color.fromARGB(250, 191, 191, 191),),
                                      SizedBox(width: 15,),
                                      Text(widget.TechDetail!.MobileNo,
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 15,),
                                Container(
                                  margin: EdgeInsets.fromLTRB(
                                      getTranslated(context, 'CurrentLanguage') == 'English' ? 10 : 0, 0,
                                      getTranslated(context, 'CurrentLanguage') == 'English' ? 0 : 10, 0),
                                  child: Row(
                                    children: [
                                      Image.asset('assets/images/png/WhatsApp_Icon.png', height: 30, width: 30,),
                                      SizedBox(width: 15,),
                                      Text(widget.TechDetail!.MobileNo,
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ]
    );
  }

}