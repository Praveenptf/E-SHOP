import 'package:e_commercee_app/bloc/auth/auth_bloc.dart';
import 'package:e_commercee_app/bloc/auth/auth_event.dart';
import 'package:e_commercee_app/bloc/auth/auth_state.dart';
import 'package:e_commercee_app/bloc/cart/cart_bloc.dart';
import 'package:e_commercee_app/bloc/cart/cart_event.dart';
import 'package:e_commercee_app/bloc/order/order_bloc.dart';
import 'package:e_commercee_app/bloc/order/order_event.dart';
import 'package:e_commercee_app/bloc/product/product_bloc.dart';
import 'package:e_commercee_app/bloc/wishlist/wishlist_bloc.dart';
import 'package:e_commercee_app/bloc/wishlist/wishlist_event.dart';
import 'package:e_commercee_app/services/storage_service.dart';
import 'package:e_commercee_app/view/home_navigation_screen.dart';
import 'package:e_commercee_app/view/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(392, 850),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => AuthBloc()..add(CheckAuthStatus()),
            ),
            BlocProvider(create: (context) => ProductBloc()),
            BlocProvider(create: (context) => CartBloc()..add(LoadCart())),
            BlocProvider(
              create: (context) => WishlistBloc()..add(LoadWishlist()),
            ),
            BlocProvider(create: (context) => OrderBloc()..add(LoadOrders())),
          ],
          child: MaterialApp(
            title: 'E-Commerce App',
            debugShowCheckedModeBanner: false,
            home: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is AuthLoading || state is AuthInitial) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                if (state is Authenticated) {
                  return const HomeNavigationScreen();
                }

                return const LoginScreen();
              },
            ),
          ),
        );
      },
    );
  }
}
