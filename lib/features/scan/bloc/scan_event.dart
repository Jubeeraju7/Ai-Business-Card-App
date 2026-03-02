import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class ScanEvent extends Equatable {
  const ScanEvent();

  @override
  List<Object?> get props => [];
}

class PickFrontImageEvent extends ScanEvent {}

class PickBackImageEvent extends ScanEvent {}

class ProcessCardEvent extends ScanEvent {
  final File frontImage;
  final File? backImage;

  const ProcessCardEvent({
    required this.frontImage,
    this.backImage,
  });

  @override
  List<Object?> get props => [frontImage, backImage];
}

class SaveContactEvent extends ScanEvent {}