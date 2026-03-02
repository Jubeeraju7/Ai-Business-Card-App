import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contact_model.dart';

class GoogleSheetsService {

  final String scriptUrl =
      "https://script.google.com/macros/s/AKfycbxeOsyzBssMgo87qv_2jwYXxAait2tSa6LvJoRe6tqxn1QOY1sRCpCkE2N-FDMudH1r/exec";

  Future<bool> saveContact(ContactModel contact) async {

    try {

      final response = await http.post(
        Uri.parse(scriptUrl),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({
          "name": contact.name,
          "company": contact.company,
          "phone": contact.phone,
          "email": contact.email,
          "website": contact.website,
          "address": contact.address,
          "date": DateTime.now().toString(),
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }

    } catch (e) {
      print("Google Sheets Error: $e");
      return false;
    }
  }
}