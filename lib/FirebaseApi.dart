import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;


class FirebaseApi {
  // late SharedPreferences prefs;
  // int UserID = 0;

  final firebaseMessaging = FirebaseMessaging.instance;

  Future<void> sendNotificationFromFlutter({
    required String token,
    required String title,
    required String body,
  }) async {

    final functionUrl = Uri.parse('https://us-central1-unitedacservices-3bbfa.cloudfunctions.net/sendNotification');
    //final functionUrl = Uri.parse("http://192.168.1.5:3000/send-notification");

    print("18 , FirebaseApi.dart , ----- token : $token");

    final response = await http.post(
      functionUrl,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'token': "cE3Tend1SNe80_pF92DXR_:APA91bHPSynFavUggP8o6nznGGz-0pH2merzaa1j_-eSjW-cZoz7nbjKqhOkjZxIRB_3Xv9Lf1H1VQQfCNV1Nytmw8lEAeQ2hFYyBPNc4C5FMD6BDiDiKVc",
        'title': title,
        'body': body,
      }),
    );
    print("28 FirebaseApi.dart ,  Notification token : ${token}");
    print("29 FirebaseApi.dart ,  Notification response : ${response.body}");

    if (response.statusCode == 200) {
      print("✅ Notification sent!");
    } else {
      print("❌ Failed to send: ${response.body}");
    }
  }

}