import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contact_model.dart';

class GoogleSheetsService {

  /// Replace with your Google Apps Script Web App URL
  final String scriptUrl =
      "https://script.google.com/macros/s/YOUR_SCRIPT_ID/exec";

  /// Send contact data to Google Sheets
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
          "address" : contact.address,
          "date": DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception("Failed to save contact");
      }

    } catch (e) {
      print("Google Sheets Error: $e");
      return false;
    }
  }
}