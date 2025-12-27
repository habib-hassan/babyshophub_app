import 'package:flutter/material.dart';
import '../views/splash/splash_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/home/home_screen.dart';
import '../views/cart/cart_screen.dart';
import '../views/categories/categories_screen.dart';
import '../views/products/product_detail_screen.dart';
import '../views/products/product_list_screen.dart';
import '../views/profile/profile_screen.dart';
import '../views/profile/add_address_screen.dart';
import '../views/profile/addresses_screen.dart';
import '../views/profile/reviews_screen.dart';
import '../views/orders/orders_screen.dart';
import '../views/orders/order_details_screen.dart';
import '../views/wishlist/wishlist_screen.dart';
import '../views/profile/notifications_screen.dart';
import '../views/settings/help_support_screen.dart';
import '../views/settings/settings_screen.dart';
import '../models/address_model.dart';
import '../views/checkout/checkout_screen.dart'; // ADDED
import '../views/checkout/payment_screen.dart'; // ADDED

class AppRoutes {
  // Route names
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String cart = '/cart';
  static const String categories = '/categories';
  static const String productList = '/product-list';
  static const String productDetail = '/product-detail';
  static const String profile = '/profile';
  static const String addAddress = '/add-address';
  static const String addresses = '/addresses';
  static const String reviews = '/reviews';
  static const String orders = '/orders';
  static const String orderDetails = '/order-details';
  static const String wishlist = '/wishlist';
  static const String notifications = '/notifications';
  static const String helpSupport = '/help-support';
  static const String settings = '/settings';
  static const String checkout = '/checkout'; // ADDED
  static const String payments = '/payments'; // ADDED

  // Routes map
  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    home: (_) => const HomeScreen(),
    cart: (_) => const CartScreen(),
    categories: (_) => const CategoriesScreen(),
    productList: (_) => const ProductListScreen(),
    profile: (_) => const ProfileScreen(),
    addresses: (_) => const AddressesScreen(),
    reviews: (_) => const ReviewsScreen(),
    orders: (_) => const OrdersScreen(),
    orderDetails: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      return OrderDetailsScreen(orderId: args is int ? args : 0);
    },
    wishlist: (_) => const WishlistScreen(),
    notifications: (_) => const NotificationsScreen(),
    helpSupport: (_) => const HelpSupportScreen(),
    settings: (_) => const SettingsScreen(),
    checkout: (_) => const CheckoutScreen(), // ADDED
    payments: (_) => const PaymentScreen(), // ADDED
    productDetail: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is int) {
        return ProductDetailScreen(productId: args);
      }
      return const ProductDetailScreen(productId: 0);
    },
    addAddress: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      // FIXED: Added type cast for AddressModel
      return AddAddressScreen(
        address: args is AddressModel ? args : null,
      );
    },
  };
}