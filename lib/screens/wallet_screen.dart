
import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Wallet"),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.history_rounded)),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Total Balance Card
              _buildBalanceCard(),

              const SizedBox(height: 35),

              // 2. Quick Actions
              _buildActionGrid(),

              const SizedBox(height: 35),

              // 3. Payment Methods
              const Text("PAYMENT METHODS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0)),
              const SizedBox(height: 20),
              _paymentMethodItem(Icons.credit_card_rounded, "•••• 4242", "Expires 12/26", Colors.blue),
              _paymentMethodItem(Icons.account_balance_rounded, "HDFC Bank", "Linked UPI", Colors.deepPurple),
              _paymentMethodItem(Icons.add_rounded, "Add New Method", "Credit, Debit or UPI", Colors.grey),

              const SizedBox(height: 35),

              // 4. Recent Transactions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("RECENT ACTIVITY", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0)),
                  TextButton(onPressed: () {}, child: const Text("See All", style: TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.bold))),
                ],
              ),
              const SizedBox(height: 10),
              _transactionItem("Ride Payment", "Feb 08, 10:30 AM", "-₹150.00", Colors.redAccent),
              _transactionItem("Wallet Top-up", "Feb 07, 04:15 PM", "+₹500.00", Colors.green),
              _transactionItem("Referral Bonus", "Feb 05, 09:00 AM", "+₹50.00", Colors.green),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF212529), Color(0xFF000000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Available Balance", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
              Image.network("https://upload.wikimedia.org/wikipedia/commons/thumb/2/2a/Mastercard-logo.svg/1280px-Mastercard-logo.svg.png", height: 20, errorBuilder: (c, e, s) => const Icon(Icons.credit_card, color: Colors.white54)),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "₹1,250.00",
            style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              _balanceButton(Icons.add_box_rounded, "Top Up", Colors.white24),
              const SizedBox(width: 15),
              _balanceButton(Icons.send_rounded, "Transfer", Colors.white10),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balanceButton(IconData icon, String label, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildActionGrid() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionItem(Icons.qr_code_scanner_rounded, "Pay", Colors.orange),
        _actionItem(Icons.card_giftcard_rounded, "Rewards", Colors.purple),
        _actionItem(Icons.percent_rounded, "Offers", Colors.red),
        _actionItem(Icons.help_center_rounded, "Help", Colors.blue),
      ],
    );
  }

  Widget _actionItem(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Colors.black87)),
      ],
    );
  }

  Widget _paymentMethodItem(IconData icon, String title, String sub, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.more_vert_rounded, color: Colors.grey, size: 18),
        ],
      ),
    );
  }

  Widget _transactionItem(String title, String date, String amount, Color amountColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.withOpacity(0.1))),
                child: const Icon(Icons.shopping_bag_outlined, color: Colors.black54, size: 20),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(date, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                ],
              ),
            ],
          ),
          Text(amount, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: amountColor)),
        ],
      ),
    );
  }
}
