import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Screens in the same folder (lib/screens/)
import 'edit_profile_screen.dart';
import 'select_currency_screen.dart';
import 'help_center_screen.dart';
import 'reset_password_screen.dart';
import 'login_screen.dart';

// Going up one level to reach the providers folder
import '../providers/theme_provider_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification preferences — loaded from Firestore
  bool _notifBudgetAlerts = true;
  bool _notifMonthlySummary = true;
  bool _isLoadingPrefs = true;

  final _db = FirebaseFirestore.instance;
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _loadNotificationPrefs();
  }

  /// Load saved notification preferences from Firestore.
  Future<void> _loadNotificationPrefs() async {
    try {
      if (_uid == null) return;
      final doc = await _db.collection('users').doc(_uid).get();
      final data = doc.data() ?? {};
      if (mounted) {
        setState(() {
          _notifBudgetAlerts = data['notifBudgetAlerts'] ?? true;
          _notifMonthlySummary = data['notifMonthlySummary'] ?? true;
          _isLoadingPrefs = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingPrefs = false);
    }
  }

  /// Persist a single notification preference to Firestore.
  Future<void> _saveNotifPref(String field, bool value) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .set({field: value}, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(
              color: Color(0xFF1E3A34), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const EditProfileScreen()),
              ),
              child: const CircleAvatar(
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, color: Colors.white),
              ),
            ),
          )
        ],
      ),
      body: _isLoadingPrefs
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2B90B6)))
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: ListView(
                children: [
                  const SizedBox(height: 10),

                  // ── THEME ──────────────────────────────────────────
                  _buildSettingItem(
                    context,
                    icon: Icons.nightlight_round,
                    title: "Theme",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ThemeProviderScreen()),
                    ),
                  ),

                  // ── PASSWORD ───────────────────────────────────────
                  _buildSettingItem(
                    context,
                    icon: Icons.lock_outline,
                    title: "Password",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ResetPasswordScreen()),
                    ),
                  ),

                  // ── CURRENCY ───────────────────────────────────────
                  _buildSettingItem(
                    context,
                    icon: Icons.currency_exchange,
                    title: "Change Currency",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SelectCurrencyScreen()),
                    ),
                  ),

                  // ── NOTIFICATION PREFERENCES ───────────────────────
                  _buildSectionLabel("Notifications"),
                  _buildSwitchTile(
                    icon: Icons.notifications_active_outlined,
                    title: "Budget Alerts",
                    subtitle: "Get notified when reaching 80% or 100% of budget",
                    value: _notifBudgetAlerts,
                    onChanged: (val) {
                      setState(() => _notifBudgetAlerts = val);
                      _saveNotifPref('notifBudgetAlerts', val);
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.calendar_month_outlined,
                    title: "Monthly Summary",
                    subtitle: "Receive a monthly income vs expense report",
                    value: _notifMonthlySummary,
                    onChanged: (val) {
                      setState(() => _notifMonthlySummary = val);
                      _saveNotifPref('notifMonthlySummary', val);
                    },
                  ),

                  const SizedBox(height: 8),

                  // ── DATA ───────────────────────────────────────────
                  _buildSectionLabel("Data"),
                  _buildSettingItem(
                    context,
                    icon: Icons.ios_share,
                    title: "Export data",
                    onTap: () {
                      // Future: Implement CSV export
                    },
                  ),
                  _buildSettingItem(
                    context,
                    icon: Icons.save_outlined,
                    title: "Backup & Restore",
                    onTap: () {
                      // Future: Implement Firebase Cloud Backup
                    },
                  ),
                  _buildSettingItem(
                    context,
                    icon: Icons.delete_outline,
                    title: "Delete & Reset",
                    iconColor: Colors.red,
                    onTap: () => _showDeleteConfirmation(context),
                  ),

                  // ── SUPPORT ────────────────────────────────────────
                  _buildSectionLabel("Support"),
                  _buildSettingItem(
                    context,
                    icon: Icons.help_outline,
                    title: "Help & Support",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const HelpCenterScreen()),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // ── LOGOUT ─────────────────────────────────────────
                  Center(
                    child: TextButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (context) => const LoginScreen()),
                            (route) => false,
                          );
                        }
                      },
                      child: const Text(
                        "Logout",
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ─── Helper Widgets ───────────────────────────────────────────────────────────

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6, left: 4),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: Colors.green),
        title: Text(title,
            style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        value: value,
        activeColor: const Color(0xFF2B90B6),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = Colors.green,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          style:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  // ── Delete confirmation dialog with actual Firestore deletion ──
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete All Data?"),
        content: const Text(
            "This will permanently erase all your transactions, categories, and notifications. This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _deleteAllUserData();
            },
            child:
                const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Deletes all sub-collections and user fields from Firestore.
  Future<void> _deleteAllUserData() async {
    if (_uid == null) return;

    final userRef = _db.collection('users').doc(_uid);
    final collections = ['transactions', 'categories', 'notifications'];

    try {
      // Delete all documents in each sub-collection
      for (final col in collections) {
        final snapshot = await userRef.collection(col).get();
        final batch = _db.batch();
        for (final doc in snapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }

      // Reset the user document's balance fields (keep profile info)
      await userRef.set({
        'totalBalance': 0.0,
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("All data has been deleted."),
            backgroundColor: Colors.redAccent,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Delete failed: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}
