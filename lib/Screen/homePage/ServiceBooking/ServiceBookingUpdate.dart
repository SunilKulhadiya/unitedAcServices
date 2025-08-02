import 'dart:async';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Helper/Constant.dart';
import 'package:websutility_unitedac/Provider/UserProvider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../AdService/AdService.dart';
import '../../../Helper/String.dart';
import '../../../Model/ServiceBookingModel.dart';
import '../../../appConstants.dart';
import '../../../repository/homeRepository.dart';
import '../../../widgets/networkAvailablity.dart';
import '../../../widgets/snackbar.dart';
import '../../Dashboard/Dashboard.dart';
import '../../Language/languageSettings.dart';
import '../../NoInterNetWidget/NoInterNet.dart';

class ServiceBookUpdate extends StatefulWidget {
  final String? CatId, CateName;
  ServiceBooking? ServiceforEdit;
  final int? BackScreens;

  ServiceBookUpdate(
      {super.key,
        this.CatId,
        this.CateName,
        this.ServiceforEdit,
        this.BackScreens
      });

  @override
  State<StatefulWidget> createState() => StateItem();
}

TextEditingController qtyController = TextEditingController();

class StateItem extends State<ServiceBookUpdate> {
  late AdHelper adHelper;
  final dateFormat = DateFormat('dd/MM/yyyy');
  DateTime nowDateTime = DateTime.now();
  String formattedDate = DateFormat('dd/MM/yyyy').format(DateTime.now());

  FocusNode searchFocusNode = FocusNode();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  ChoiceChip? choiceChip, tagChip;
  Widget? choiceContainer;

  Animation? buttonSqueezeanimation;
  AnimationController? buttonController;
  bool loading = true;

  // int notificationoffset = 0;
  // late int totalProduct = 0;

  bool notificationisloadmore = true,
      notificationisgettingdata = false,
      notificationisnodata = false;

  bool notificationisgettingdata1 = false,
      notificationisnodata1 = false;

  late String shareLink;
  late String curPin;
  TextEditingController curcity = TextEditingController();
  late double growStepWidth,
      beginWidth,
      endWidth = 0.0;
  ScrollController controller = ScrollController();
  bool isBottom = false;

  bool isLoadedAll = true;

  TextEditingController _ContactNameController = TextEditingController();
  TextEditingController _ContactNoController = TextEditingController();
  TextEditingController _AddressController = TextEditingController();
  TextEditingController _ServiceDateController = TextEditingController();
  TextEditingController _BookingDateController = TextEditingController();
  TextEditingController _ServiceTimeController = TextEditingController();
  TextEditingController _QtyController = TextEditingController();
  TextEditingController _agencyController = TextEditingController();
  TextEditingController _technicianController = TextEditingController();
  TextEditingController _remarkController = TextEditingController();
  TextEditingController _signatureController = TextEditingController();
  TextEditingController _statusController = TextEditingController();

  String ContactName = "";
  String ContactNo = "";
  String Address = "";
  DateTime? ServiceDate;
  DateTime BookingDate = DateTime.now();
  String ServiceTime = "";
  String Qty = "1";
  String agency = "";
  String technician = "";
  String remark = "";
  String status = "";
  String signature = "";

  @override
  void initState() {
    super.initState();

    getProduct();
    print("120 , ServiceBookingUpdate.dart ,  ServiceforEdit : ${widget.ServiceforEdit}");
    _ContactNameController.addListener(() {
      ContactName = _ContactNameController.text;
    });
    _ContactNoController.addListener(() {
      ContactNo = _ContactNoController.text;
    });
    _AddressController.addListener(() {
      Address = _AddressController.text;
    });
    _ServiceDateController.addListener(() {
      try {
        ServiceDate = dateFormat.parse(_ServiceDateController.text);
      } catch (e) {
        ServiceDate = null;
      }
    });
    // _BookingDateController.addListener(() {
    //
    // });
    _ServiceTimeController.addListener(() {
      ServiceTime = _ServiceTimeController.text;
    });
    _QtyController.addListener(() {
      Qty = _QtyController.text;
    });
    _agencyController.addListener(() {
      agency = _agencyController.text;
    });
    _technicianController.addListener(() {
      technician = _technicianController.text;
    });
    _remarkController.addListener(() {
      remark = _remarkController.text;
    });
    _signatureController.addListener(() {
      signature = _signatureController.text;
    });
    _statusController.addListener(() {
      status = _statusController.text;
    });

    if(widget.ServiceforEdit != null)
      EditableData();
  }

