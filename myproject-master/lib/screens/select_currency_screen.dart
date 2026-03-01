import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard_screen.dart';

class SelectCurrencyScreen extends StatefulWidget {
  const SelectCurrencyScreen({super.key});

  @override
  State<SelectCurrencyScreen> createState() => _SelectCurrencyScreenState();
}

class _SelectCurrencyScreenState extends State<SelectCurrencyScreen> {
  static const Color kTealColor = Color(0xFF2B90B6);

  String _selectedCurrency = "LKR - Sri Lankan Rupee";
  bool _isSaving = false;
  bool _isLoading = true;

  final List<String> _currencies = [
    "USD - US Dollar",
    "LKR - Sri Lankan Rupee",
    "EUR - Euro",
    "INR - Indian Rupee",
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedCurrency();
  }

  /// Load the currency previously saved in Firestore for this user.
  Future<void> _loadSavedCurrency() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        final saved = doc.data()?['currency'] as String?;
        if (saved != null && _currencies.contains(saved) && mounted) {
          setState(() => _selectedCurrency = saved);
        }
      }
    } catch (e) {
      debugPrint('Currency load error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Save the selected currency to Firestore and navigate to Dashboard.
  Future<void> _confirmSelection() async {
    setState(() => _isSaving = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .set({'currency': _selectedCurrency}, SetOptions(merge: true));
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save currency: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Base Currency",
          style: TextStyle(color: kTealColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kTealColor))
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 25.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    Image.asset('assets/images/Currency.png', height: 100),
                    const SizedBox(height: 15),
                    const Text(
                      "Select your primary currency",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A535C),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "This will be used for all your budget tracking and reports.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                    const SizedBox(height: 30),

                    // Currency list
                    Expanded(
                      child: ListView.builder(
                        itemCount: _currencies.length,
                        itemBuilder: (context, index) {
                          final currency = _currencies[index];
                          final isSelected = _selectedCurrency == currency;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? kTealColor.withValues(alpha: .05)
                                  : Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? kTealColor
                                    : Colors.grey.shade300,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: RadioListTile<String>(
                              title: Text(
                                currency,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? kTealColor
                                      : Colors.black87,
                                ),
                              ),
                              value: currency,
                              groupValue: _selectedCurrency,
                              activeColor: kTealColor,
                              onChanged: (String? value) {
                                if (value != null) {
                                  setState(() => _selectedCurrency = value);
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),

                    // Confirm button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kTealColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isSaving ? null : _confirmSelection,
                        child: _isSaving
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                            : const Text(
                                "Confirm Selection",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }
}
