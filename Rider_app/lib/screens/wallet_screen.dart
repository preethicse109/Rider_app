
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import 'scan_pay_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    // Watch the WalletProvider for dynamic updates
    final wallet = Provider.of<WalletProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "My Wallet",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.history_rounded, color: Colors.black, size: 22),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              // 1. Total Balance Card (Uses balance from Provider)
              _buildCompactBalanceCard(wallet),

              const SizedBox(height: 24),

              // 2. Quick Actions
              _buildProfessionalActionGrid(),

              const SizedBox(height: 32),

              // 3. Payment Methods
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "PAYMENT METHODS",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 0.5),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Text(
                      "+ Add New",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.amber),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _paymentMethodItem(Icons.credit_card_rounded, "•••• 4242", "Visa Card", Colors.black),
              _paymentMethodItem(Icons.account_balance_wallet_rounded, "UPI ID", "linked_user@upi", Colors.black),

              const SizedBox(height: 32),

              // 4. Recent Transactions (Uses transactions from Provider)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "RECENT TRANSACTIONS",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 0.5),
                  ),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                    child: const Text("See All", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Dynamic list of transactions
              if (wallet.transactions.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No transactions yet", style: TextStyle(color: Colors.grey))))
              else
                ...wallet.transactions.map((tx) => _transactionItem(
                      tx['title'],
                      tx['date'],
                      "${tx['amount'] >= 0 ? '+' : ''}₹${tx['amount'].abs().toStringAsFixed(2)}",
                      tx['amount'] >= 0 ? Colors.green : Colors.black,
                    )),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactBalanceCard(WalletProvider wallet) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Total Balance",
            style: TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            "₹${wallet.balance.toStringAsFixed(2)}",
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _balanceButton(
                  Icons.add_rounded,
                  "Add Money",
                  Colors.amber,
                  Colors.black,
                  () => wallet.addMoney(100.0), // Adds ₹100 dynamically
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _balanceButton(
                  Icons.arrow_outward_rounded,
                  "Transfer",
                  Colors.white.withOpacity(0.15),
                  Colors.white,
                  () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balanceButton(IconData icon, String label, Color bg, Color textColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: textColor, fontWeight: FontWeight.w900, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionalActionGrid() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionItemCompact(Icons.qr_code_scanner_rounded, "Scan Pay", Colors.black, () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ScanPayScreen()));
        }),
        _actionItemCompact(Icons.card_giftcard_rounded, "Rewards", Colors.black, () {}),
        _actionItemCompact(Icons.local_offer_rounded, "Offers", Colors.black, () {}),
        _actionItemCompact(Icons.support_agent_rounded, "Support", Colors.black, () {}),
      ],
    );
  }

  Widget _actionItemCompact(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _paymentMethodItem(IconData icon, String title, String sub, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                Text(sub, style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 12),
        ],
      ),
    );
  }

  Widget _transactionItem(String title, String date, String amount, Color amountColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade50)),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.wallet_rounded, color: Colors.black, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  date,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            amount,
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: amountColor),
          ),
        ],
      ),
    );
  }
}
