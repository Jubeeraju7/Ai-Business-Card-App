import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ai_business_card/services/ocr_service.dart';
import 'package:ai_business_card/models/contact_model.dart';
import 'package:ai_business_card/services/google_sheets_service.dart';
import 'package:ai_business_card/core/utils/card_parse.dart';
import 'package:ai_business_card/features/dashboard/dashboard_screens.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  File? frontImage;
  File? backImage;
  final picker = ImagePicker();
  ContactModel? contact;
  Future pickFront() async {
    final img = await picker.pickImage(source: ImageSource.camera);
    if (img != null) {
      setState(() {
        frontImage = File(img.path);
      });
    }
  }

  Future pickBack() async {
    final img = await picker.pickImage(source: ImageSource.camera);
    if (img != null) {
      setState(() {
        backImage = File(img.path);
      });
    }
  }

  Future processCard() async {
    if (frontImage == null) return;
    final ocr = OCRService();
    String text = await ocr.extractText(frontImage!);
    contact = ContactModel(
      name: CardParser.extractName(text) ?? "",
      company: CardParser.extractCompany(text) ?? "",
      phone: CardParser.extractPhone(text) ?? "",
      email: CardParser.extractEmail(text) ?? "",
      website: CardParser.extractWebsite(text) ?? "",
      address: CardParser.extractWebsite(text) ?? "",
    );

    setState(() {});
  }

  Future saveContact() async {
    if (contact == null) return;

    bool success = await GoogleSheetsService().saveContact(contact!);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Contact saved to Google Sheets")),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to save contact")));
    }
  }

  Future viewDetails() async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DashboardScreen(contact: contact!)),
    );
  }

  Widget imagePreview(File? image, String label) {
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: image == null
          ? Center(
              child: Text(
                label,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(image, fit: BoxFit.cover),
            ),
    );
  }

  Widget contactTile(IconData icon, String text) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Business Card Scanner"),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Upload Visiting Card",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),
            imagePreview(frontImage, "Front Image"),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: pickFront,
              icon: const Icon(Icons.camera_alt),
              label: const Text("Capture Front"),
            ),
            const SizedBox(height: 20),
            imagePreview(backImage, "Back Image"),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: pickBack,
              icon: const Icon(Icons.camera),
              label: const Text("Capture Back"),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(15),
              ),
              onPressed: processCard,
              child: const Text(
                "Extract Card Details",
                style: TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 20),

            if (contact != null)
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    contactTile(Icons.person, contact!.name),
                    contactTile(Icons.business, contact!.company),
                    contactTile(Icons.phone, contact!.phone),
                    contactTile(Icons.email, contact!.email),
                    contactTile(Icons.language, contact!.website),
                    contactTile(
                      Icons.add_circle_outline_sharp,
                      contact!.address.toString(),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: ElevatedButton.icon(
                        onPressed: saveContact,
                        icon: const Icon(Icons.save),
                        label: const Text("Save to Google Sheets"),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 45),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: ElevatedButton.icon(
                        onPressed: viewDetails,
                        icon: const Icon(Icons.save),
                        label: const Text("View Details"),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 45),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