  Future<void> EditableData() async {
    _ContactNameController.text = widget.ServiceforEdit!.name ?? "";
    ContactName = widget.ServiceforEdit!.name ?? "";

    _ContactNoController.text = widget.ServiceforEdit!.phone ?? "";
    ContactNo = widget.ServiceforEdit!.phone ?? "";

    _AddressController.text = widget.ServiceforEdit!.cityPostal ?? "";
    Address = widget.ServiceforEdit!.cityPostal ?? "";
print("176 , ServiceBookingUpdate.dart , date : ${widget.ServiceforEdit!.date}");
    if (widget.ServiceforEdit!.date != null && widget.ServiceforEdit!.date!.isNotEmpty) {
      final parsedDate = DateTime.parse(widget.ServiceforEdit!.date!);
      _ServiceDateController.text = "${parsedDate.day}-${parsedDate.month}-${parsedDate.year}"; // or any format you prefer
      setState(() {
        ServiceDate = parsedDate;
      });
    } else {
      _ServiceDateController.text = "";
      ServiceDate = null;
    }

    _BookingDateController.text = widget.ServiceforEdit!.createdAt ?? "";
    BookingDate = (widget.ServiceforEdit!.createdAt != null && widget.ServiceforEdit!.createdAt!.isNotEmpty
        ? DateTime.parse(widget.ServiceforEdit!.createdAt!)
        : null)!;

    _ServiceTimeController.text = widget.ServiceforEdit!.time ?? "";
    ServiceTime = widget.ServiceforEdit!.time ?? "";

    _QtyController.text = widget.ServiceforEdit!.qty ?? "";
    Qty = widget.ServiceforEdit!.qty ?? "";

    _agencyController.text = widget.ServiceforEdit!.agency ?? "";
    agency = widget.ServiceforEdit!.agency ?? "";

    _remarkController.text = widget.ServiceforEdit!.remark ?? "";
    remark = widget.ServiceforEdit!.remark ?? "";

    _statusController.text = widget.ServiceforEdit!.status ?? "";
    status = widget.ServiceforEdit!.status ?? "";
  }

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

