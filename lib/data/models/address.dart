import 'package:equatable/equatable.dart';

class DeliveryAddress extends Equatable {
  final String label;
  final String fullAddress;

  const DeliveryAddress({required this.label, required this.fullAddress});

  @override
  List<Object?> get props => [label, fullAddress];
}
