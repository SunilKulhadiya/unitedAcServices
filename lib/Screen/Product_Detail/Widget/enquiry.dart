import 'dart:convert';
import 'dart:async';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:http/http.dart' as http;
import 'package:websutility_unitedac/widgets/snackbar.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../../../Helper/Constant.dart';
import '../../../widgets/appBar.dart';
import '../../Language/languageSettings.dart';


class Enquiry extends StatefulWidget {
  // final Product? model;
  // final bool fromCart;
  // final int? secPos, index;
  // final bool? list;
  // final int? selectedVarientId;

  const Enquiry(
      {Key? key,
        // this.model,
        // this.secPos,
        // this.index,
        // this.list,
        // this.fromCart = false,
        // this.selectedVarientId
      }) : super(key: key);

  @override
  State<StatefulWidget> createState() => EnquiryForm();
}

class EnquiryForm extends State<Enquiry> {

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  ScrollController controller = ScrollController();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phonenoController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  var EnqSubmit = false;
  var ButtonTitle = "SENDENQUIRY";

  var name = "";
  var email = "";
  var phoneno = "";
  var city = "";
  var message = "";

  @override
  void initState() {
    super.initState();

    nameController.addListener(nameChanged);
    emailController.addListener(emailChanged);
    phonenoController.addListener(phonenoChanged);
    cityController.addListener(cityChanged);
    messageController.addListener(messageChanged);
  }

  void nameChanged() {
    print("--------------------------- nameController.text : ${nameController.text}");
    setState(() {
      name = nameController.text;
    });
  }
  void emailChanged() {
    setState(() {
      email = emailController.text;
    });
  }
  void phonenoChanged() {
    setState(() {
      phoneno = phonenoController.text;
    });
  }
  void cityChanged() {
    setState(() {
      city = cityController.text;
    });
  }
  void messageChanged() {
    setState(() {
      message = messageController.text;
    });
  }

  @override
  void dispose() {

    super.dispose();
  }