  Future<void> _selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(2027),
    );

    setState(() {
      ServiceDate = pickedDate;
    });
  }


  @override
  Widget build(BuildContext context) {
    deviceHeight = MediaQuery
        .of(context)
        .size
        .height;
    deviceWidth = MediaQuery
        .of(context)
        .size
        .width;
    return SafeArea(
      top: false,
      bottom: false,
      // bottom: Platform.isAndroid ? false : true,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: isBottom
            ? Colors.transparent.withOpacity(0.5)
            : Theme
            .of(context)
            .canvasColor,
        body: isNetworkAvail
            ? Stack(
          children: <Widget>[
            _showContent(),
          ],
        )
            : NoInterNet(
          setStateNoInternate: setStateNoInternate,
          buttonSqueezeanimation: buttonSqueezeanimation,
          buttonController: buttonController,
        ),
      ),
    );
  }

  List<T> map<T>(List list, Function handler) {
    List<T> result = [];
    for (var i = 0; i < list.length; i++) {
      result.add(
        handler(i, list[i]),
      );
    }

    return result;
  }

  getSilverAppBar(model) {
    return SliverAppBar(
      systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Theme
              .of(context)
              .colorScheme
              .white),
      expandedHeight: 40,
      floating: false,
      pinned: true,
      backgroundColor: Theme
          .of(context)
          .colorScheme
          .white,
      stretch: true,
      leading: Material(
        color: Colors.transparent,
        child: Center(
          child: Container(
            decoration: BoxDecoration(
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1a0400ff),
                  offset: Offset(0, 0),
                  blurRadius: 30,
                )
              ],
              color: Theme
                  .of(context)
                  .colorScheme
                  .white,
              borderRadius: BorderRadius.circular(circularBorderRadius7),
            ),
            width: 33,
            height: 33,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: Icon(
                Icons.arrow_back_ios_rounded,
                color: Theme
                    .of(context)
                    .colorScheme
                    .fontColor,
              ),
            ),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(model, style: TextStyle(
          fontSize: 17, fontWeight: FontWeight.w400
        ),),
      ),
    );
  }

  _showContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: <Widget>[
              getSilverAppBar(widget.CateName),
              SliverList(
                delegate: SliverChildListDelegate(
                  [
                    Container(
                      padding: const EdgeInsets.all(10.0),
                      width: MediaQuery.of(context).size.width,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 15,
                          ),
                          Text("Share necessary Detail -", style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600,
                              color: Colors.black
                          ),),
                          SizedBox(
                            height: 15,
                          ),
                          TextField(
                            controller: _ContactNameController,
                            decoration: InputDecoration(
                              labelText: 'Name',
                              hintText: "Contect person",
                              //helperText: 'supporting text',
                              filled: true,
                            ),
                            // onChanged: (text) {
                            //   setState(() {
                            //     ContactName = text;
                            //   });
                            // },
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          TextField(
                            controller: _ContactNoController,
                            decoration: InputDecoration(
                              labelText: 'Mobile No.',
                              hintText: "Contect No.",
                              //helperText: 'supporting text',
                              filled: true,
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            // onChanged: (text) {
                            //   setState(() {
                            //     ContactNo = text;
                            //   });
                            // },
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          TextField(
                            controller: _AddressController,
                            decoration: InputDecoration(
                              labelText: 'Address',
                              hintText: "Address for service",
                              //helperText: 'supporting text',
                              filled: true,
                            ),
                            // onChanged: (text) {
                            //   setState(() {
                            //     Address = text;
                            //   });
                            // },
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          Container(
                            margin: EdgeInsets.fromLTRB(10, 0, 0, 0),
                            child: Row(
                              children: [
                                Text(
                                  ServiceDate != null
                                      ? '${ServiceDate!.day}/${ServiceDate!.month}/${ServiceDate!.year}'
                                      : 'No date selected',
                                ),
                                SizedBox(
                                  width: 200,
                                ),
                                GestureDetector(
                                  onTap: (){
                                    _selectDate();
                                  },
                                  child: Icon(Icons.date_range),
                                )
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          TextField(
                            controller: _ServiceTimeController,
                            decoration: InputDecoration(
                              labelText: 'Time',
                              hintText: "Service time",
                              //helperText: 'supporting text',
                              filled: true,
                            ),
                            // onChanged: (text) {
                            //   setState(() {
                            //     ServiceTime = text;
                            //   });
                            // },
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          TextField(
                            controller: _QtyController,
                            decoration: InputDecoration(
                              labelText: 'Qty.',
                              hintText: "No. of item/s for service",
                              //helperText: 'supporting text',
                              filled: true,
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            // onChanged: (text) {
                            //   setState(() {
                            //     Qty = int.tryParse(text.toString()) ?? 0;
                            //     print("436 , ServiceBookingUpdate.dart, Qty : ${Qty.toString()}");
                            //   });
                            // },
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          TextField(
                            controller: _remarkController,
                            decoration: InputDecoration(
                              labelText: 'Remark',
                              hintText: "Any other",
                              //helperText: 'supporting text',
                              filled: true,
                            ),
                            // onChanged: (text) {
                            //   setState(() {
                            //     remark = text;
                            //   });
                            // },
                          ),
                          SizedBox(
                            height: 50,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  if(context.read<UserProvider>().userId == null ||
                                      context.read<UserProvider>().userId == 0){
                                    setSnackbar("Please login...", context);
                                  }else {
                                    var parameters = {
                                      "row_id": widget.ServiceforEdit == null
                                          ? "-1"
                                          : widget.ServiceforEdit!.id,
                                      "user_id": context
                                          .read<UserProvider>()
                                          .userId ?? 0,
                                      "name": ContactName,
                                      "city_postal": "123456",
                                      "phone": ContactNo,
                                      "email": "john.doe@example.com",
                                      //"city": Address,
                                      "service_id": widget.CatId,
                                      //"category": widget.CateName,
                                      "date": ServiceDate.toString(),
                                      "time": ServiceTime,
                                      "qty": Qty,
                                      "agency": "United AC Service",
                                      "remark": remark,
                                      "status": "0",
                                      "technician_id": "",
                                      "image": "",
                                      "shared_image_by_customer": "",
                                      "service": "[]",
                                      "created_at": formattedDate,
                                    };
                                    print("480 , ServiceBookingUpdate.dart , --- parameters : ${parameters}");

                                    await HomeRepository.ServiceBookUpdate(
                                      parameter: parameters, url: postServiceApi
                                    ).then(
                                          (result) {
                                        bool error = result['error'];
                                        String? msg = result['message'];
                                        print(
                                            "483 , homePageProvider.dart , categories : ${result['data']}");
                                        print(
                                            "484 , homePageProvider.dart , categories : ${result['message']}");
                                        if (!error) {
                                          var data = result['data'];
                                          print(
                                              "491 , ServiceBookingUpdate.dart , --- response : ${data}");

                                          if(widget.ServiceforEdit != null) {
                                            Navigator.of(context).pop();
                                          }else {
                                            if(widget.BackScreens == 3){
                                              Navigator.of(context).pop();
                                              Navigator.of(context).pop();
                                              Navigator.of(context).pop();
                                            }else {
                                              Navigator.of(context).pop();
                                              Navigator.of(context).pop();
                                            }
                                            Dashboard.dashboardScreenKey
                                                .currentState
                                                ?.changeTabPosition(2);
                                          }
                                        }
                                        setSnackbar(msg!, context);
                                      },
                                    );
                                  }
                                },
                                child: Container(
                                  height: 40,
                                  margin: EdgeInsets.fromLTRB(MediaQuery.of(context).size.width * 0.15, 0, 0, 10),
                                  width: MediaQuery.of(context).size.width * 0.6,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(circularBorderRadius20),
                                    gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          colors.grad1Color,
                                          colors.grad2Color
                                        ],
                                        stops: [
                                          0,
                                          1
                                        ]),
                                  ),
                                  child: Center(
                                    child: Text(
                                      getTranslated(
                                          context, 'Submit_Request'),
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium!
                                          .copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .white,
                                        fontSize: textFontSize16,
                                        fontWeight:
                                        FontWeight.normal,
                                        fontFamily: 'ubuntu',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ]
                          ),
                          SizedBox(
                            height: 50,
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Future getProduct() async {
    // try {
    //   isNetworkAvail = await isNetworkAvailable();
    //   if (isNetworkAvail) {
    //     try {
    //       if (notificationisloadmore) {
    //         if (mounted) {
    //           setState(
    //                 () {
    //               notificationisloadmore = false;
    //               notificationisgettingdata = true;
    //               if (notificationoffset == 0) {
    //                 productList = [];
    //               }
    //             },
    //           );
    //         }
    //
    //         var parameter = {
    //           CATID: widget.model!.categoryId,
    //           LIMIT: perPage.toString(),
    //           OFFSET: notificationoffset.toString(),
    //           ID: widget.model!.id,
    //           IS_SIMILAR: '1'
    //         };
    //
    //         if (context
    //             .read<UserProvider>()
    //             .userId != '') {
    //           // parameter[USER_ID] = context.read<UserProvider>().userId;
    //         }
    //
    //         ApiBaseHelper().postAPICall(getProductApi, parameter).then(
    //                 (getdata) {
    //               bool error = getdata['error'];
    //               notificationisgettingdata = false;
    //               if (notificationoffset == 0) notificationisnodata = error;
    //               if (!error) {
    //                 totalProduct = int.parse(getdata['total']);
    //                 if (mounted) {
    //                   Future.delayed(
    //                     Duration.zero,
    //                         () =>
    //                         setState(
    //                               () {
    //                             List mainlist = getdata['data'];
    //
    //                             if (mainlist.isNotEmpty) {
    //                               List<Product> items = [];
    //                               List<Product> allitems = [];
    //
    //                               items.addAll(mainlist
    //                                   .map((data) => Product.fromJson(data))
    //                                   .toList());
    //
    //                               allitems.addAll(items);
    //                               for (Product item in items) {
    //                                 productList.where((i) => i.id == item.id)
    //                                     .map(
    //                                       (obj) {
    //                                     allitems.remove(item);
    //                                     return obj;
    //                                   },
    //                                 )
    //                                     .toList();
    //                               }
    //                               productList.addAll(allitems);
    //                               notificationisloadmore = true;
    //
    //                               notificationoffset =
    //                                   notificationoffset + perPage;
    //                             } else {
    //                               notificationisloadmore = false;
    //                             }
    //                           },
    //                         ),
    //                   );
    //                 }
    //               } else {
    //                 notificationisloadmore = false;
    //                 if (mounted) {
    //                   setState(
    //                         () {},
    //                   );
    //                 }
    //               }
    //             }, onError: (error) {
    //           setSnackbar(error.toString(), context);
    //         });
    //       }
    //     } on TimeoutException catch (_) {
    //       setSnackbar(getTranslated(context, 'somethingMSg'), context);
    //       if (mounted) {
    //         setState(
    //               () {
    //             notificationisloadmore = false;
    //           },
    //         );
    //       }
    //     }
    //   } else {
    //     if (mounted) {
    //       setState(
    //             () {
    //           isNetworkAvail = false;
    //         },
    //       );
    //     }
    //   }
    // } on FormatException catch (e) {
    //   setSnackbar(e.message, context);
    // }
  }

}