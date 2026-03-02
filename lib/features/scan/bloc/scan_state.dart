import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:ai_business_card/models/contact_model.dart';

abstract class ScanState extends Equatable {
  const ScanState();

  @override
  List<Object?> get props => [];
}

class ScanInitial extends ScanState {}

class ScanLoading extends ScanState {}

class ScanImageSelected extends ScanState {
  final File? frontImage;
  final File? backImage;

  const ScanImageSelected({this.frontImage, this.backImage});

  @override
  List<Object?> get props => [frontImage, backImage];
}

class ScanSuccess extends ScanState {
  final ContactModel contact;

  const ScanSuccess(this.contact);

  @override
  List<Object?> get props => [contact];
}

class ScanSaved extends ScanState {}

class ScanError extends ScanState {
  final String message;

  const ScanError(this.message);

  @override
  List<Object?> get props => [message];
}