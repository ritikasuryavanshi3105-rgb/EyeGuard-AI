import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/dummy_data.dart';
import '../utils/constants.dart';
import '../widgets/custom_card.dart';
import 'login_screen.dart';

/// 10. Profile & Settings Screen with Backend Host Configuration
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late bool _darkMode;
  late bool _notifications;
  final TextEditingController _hostController = TextEditingController();
  bool _isTestingConnection = false;
  String? _connectionStatus;
  bool? _isConnectionSuccessful;

  @override
  void initState() {
    super.initState();
    _darkMode = DummyDataService.defaultUser.darkModeEnabled;
    _notifications = DummyDataService.defaultUser.notificationsEnabled;
    _hostController.text = AppConstants.customServerHost ?? '';
  }

  @override
  void dispose() {
    _hostController.dispose();
    super.dispose();
  }

  void _testConnection() async {
    setState(() {
      _isTestingConnection = true;
      _connectionStatus = null;
      _isConnectionSuccessful = null;
    });

    final hostText = _hostController.text.trim();
    AppConstants.customServerHost = hostText.isEmpty ? null : hostText;

    final health = await AIService.checkBackendHealth();

    if (!mounted) return;

    setState(() {
      _isTestingConnection = false;
      if (health != null && health['status'] == 'online') {
        _isConnectionSuccessful = true;
        _connectionStatus = 'Connected: EyeGuard AI (${health['model_architecture']})';
      } else {
        _isConnectionSuccessful = false;
        _connectionStatus = 'Failed to connect to ${AppConstants.baseUrl}. Ensure server is running.';
      }
    });
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out of EyeGuard AI?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.errorColor),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = DummyDataService.defaultUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // User Header Card
            CustomCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundImage: NetworkImage(user.avatarUrl),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppConstants.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  Text(
                    user.phone,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Backend Server Configuration Card
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.dns_rounded, color: AppConstants.primaryColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Backend Server Configuration',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Active Base URL: ${AppConstants.baseUrl}',
                    style: const TextStyle(fontSize: 12, color: AppConstants.primaryDark, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _hostController,
                    decoration: InputDecoration(
                      hintText: 'e.g. 192.168.1.50 or 10.0.2.2',
                      labelText: 'Custom Server Host / IP (Optional)',
                      isDense: true,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.check_rounded, color: AppConstants.primaryColor),
                        onPressed: () {
                          final hostText = _hostController.text.trim();
                          setState(() {
                            AppConstants.customServerHost = hostText.isEmpty ? null : hostText;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Updated Base URL to: ${AppConstants.baseUrl}')),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isTestingConnection ? null : _testConnection,
                        icon: _isTestingConnection
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.network_check_rounded, size: 18),
                        label: const Text('Test Connection', style: TextStyle(fontSize: 12)),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          _hostController.clear();
                          setState(() {
                            AppConstants.customServerHost = null;
                            _connectionStatus = null;
                            _isConnectionSuccessful = null;
                          });
                        },
                        child: const Text('Reset', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                  if (_connectionStatus != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _isConnectionSuccessful == true ? Colors.green.shade50 : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _isConnectionSuccessful == true ? Colors.green : Colors.red,
                        ),
                      ),
                      child: Text(
                        _connectionStatus!,
                        style: TextStyle(
                          fontSize: 12,
                          color: _isConnectionSuccessful == true ? Colors.green.shade900 : Colors.red.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Metrics Summary Row
            Row(
              children: [
                Expanded(
                  child: CustomCard(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    child: Column(
                      children: [
                        const Text(
                          'Total Scans',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.totalScans}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomCard(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    child: Column(
                      children: [
                        const Text(
                          'Health Score',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.healthScore}/100',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Settings Options List
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildListTile(
                    icon: Icons.person_outline_rounded,
                    title: 'Edit Profile',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile edit modal opened')),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined, color: AppConstants.primaryColor),
                    title: const Text('Dark Mode', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                    value: _darkMode,
                    activeThumbColor: AppConstants.primaryColor,
                    onChanged: (val) {
                      setState(() => _darkMode = val);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Dark Mode ${val ? "Enabled" : "Disabled"}')),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_none_rounded, color: AppConstants.primaryColor),
                    title: const Text('Notifications', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                    value: _notifications,
                    activeThumbColor: AppConstants.primaryColor,
                    onChanged: (val) {
                      setState(() => _notifications = val);
                    },
                  ),
                  const Divider(height: 1),
                  _buildListTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  _buildListTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & Support',
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Logout Button
            OutlinedButton.icon(
              onPressed: _handleLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppConstants.errorColor,
                side: const BorderSide(color: AppConstants.errorColor),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppConstants.primaryColor),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: onTap,
    );
  }
}