  setStateNow() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final double DW = MediaQuery.of(context).size.width;
    final double DH = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: getAppBar(
        getTranslated(context, 'CurrentLanguage') == 'English' ? "Enquiry" : "استفسار",
        context,
        setStateNow,
      ),
      key: _scaffoldKey,

      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: DW * 0.97,
              height: 60,
              margin: EdgeInsets.fromLTRB(10, 40, 10, 0),
              child: TextFormField(
                style: TextStyle(
                  color: Theme.of(context).colorScheme.fontColor,
                  fontWeight: FontWeight.normal,
                  fontSize: 20,
                ),
                controller: nameController,
                autofocus: false,
                enabled: true,
                textAlign: TextAlign.left,
                decoration: InputDecoration(
                  labelText: getTranslated(context, 'CurrentLanguage') == 'English' ? 'Name' : 'اسم',
                  border: UnderlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.blue),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black38),
                    borderRadius: BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  contentPadding: getTranslated(context, 'CurrentLanguage') == 'English' ?
                  EdgeInsets.fromLTRB(15.0, 17, 0, 17) : EdgeInsets.fromLTRB(15.0, 17, 10, 17),
                  fillColor: Theme.of(context).colorScheme.lightWhite,
                  filled: true,
                  isDense: true,
                  hintStyle: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(
                    color: Theme.of(context).colorScheme.fontColor,
                    fontSize: textFontSize20,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              width: DW * 0.97,
              height: 60,
              margin: EdgeInsets.fromLTRB(10, 25, 10, 0),
              child: TextFormField(
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.fontColor,
                  fontWeight: FontWeight.normal,
                  fontSize: 20,
                ),
                controller: emailController,
                autofocus: false,
                enabled: true,
                textAlign: TextAlign.left,
                decoration: InputDecoration(
                  labelText: getTranslated(context, 'CurrentLanguage') == 'English' ? 'E-mail' : 'البريد الإلكتروني',
                  border: UnderlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.blue),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black38),
                    borderRadius: BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  contentPadding: getTranslated(context, 'CurrentLanguage') == 'English' ?
                  EdgeInsets.fromLTRB(15.0, 17, 0, 17) : EdgeInsets.fromLTRB(15.0, 17, 10, 17),
                  fillColor: Theme.of(context).colorScheme.lightWhite,
                  filled: true,
                  isDense: true,
                  hintStyle: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(
                    color: Theme.of(context).colorScheme.fontColor,
                    fontSize: textFontSize20,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              width: DW * 0.97,
              height: 60,
              margin: EdgeInsets.fromLTRB(10, 25, 10, 0),
              child: TextFormField(
                keyboardType: TextInputType.number,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.fontColor,
                  fontWeight: FontWeight.normal,
                  fontSize: 20,
                ),
                controller: phonenoController,
                autofocus: false,
                enabled: true,
                textAlign: TextAlign.left,
                decoration: InputDecoration(
                  labelText: getTranslated(context, 'CurrentLanguage') == 'English' ? 'Contact' : 'تلامس',
                  border: UnderlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.blue),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black38),
                    borderRadius: BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  contentPadding: getTranslated(context, 'CurrentLanguage') == 'English' ?
                  EdgeInsets.fromLTRB(15.0, 17, 0, 17) : EdgeInsets.fromLTRB(15.0, 17, 10, 17),
                  fillColor: Theme.of(context).colorScheme.lightWhite,
                  filled: true,
                  isDense: true,
                  hintStyle: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(
                    color: Theme.of(context).colorScheme.fontColor,
                    fontSize: textFontSize20,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              width: DW * 0.97,
              height: 60,
              margin: EdgeInsets.fromLTRB(10, 25, 10, 0),
              child: TextFormField(
                style: TextStyle(
                  color: Theme.of(context).colorScheme.fontColor,
                  fontWeight: FontWeight.normal,
                  fontSize: 20,
                ),
                controller: cityController,
                autofocus: false,
                enabled: true,
                textAlign: TextAlign.left,
                decoration: InputDecoration(
                  labelText: getTranslated(context, 'CurrentLanguage') == 'English' ? 'City' : 'المدينة',
                  border: UnderlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.blue),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black38),
                    borderRadius: BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  contentPadding: getTranslated(context, 'CurrentLanguage') == 'English' ?
                  EdgeInsets.fromLTRB(15.0, 17, 0, 17) : EdgeInsets.fromLTRB(15.0, 17, 10, 17),
                  fillColor: Theme.of(context).colorScheme.lightWhite,
                  filled: true,
                  isDense: true,
                  hintStyle: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(
                    color: Theme.of(context).colorScheme.fontColor,
                    fontSize: textFontSize20,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              width: DW * 0.97,
              height: 200,
              margin: EdgeInsets.fromLTRB(10, 25, 10, 0),
              child: TextFormField(
                style: TextStyle(
                  color: Theme.of(context).colorScheme.fontColor,
                  fontWeight: FontWeight.normal,
                  fontSize: 20,
                ),
                controller: messageController,
                autofocus: false,
                enabled: true,
                textAlign: TextAlign.left,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: getTranslated(context, 'CurrentLanguage') == 'English' ? 'Write Message' : 'اكتب رسالة',
                  border: UnderlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.blue),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black38),
                    borderRadius: BorderRadius.all(
                      Radius.circular(circularBorderRadius10),
                    ),
                  ),
                  contentPadding: getTranslated(context, 'CurrentLanguage') == 'English' ?
                  EdgeInsets.fromLTRB(15.0, 17, 0, 17) : EdgeInsets.fromLTRB(15.0, 17, 10, 17),
                  fillColor: Theme.of(context).colorScheme.lightWhite,
                  filled: true,
                  isDense: true,
                  hintStyle: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(
                    color: Theme.of(context).colorScheme.fontColor,
                    fontSize: textFontSize20,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.fromLTRB(0, DH * 0.1, 0, 0),
              alignment: Alignment.center,
              child: InkWell(
                onTap: () {
                  // Navigator.of(context).push(MaterialPageRoute(
                  //     builder: (context) =>
                  //         Enquiry()));
                  if(ButtonTitle == 'SENDENQUIRY') {
                    SubmitEnquiry();
                  }else{
                    setSnackbar("Go back and try again", context);
                  }
                },
                child: Container(
                  height: DH * 0.07,
                  width: DW * 0.8,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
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
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  child: Center(
                    child: EnqSubmit ? SpinKitCubeGrid(
                      size: 50.0,
                      duration: Duration(milliseconds: 700),
                      itemBuilder: (BuildContext context, int index) {
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            color: index.isEven ? Colors.blue : Colors.grey,
                          ),
                        );
                      },
                    ) : Text(getTranslated(context, ButtonTitle),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium!
                          .copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .white,
                        fontSize: textFontSize23,
                        fontWeight: FontWeight.normal,
                        fontFamily: 'ubuntu',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              height: 15,
            ),
          ),
        ],
      ),
    );

  }

  SubmitEnquiry() async {
    setState(() {
      EnqSubmit = true;
    });
    final body = {
      "ACTION": 2,
      "NAME": name,
      "MOTHER_TONGUE": "MOTHER_TONGUE",
      "EMAIL": email,
      "CONTACT": phoneno,
      "CITY": city,
      "ADDRESS": "ADDRESS",
      "SLUG": message,
      "STATUS": "STATUS"
    };
    final jsonBody = json.encode(body);

    // you can replace your api link with this link
    final response = await
    http.post(Uri.parse('https://sixads.in/UnitedAc/EnquiryApi/EnquiryApi.php'),
        body: jsonBody,
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json',}
    );
    print("-----------------enquiry.dart, line 449, response : ${response}");

    if (response.statusCode == 200) {
      print("------Q       A--------::::::::::::::::------response.body : ${response.body}");
      //List<dynamic> jsonData = json.decode(response.body);
      final jsonData = jsonDecode(response.body);
      setState(() {
        EnqSubmit = false;
        print("-----------------enquiry.dart, line 459, jsonData : ${jsonData['response']}");
        nameController.clear();
        emailController.clear();
        phonenoController.clear();
        cityController.clear();
        messageController.clear();
        ButtonTitle = jsonData['response'];
      });
      Future.delayed(Duration(seconds: 5), () {
        setState(() {
          ButtonTitle = "SENDENQUIRY";
        });
      });

    } else {
    }

  }

}