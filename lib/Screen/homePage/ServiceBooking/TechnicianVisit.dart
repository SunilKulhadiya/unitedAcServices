import 'dart:async';
import 'dart:convert';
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
import '../../../FirebaseApi.dart';
import '../../../Helper/String.dart';
import '../../../Model/ServiceBookingModel.dart';
import '../../../Model/Technicial_Model.dart';
import '../../../Provider/SettingProvider.dart';
import '../../../Provider/productListProvider.dart';
import '../../../appConstants.dart';
import '../../../repository/homeRepository.dart';
import '../../../widgets/networkAvailablity.dart';
import '../../../widgets/snackbar.dart';
import '../../Dashboard/Dashboard.dart';
import '../../Language/languageSettings.dart';
import '../../NoInterNetWidget/NoInterNet.dart';

class Technicianvisit extends StatefulWidget {
  final String? CatId, CateName;
  ServiceBooking? ServiceforEdit;
  final int? BackScreens;

  Technicianvisit(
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

class StateItem extends State<Technicianvisit> {
  late AdHelper adHelper;
  final dateFormat = DateFormat('dd/MM/yyyy');
  DateTime nowDateTime = DateTime.now();
  String formattedDate = DateFormat('dd/MM/yyyy').format(DateTime.now());
  bool _isLoading = true;
  int offset = 0;
  int ServiceAmount = 0;
  List<TechnicianModel> Technicians = [];
  TechnicianModel? SelectedTechnician ;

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
  TextEditingController _ServicesController = TextEditingController();
  TextEditingController _BookingDateController = TextEditingController();
  TextEditingController _ServiceTimeController = TextEditingController();
  TextEditingController _QtyController = TextEditingController();
  TextEditingController _agencyController = TextEditingController();
  TextEditingController _technicianController = TextEditingController();
  TextEditingController _remarkController = TextEditingController();
  TextEditingController _signatureController = TextEditingController();
  TextEditingController _statusController = TextEditingController();

  TextEditingController ReceivedAmtController = TextEditingController();

  int ReceivedAmount = 0;
  String ContactName = "";
  String ContactNo = "";
  String Address = "";
  DateTime? ServiceDate;
  DateTime BookingDate = DateTime.now();
  String ServiceTime = "";
  String Services = "";
  String Qty = "1";
  String agency = "";
  String technician = "";
  String remark = "";
  String status = "";
  String signature = "";

  @override
  void initState() {
    super.initState();

    //getTechnicians();
    print("120 , ServiceBookingUpdate.dart ,  ServiceforEdit : ${widget.ServiceforEdit!.service}");

    ReceivedAmtController.addListener((){
      ReceivedAmount = int.parse(ReceivedAmtController.text);
    });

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
    _ServiceTimeController.addListener(() {
      ServiceTime = _ServiceTimeController.text;
    });
    _ServicesController.addListener(() {
      Services = _ServicesController.text;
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
    print("189 , ServiceBookingUpdate.dart , date : ${widget.ServiceforEdit!.date}");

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

    _ServicesController.text = widget.ServiceforEdit!.service
        .map((item) => "${item.groupName}: ${item.service} (\$${item.price})")
        .join(', ');
    Services = _ServicesController.text;

    print("200 , TechnicianVisit.dart , Services : ${Services}");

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
    print("383 , AssignWork.dart , => ${Provider.of<SettingProvider>(context, listen: false).userRoll}");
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
                          SizedBox(height: 15),
                          Container(
                            alignment: Alignment.center, // Align hint text to start
                            child: Text(
                              "Work Execution",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                                decoration: TextDecoration.underline,),
                            ),
                          ),
                          SizedBox(height: 15),
                          Text(
                            "Customer detail",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: 10),
                          Container(
                            margin: EdgeInsets.fromLTRB(10, 0, 0, 0),
                            child: Column(
                              children: [
                                _buildReadOnlyField('Name', _ContactNameController.text),
                                _buildReadOnlyField('Mobile No.', _ContactNoController.text),
                                _buildReadOnlyField('Address', _AddressController.text),
                                _buildReadOnlyField(
                                  'Service Date',
                                  ServiceDate != null
                                      ? '${ServiceDate!.day}/${ServiceDate!.month}/${ServiceDate!.year}'
                                      : 'No date selected',
                                ),
                                _buildReadOnlyField('Time', _ServiceTimeController.text),
                                _buildReadOnlyField('Qty.', _QtyController.text),
                                _buildReadOnlyField('Remark', _remarkController.text),
                              ],
                            ),
                          ),

                          SizedBox(height: 5),
                          const Divider(thickness: 1,),
                          Text("Services included -", style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18)
                          ),
                          SizedBox(height: 5),
                          ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: widget.ServiceforEdit!.service.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  width: MediaQuery.of(context).size.width - 5,
                                  height: 35,
                                  margin: EdgeInsets.fromLTRB(10, 0, 0, 0),
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: (){
                                          int j = 0, amt = 0;
                                          setState(() {
                                            widget.ServiceforEdit!.service[index].action =
                                            widget.ServiceforEdit!.service[index].action == '0' ? '1' : '0';
                                          });
                                          for(j=0; j<widget.ServiceforEdit!.service.length; j++){
                                            if(widget.ServiceforEdit!.service[j].action == '1')
                                              amt = amt + int.parse(widget.ServiceforEdit!.service[j].price);
                                            print("456 , ------- amt : ${amt}");
                                          }
                                          setState(() {
                                            ServiceAmount = amt;
                                          });
                                        },
                                        child: widget.ServiceforEdit!.service[index].action == '0' ?
                                        Icon(Icons.check_box_outline_blank,
                                          color: colors.primary,
                                          size: 35,) :
                                        Icon(Icons.check_box_outlined,
                                          color: colors.primary,
                                          size: 35,),
                                      ),

                                      SizedBox(width: 10),
                                      Container(
                                        width: MediaQuery.of(context).size.width * 0.59,
                                        child: Text(widget.ServiceforEdit!.service[index].service,
                                          style: TextStyle(fontSize: 18, color: Colors.black87),
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      widget.ServiceforEdit!.service[index].action == '0' ?
                                          SizedBox.shrink() :
                                          Container(
                                            width: MediaQuery.of(context).size.width * 0.2,
                                            child: Text(widget.ServiceforEdit!.service[index].price,
                                              style: TextStyle(fontSize: 18, color: Colors.black87),
                                            ),
                                          ),
                                    ],
                                  ),
                                );
                              }
                          ),
                          SizedBox(height: 10),
                          const Divider(thickness: 1,),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                width: MediaQuery.of(context).size.width * 0.74,
                                child: Text("Service Charges ==>",
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.18,
                                child: Text(ServiceAmount.toString(),
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: colors.primary,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),

                            ],
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                width: MediaQuery.of(context).size.width * 0.72,
                                child: Text("Received Amount ==>",
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.2,
                                child: TextField(
                                controller: ReceivedAmtController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText: '00.00',
                                  filled: true,
                                  border: InputBorder.none,
                                  fillColor: Colors.grey[300],
                                ),
                              ),
                              ),
                            ],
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
        GestureDetector(
          onTap: () async {
            if(context.read<UserProvider>().userId == null ||
                context.read<UserProvider>().userId == 0){
              setSnackbar("Please login...", context);
            }else {
              String serviceJsonString = jsonEncode(
                  widget.ServiceforEdit!.service.map((e) => e.toJson()).toList()
              );
              print("573 , TechnicianVisit.dart , --- ServiceAmount : ${ServiceAmount.toString()}");
              print("574 , TechnicianVisit.dart , --- ReceivedAmount : ${ReceivedAmount.toString()}");
              var parameters = {
                "total": ServiceAmount.toString(),
                "received": ReceivedAmount.toString(),
                "service": serviceJsonString,
                "status": "2",
              };
              print("580 , TechnicianVisit.dart , --- service : ${serviceJsonString}");
              print("581 , TechnicianVisit.dart , --- parameters : ${parameters}");

              await HomeRepository.ServiceBookUpdate(
                  parameter: parameters,
                  url: Uri.parse('${baseUrl}update_single_order_admin/'+widget.ServiceforEdit!.id)
              ).then(
                    (result) {
                  bool error = result['error'];
                  String? msg = result['message'];
                  print(
                      "513 , AssignWork.dart , categories : ${result['data']}");
                  print(
                      "515 , AssignWork.dart , categories : ${result['message']}");
                  if (!error) {
                    var data = result['data'];
                    print(
                        "519 , AssignWork.dart , --- response : ${data}");
                    //FirebaseApi().SendNotification("UnitedACService", "Tech. Visit done", )
                    Navigator.pop(context, "1");

                    // if (widget.ServiceforEdit != null) {
                    //   Navigator.of(context).pop(1);
                    // } else {
                    //   int popCount = 0;
                    //   Navigator.popUntil(context, (route) {
                    //     popCount++;
                    //     return popCount == widget.BackScreens! - 1;
                    //   });
                    //
                    //   // Final pop that actually sends the result
                    //   Navigator.pop(context, 1);
                    //
                    //   Dashboard.dashboardScreenKey
                    //       .currentState
                    //       ?.changeTabPosition(2);
                    // }

                    // if(widget.ServiceforEdit != null) {
                    //   Navigator.of(context).pop(1);
                    // }else {
                    //   if(widget.BackScreens == 3){
                    //     Navigator.of(context).pop();
                    //     Navigator.of(context).pop();
                    //     Navigator.of(context).pop(1);
                    //   }else {
                    //     Navigator.of(context).pop();
                    //     Navigator.of(context).pop(1);
                    //   }
                    //   Dashboard.dashboardScreenKey
                    //       .currentState
                    //       ?.changeTabPosition(2);
                    // }
                  }
                  setSnackbar(msg!, context);
                },
              );
            }
          },
          child: Container(
            height: 40,
            margin: EdgeInsets.fromLTRB(0, 0, 0, 10),
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width * 0.6,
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
                    context, 'Submit work'),
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .black,
                  fontSize: textFontSize18,
                  fontWeight:
                  FontWeight.w400,
                  fontFamily: 'ubuntu',
                ),
              ),
            ),
          ),

        )

      ],
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 0.28,
          child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        SizedBox(width: 4),
        Container(
          width: MediaQuery.of(context).size.width * 0.03,
          child: Text(":", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Container(
          width: MediaQuery.of(context).size.width * 0.60,
          child: Text(
            value.isNotEmpty ? value : "-",
            style: TextStyle(fontSize: 18, color: Colors.black87),
          ),
        ),
        //),
        SizedBox(height: 15),
      ],
    );
  }

  void getTechnicians() {
    Map parameter = {
      // SEARCH: "",
      // LIMIT: "10",
      // OFFSET: "0",
      // TOP_RETAED: 0,
    };
    if (context.read<UserProvider>().userId != '') {
      //parameter[USER_ID] = context.read<UserProvider>().userId!;
    }

    // parameter[MINPRICE] = "";
    // parameter[MAXPRICE] = "";

    print("524 ,------AssignWork.dart, parameter : ${parameter}");
    context.read<ProductListProvider>().setTechnicianListParameter(parameter);

    Future.delayed(Duration.zero).then((value) =>
        context.read<ProductListProvider>().getTechnicianList().then(
              (value) async {
            print("530 ,------AssignWork.dart, value : ${value}");
            bool error = value['error'];
            String? msg = value['message'];
            if (offset == 0) notificationisnodata = error;

            if (!error) {
              var data = value['data'];
              if (data.isNotEmpty) {
                List<TechnicianModel> tempList = (data as List)
                    .map((data) => TechnicianModel.fromJson(data))
                    .toList();
                print("541 ----- AssignWork.dart, tempList : ${tempList}");

                getAvailVarient(tempList);
              } else {
                print(
                    "546 AssignWork.dart, msg : ${msg}");
                if (msg != 'Products Not Found !') setSnackbar(msg!, context);

              }
              print("550 ,------AssignWork.dart, value : ${value}");
            } else {
              print(
                  "553 AssignWork.dart, msg : ${msg}");
              if (msg != 'Products Not Found !') {
                setSnackbar(msg!, context);
                notificationisnodata = true;
              }
              print("558 ,------AssignWork.dart, value : ${value}");
            }

            print("561 ,------AssignWork.dart, value : ${value}");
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
    Technicians = [];
    Technicians.addAll(tempList);
    print("575 , AssignWork.dart , Technicians : ${Technicians}");
    setState(() {
      _isLoading = false;
    });
  }

}