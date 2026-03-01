import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final Color kTealColor = const Color(0xFF2B90B6);

  // Support message form
  final _messageController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  final List<Map<String, String>> _faqs = [
    {
      "question": "How do I change my default currency?",
      "answer":
          "Go to Settings > Change Currency. Select your preferred currency and tap Confirm Selection — it will be saved to your profile."
    },
    {
      "question": "How do I add a new expense?",
      "answer":
          "Tap the '+' button in the center of the bottom navigation bar. Enter the amount, select a category, and ensure 'Expense' is selected before saving."
    },
    {
      "question": "Is my data stored safely?",
      "answer":
          "Yes, we use Firebase Firestore with secure authentication. Your financial data is linked only to your private account and protected by Firestore security rules."
    },
    {
      "question": "Can I use the app offline?",
      "answer":
          "The app requires an internet connection to sync your data in real-time. Offline support is planned for a future update."
    },
    {
      "question": "How do I reset my password?",
      "answer":
          "On the login screen, tap 'Forgot Password'. We will send a reset link to your registered email address. You can also change it in Settings > Password."
    },
    {
      "question": "How do budget alerts work?",
      "answer":
          "When you reach 80% or 100% of a category's budget, you'll receive an in-app notification. You can toggle this in Settings > Notifications."
    },
  ];

  Future<void> _contactSupport() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@smartbudget.com',
      query: 'subject=Support Request&body=Hello Team,',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  /// Save the support message to Firestore under `support_messages` collection.
  Future<void> _sendSupportMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please type a message first.")),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('support_messages').add({
        'uid': user?.uid ?? 'anonymous',
        'email': user?.email ?? 'unknown',
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'open', // 'open' | 'resolved'
      });

      _messageController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Message sent! We'll get back to you soon."),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to send: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Help Center",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: kTealColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── HEADER ────────────────────────────────────────────────
            Center(
              child: Column(
                children: [
                  Icon(Icons.help_center_rounded, size: 80, color: kTealColor),
                  const SizedBox(height: 10),
                  const Text(
                    "How can we help you?",
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "Browse FAQs or send us a message",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // ── FAQ SECTION ───────────────────────────────────────────
            const Text(
              "Frequently Asked Questions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ..._faqs.map(
              (faq) => ExpansionTile(
                title: Text(faq['question']!,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                iconColor: kTealColor,
                textColor: kTealColor,
                childrenPadding: const EdgeInsets.all(15),
                children: [
                  Text(
                    faq['answer']!,
                    style: const TextStyle(height: 1.5, color: Colors.black87),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // ── SEND A MESSAGE FORM ───────────────────────────────────
            const Text(
              "Send Us a Message",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              "Describe your issue and we'll respond to your registered email.",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _messageController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: "Type your message here...",
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: kTealColor),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kTealColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isSending ? null : _sendSupportMessage,
                icon: _isSending
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white),
                label: Text(
                  _isSending ? "Sending..." : "Send Message",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ── EMAIL CONTACT CARD ────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kTealColor.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text("Still need help?",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 5),
                        Text("Our team is available 24/7",
                            style: TextStyle(
                                fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _contactSupport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kTealColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("Email Us",
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
