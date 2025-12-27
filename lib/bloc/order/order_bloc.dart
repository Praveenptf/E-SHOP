import 'package:e_commercee_app/bloc/order/order_event.dart';
import 'package:e_commercee_app/bloc/order/order_state.dart';
import 'package:e_commercee_app/models/order_model.dart';
import 'package:e_commercee_app/services/storage_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc() : super(OrderInitial()) {
    on<LoadOrders>(_onLoadOrders);
    on<CreateOrder>(_onCreateOrder);
  }

  void _onLoadOrders(LoadOrders event, Emitter<OrderState> emit) {
    try {
      final user = StorageService.getCurrentUser();
      if (user != null) {
        final orders = StorageService.getUserOrders(user.id);
        emit(OrderLoaded(orders: orders));
      } else {
        emit(const OrderError('User not logged in'));
      }
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onCreateOrder(
    CreateOrder event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());

    try {
      final user = StorageService.getCurrentUser();
      if (user == null) {
        emit(const OrderError('User not logged in'));
        return;
      }

      final order = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: user.id,
        items: event.items,
        totalAmount: event.totalAmount,
        status: 'confirmed',
        shippingAddress: event.shippingAddress ?? user.address,
        phoneNumber: event.phoneNumber ?? user.phone,
        createdAt: DateTime.now(),
      );

      await StorageService.saveOrder(order);
      emit(OrderCreated(order));

      // Reload orders after creation
      final orders = StorageService.getUserOrders(user.id);
      emit(OrderLoaded(orders: orders));
    } catch (e) {
      emit(OrderError('Failed to create order: ${e.toString()}'));
    }
  }
}
