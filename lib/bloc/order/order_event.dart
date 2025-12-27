import 'package:e_commercee_app/models/cart_model.dart';
import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrders extends OrderEvent {}

class CreateOrder extends OrderEvent {
  final List<CartItem> items;
  final double totalAmount;
  final String? shippingAddress;
  final String? phoneNumber;

  const CreateOrder({
    required this.items,
    required this.totalAmount,
    this.shippingAddress,
    this.phoneNumber,
  });

  @override
  List<Object?> get props => [items, totalAmount, shippingAddress, phoneNumber];
}
