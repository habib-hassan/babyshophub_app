import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/auth_viewmodel.dart';
import '../../app/routes.dart'; // AppRoutes import karein

class ProfileScreen extends StatelessWidget {
  static const routeName = '/profile';
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: Colors.pink[400],
            ),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(authViewModel, context),
            _buildMenuItems(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AuthViewModel authViewModel, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.pink[100],
            child: Icon(
              Icons.person,
              size: 50,
              color: Colors.pink[400],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            authViewModel.user?.name ?? 'Guest User',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            authViewModel.user?.email ?? 'Login to access your account',
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 20),
          if (authViewModel.token == null)
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.login);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink[400],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'Login / Register',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildHeaderButton(
                  icon: Icons.edit,
                  label: 'Edit Profile',
                  onPressed: () {
                    // Edit profile functionality
                  },
                ),
                const SizedBox(width: 16),
                _buildHeaderButton(
                  icon: Icons.person_add,
                  label: 'Invite Friends',
                  onPressed: () {
                    // Invite friends functionality
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.pink[400],
        side: BorderSide(color: Colors.pink[100]!),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildMenuItems(BuildContext context) {
    final authVM = context.read<AuthViewModel>();
    final isLoggedIn = authVM.token != null;

    final menuItems = [
      {
        'icon': Icons.shopping_bag_outlined,
        'title': 'My Orders',
        'subtitle': 'View your order history',
        'color': Colors.blue,
        'route': AppRoutes.orders,
        'requiresLogin': true,
      },
      {
        'icon': Icons.location_on_outlined,
        'title': 'Shipping Address',
        'subtitle': 'Manage your addresses',
        'color': Colors.green,
        'route': AppRoutes.addresses,
        'requiresLogin': true,
      },
      {
        'icon': Icons.payment_outlined,
        'title': 'Payment Methods',
        'subtitle': 'Manage your payment options',
        'color': Colors.amber,
        'route': AppRoutes.payments,
        'requiresLogin': true,
      },
      {
        'icon': Icons.favorite_outline,
        'title': 'My Wishlist',
        'subtitle': 'View your saved items',
        'color': Colors.pink,
        'route': AppRoutes.wishlist,
        'requiresLogin': true,
      },
      {
        'icon': Icons.reviews_outlined,
        'title': 'My Reviews',
        'subtitle': 'View and manage your reviews',
        'color': Colors.purple,
        'route': AppRoutes.reviews,
        'requiresLogin': true,
      },
      {
        'icon': Icons.notifications_outlined,
        'title': 'Notifications',
        'subtitle': 'Manage your notification preferences',
        'color': Colors.teal,
        'route': AppRoutes.notifications,
        'requiresLogin': false,
      },
      {
        'icon': Icons.help_outline,
        'title': 'Help & Support',
        'subtitle': 'FAQ and contact support',
        'color': Colors.orange,
        'route': AppRoutes.helpSupport,
        'requiresLogin': false,
      },
      {
        'icon': Icons.settings_outlined,
        'title': 'Settings',
        'subtitle': 'App settings and preferences',
        'color': Colors.grey,
        'route': AppRoutes.settings,
        'requiresLogin': false,
      },
      if (isLoggedIn)
        {
          'icon': Icons.logout,
          'title': 'Logout',
          'subtitle': 'Sign out from your account',
          'color': Colors.red,
          'route': '/logout',
          'requiresLogin': true,
        },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: menuItems.map((item) {
          final requiresLogin = item['requiresLogin'] as bool;
          final isEnabled = !requiresLogin || isLoggedIn;

          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (item['color'] as Color).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                item['icon'] as IconData,
                color: item['color'] as Color,
                size: 20,
              ),
            ),
            title: Text(
              item['title'] as String,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isEnabled ? Colors.black87 : Colors.grey,
              ),
            ),
            subtitle: Text(
              item['subtitle'] as String,
              style: TextStyle(
                fontSize: 12,
                color: isEnabled ? Colors.grey[600] : Colors.grey[400],
              ),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: isEnabled ? Colors.grey[400] : Colors.grey[300],
            ),
            onTap: isEnabled ? () {
              final route = item['route'] as String;
              if (route == '/logout') {
                _showLogoutDialog(context);
              } else {
                Navigator.pushNamed(context, route);
              }
            } : null,
          );
        }).toList(),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<AuthViewModel>().logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                    (route) => false,
              );
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}