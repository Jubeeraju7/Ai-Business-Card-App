import 'dart:io';
import 'scan_event.dart';
import 'scan_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ai_business_card/services/ocr_service.dart';
import 'package:ai_business_card/models/contact_model.dart';
import 'package:ai_business_card/core/utils/card_parse.dart';
import 'package:ai_business_card/services/google_sheets_service.dart';

class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final ImagePicker picker = ImagePicker();

  File? frontImage;
  File? backImage;

  final OCRService ocrService = OCRService();
  final GoogleSheetsService sheetsService = GoogleSheetsService();

  ScanBloc() : super(ScanInitial()) {

    /// Pick Front Image
    on<PickFrontImageEvent>((event, emit) async {
      final image = await picker.pickImage(source: ImageSource.camera);

      if (image != null) {
        frontImage = File(image.path);

        emit(ScanImageSelected(
          frontImage: frontImage,
          backImage: backImage,
        ));
      }
    });

    /// Pick Back Image
    on<PickBackImageEvent>((event, emit) async {
      final image = await picker.pickImage(source: ImageSource.camera);

      if (image != null) {
        backImage = File(image.path);

        emit(ScanImageSelected(
          frontImage: frontImage,
          backImage: backImage,
        ));
      }
    });

    /// Process OCR
    on<ProcessCardEvent>((event, emit) async {
      emit(ScanLoading());

      try {

        String frontText =
            await ocrService.extractText(event.frontImage);

        String backText = "";

        if (event.backImage != null) {
          backText =
              await ocrService.extractText(event.backImage!);
        }

        String fullText = "$frontText\n$backText";

        final contact = ContactModel(
          name: CardParser.extractName(fullText) ?? "Unknown",
          company: CardParser.extractCompany(fullText) ?? "",
          phone: CardParser.extractPhone(fullText) ?? "",
          email: CardParser.extractEmail(fullText) ?? "",
          website: CardParser.extractWebsite(fullText) ?? "",
        );

        emit(ScanSuccess(contact));

      } catch (e) {
        emit(ScanError("Failed to process card"));
      }
    });

    /// Save to Google Sheets
    on<SaveContactEvent>((event, emit) async {

      if (state is ScanSuccess) {

        final contact = (state as ScanSuccess).contact;

        await sheetsService.saveContact(contact);

        emit(ScanSaved());
      }

    });

  }
}