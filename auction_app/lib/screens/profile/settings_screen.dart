import 'package:flutter/material.dart';

import 'theme_settings_screen.dart';
import 'language_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../listings/listings_screen.dart';
import '../my_bids/my_bids_screen.dart';
import 'edit_profile_screen.dart';
import 'security_settings_screen.dart';
import '../auctions/notifications/notifications_screen.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();

  String _username = 'User';
  String _email = 'user@example.com';
  String _fullName = 'Auction User';
  String _phone = '';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _authService.getProfile();

      if (!mounted) return;

      setState(() {
        _username = data['_username']?.toString() ?? _username;
        _email = data['_email']?.toString() ?? _email;
        _fullName = data['full_name']?.toString() ?? _fullName;
        _phone = data['phone']?.toString() ?? _phone;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Text(_error!),
        ),
      );
    }

    return _buildProfile(context);
  }

  Widget _buildProfile(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor ??
            Theme.of(context).colorScheme.surface,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(context),

            const SizedBox(height: 24),

            _buildAccountSection(context),

            const SizedBox(height: 24),

            _buildActivitySection(context),

            const SizedBox(height: 24),

            _buildSettingsSection(context),

            const SizedBox(height: 24),

            _buildSupportSection(context),

            const SizedBox(height: 24),

            _buildLogoutButton(context),

            const SizedBox(height: 20),

            Center(
              child: Text(
                'Auction App • Version 1.0.0',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // PROFILE HEADER
  // --------------------------------------------------

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: AppTheme.navy.withValues(alpha: 0.1),
            child: Text(
              _getInitials(),
              style: const TextStyle(
                color: AppTheme.navy,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            _fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            '@$_username',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _email,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_user,
                  color: Colors.green,
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  'Account Active',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showEditProfileDialog(context),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Profile'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.navy,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                side: const BorderSide(
                  color: AppTheme.navy,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials() {
    final name = _fullName.trim();

    if (name.isEmpty) {
      return 'U';
    }

    final parts = name.split(' ');

    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return name.substring(0, 1).toUpperCase();
  }

  // --------------------------------------------------
  // ACCOUNT SECTION
  // --------------------------------------------------

  Widget _buildAccountSection(BuildContext context) {
    return _buildSection(
      title: 'Account',
      children: [
        _buildMenuItem(
          icon: Icons.person_outline,
          title: 'Personal Information',
          subtitle: 'Manage your account details',
          onTap: () => _showEditProfileDialog(context),
        ),

        _buildMenuItem(
          icon: Icons.security_outlined,
          title: 'Security',
          subtitle: 'Password and account security',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SecuritySettingsScreen(
                  onChangePassword: (data) async {
                    await _authService.changePassword(
                      currentPassword:
                          data.currentPassword,
                      newPassword: data.newPassword,
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // --------------------------------------------------
  // ACTIVITY SECTION
  // --------------------------------------------------

  Widget _buildActivitySection(BuildContext context) {
    return _buildSection(
      title: 'My Activity',
      children: [
        _buildMenuItem(
          icon: Icons.inventory_2_outlined,
          title: 'My Listings',
          subtitle: 'Manage your auction listings',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const ListingsScreen(),
              ),
            );
          },
        ),

        _buildMenuItem(
          icon: Icons.gavel,
          title: 'My Bids',
          subtitle: 'View your bidding history',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const MyBidsScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SETTINGS
  // --------------------------------------------------

  Widget _buildSettingsSection(BuildContext context) {
    return _buildSection(
      title: 'Preferences',
      children: [
        _buildMenuItem(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          subtitle: 'Auction updates and reminders',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const NotificationsScreen(),
              ),
            );
          },
        ),

        _buildMenuItem(
          icon: Icons.language,
          title: 'Language',
          subtitle: 'English',
         onTap: () async {
  final selectedLanguage = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const LanguageScreen(),
    ),
  );

  if (selectedLanguage != null) {
    // Language selected successfully
  }
},
        ),

        _buildMenuItem(
          icon: Icons.palette_outlined,
          title: 'Appearance',
          subtitle: 'Theme preferences',
         onTap: () async {
  final selectedTheme = await Navigator.push<ThemeMode>(
    context,
    MaterialPageRoute(
      builder: (context) => const ThemeSettingsScreen(),
    ),
  );

  if (selectedTheme != null) {
    // We will connect this to the app-wide theme manager.
  }
},
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SUPPORT
  // --------------------------------------------------

  Widget _buildSupportSection(BuildContext context) {
    return _buildSection(
      title: 'Support',
      children: [
        _buildMenuItem(
          icon: Icons.help_outline,
          title: 'Help Center',
          subtitle: 'Frequently asked questions',
          onTap: () {
            _showSupportDialog(context);
          },
        ),

        _buildMenuItem(
          icon: Icons.info_outline,
          title: 'About',
          subtitle: 'About our auction platform',
          onTap: () {
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: const Text('About'),
                  content: const Text(
                    'Auction App\n\n'
                    'A platform for discovering, bidding on, '
                    'and managing auction listings.\n\n'
                    'Version 1.0.0',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SECTION CONTAINER
  // --------------------------------------------------

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 4,
            bottom: 12,
          ),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // MENU ITEM
  // --------------------------------------------------

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 21,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // EDIT PROFILE DIALOG
  // --------------------------------------------------

  void _showEditProfileDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          fullName: _fullName,
          username: _username,
          email: _email,
          phone: _phone,
          onSave: (data) async {
            final messenger = ScaffoldMessenger.of(context);

            final result = await _authService.updateProfile(
              fullName: data.fullName,
              username: data.username,
              email: data.email,
              phone: data.phone,
            );

            if (!mounted) return;

            setState(() {
              _fullName = result['full_name']?.toString() ??
                  data.fullName;
              _username = result['username']?.toString() ??
                  data.username;
              _email = result['email']?.toString() ??
                  data.email;
              _phone = result['phone']?.toString() ??
                  data.phone;
            });

            if (!mounted) return;

            messenger.showSnackBar(
              const SnackBar(
                content: Text('Profile updated successfully.'),
              ),
            );
          },
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SUPPORT DIALOG
  // --------------------------------------------------

  void _showSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Help & Support'),
          content: const Text(
            'Need assistance using the auction platform? '
            'Support functionality will be connected here.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }


  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmLogout(context),
        icon: const Icon(
          Icons.logout,
          color: Colors.red,
        ),
        label: const Text(
          'Logout',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
          ),
          side: BorderSide(
            color: Colors.red.withValues(alpha: 0.3),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                await _authService.logout();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const LoginScreen(),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // MESSAGE
}
