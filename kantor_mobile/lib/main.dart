import 'package:flutter/material.dart';
import 'api.dart';

void main() => runApp(const App());

// ================= CUSTOM THEME =================

final ThemeData kLightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF1E88E5),
    brightness: Brightness.light,
  ),
  scaffoldBackgroundColor: const Color(0xFFF8F9FA),

  appBarTheme: const AppBarTheme(
    elevation: 0,
    backgroundColor: Color(0xFFFFFFFF),
    foregroundColor: Color(0xFF1A1A1A),
    centerTitle: false,
  ),

  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF5F5F5),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFF1E88E5), width: 2),
    ),
    labelStyle: const TextStyle(color: Color(0xFF666666)),
  ),

  textTheme: const TextTheme(
    headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
    headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
    bodyLarge: TextStyle(fontSize: 16, color: Color(0xFF333333)),
    bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF666666)),
  ),

  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xFF1E88E5),
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF1E88E5),
      side: const BorderSide(color: Color(0xFF1E88E5), width: 1.5),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  ),

  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: Colors.white,
    elevation: 2,
    labelTextStyle: WidgetStateProperty.all(
      const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
    ),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: Color(0xFF1E88E5), size: 28);
      }
      return const IconThemeData(color: Color(0xFF999999), size: 24);
    }),
  ),
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kantor',
      theme: kLightTheme,
      debugShowCheckedModeBanner: false,
      home: const Gate(),
    );
  }
}

// ================= GATE =================

class Gate extends StatefulWidget {
  const Gate({super.key});
  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    final token = await Api.getToken();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => token == null ? const Auth() : const Home()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

// ================= AUTH =================

class Auth extends StatefulWidget {
  const Auth({super.key});
  @override
  State<Auth> createState() => _AuthState();
}

class _AuthState extends State<Auth> {
  final email = TextEditingController(text: "student@test.pl");
  final pass = TextEditingController(text: "123456");
  bool loading = false;

  void msg(String s) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.replaceFirst("Exception: ", ""))),
    );
  }

  Future<void> _login() async {
    setState(() => loading = true);
    try {
      await Api.login(email.text.trim(), pass.text);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Home()));
    } catch (e) {
      msg(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _register() async {
    setState(() => loading = true);
    try {
      await Api.register(email.text.trim(), pass.text);
      await Api.login(email.text.trim(), pass.text);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Home()));
    } catch (e) {
      msg(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E88E5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.currency_exchange,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Welcome to Kantor',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Manage your currency exchange with ease',
                  style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: email,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    hintText: "student@test.pl",
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: pass,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Password",
                    hintText: "Enter your password",
                    prefixIcon: Icon(Icons.lock_outlined),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: loading ? null : _login,
                    child: loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Sign In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: loading ? null : _register,
                    child: const Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 32),
                const Center(
                  child: Text(
                    'Backend: http://localhost:3000',
                    style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================= HOME =================

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;

  Future<void> logout() async {
    await Api.setToken(null);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Auth()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = const [WalletPage(), RatesPage(), ExchangePage(), TxPage()];
    final titles = ['Wallet', 'Exchange Rates', 'Exchange', 'History'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[tab], style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          )
        ],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.account_balance_wallet), label: "Wallet"),
          NavigationDestination(icon: Icon(Icons.trending_up), label: "Rates"),
          NavigationDestination(icon: Icon(Icons.swap_horiz), label: "Exchange"),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: "History"),
        ],
      ),
    );
  }
}

// ================= WALLET =================

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});
  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  Map<String, dynamic>? w;
  bool loading = true;
  final topup = TextEditingController(text: "1000");

  @override
  void initState() {
    super.initState();
    load();
  }

  void msg(String s) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.replaceFirst("Exception: ", ""))),
    );
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      w = await Api.wallet();
    } catch (e) {
      msg(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> doTopup() async {
    final a = double.tryParse(topup.text.replaceAll(",", "."));
    if (a == null || a <= 0) return msg("Amount must be greater than 0");
    try {
      await Api.topup(a);
      await load();
      msg("Top-up successful");
    } catch (e) {
      msg(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final pln = (w?['plnBalance'] ?? 0).toStringAsFixed(2);
    final positions = (w?['positions'] as List<dynamic>? ?? []);

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PLN Balance', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  Text('$pln PLN', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          if (positions.isNotEmpty) ...[
            const Text('Your Currencies', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final p in positions)
                  _CurrencyChip(
                    code: p['currency_code'] as String? ?? 'N/A',
                    amount: (p['amount'] as num? ?? 0).toStringAsFixed(4),
                  ),
              ],
            ),
            const SizedBox(height: 28),
          ],
          const Text('Add Funds', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: topup,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Amount (PLN)",
                      hintText: "Enter amount",
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: FilledButton(
                      onPressed: doTopup,
                      child: const Text('Add Funds', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  final String code;
  final String amount;

  const _CurrencyChip({required this.code, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        border: Border.all(color: const Color(0xFF1E88E5), width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E88E5))),
          const SizedBox(height: 4),
          Text(amount, style: const TextStyle(fontSize: 12, color: Color(0xFF666666))),
        ],
      ),
    );
  }
}

// ================= RATES =================

class RatesPage extends StatefulWidget {
  const RatesPage({super.key});
  @override
  State<RatesPage> createState() => _RatesPageState();
}

class _RatesPageState extends State<RatesPage> {
  Map<String, dynamic>? d;
  bool loading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  void msg(String s) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.replaceFirst("Exception: ", ""))),
    );
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      d = await Api.rates();
    } catch (e) {
      msg(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  List<dynamic> _getFilteredRates() {
    final rates = (d?['rates'] as List<dynamic>? ?? []).take(40).toList();
    if (searchQuery.isEmpty) return rates;
    return rates.where((r) {
      final code = (r['code'] as String? ?? '').toLowerCase();
      final currency = (r['currency'] as String? ?? '').toLowerCase();
      final query = searchQuery.toLowerCase();
      return code.contains(query) || currency.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final date = d?['effectiveDate'] ?? '-';
    final filteredRates = _getFilteredRates();

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NBP Exchange Rates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 4),
                  Text('Updated: $date', style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: InputDecoration(
              labelText: 'Search currency',
              hintText: 'e.g., EUR, USD',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => searchQuery = ''),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          if (filteredRates.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No rates found')))
          else
            for (final r in filteredRates)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r['code'] as String? ?? 'N/A',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E88E5))),
                          const SizedBox(height: 4),
                          Text(r['currency'] as String? ?? 'N/A', style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFFF0F7FF), borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          (r['mid'] as num? ?? 0).toStringAsFixed(4),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1E88E5)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// ================= EXCHANGE =================

class ExchangePage extends StatefulWidget {
  const ExchangePage({super.key});
  @override
  State<ExchangePage> createState() => _ExchangePageState();
}

class _ExchangePageState extends State<ExchangePage> {
  String side = "BUY";
  final cur = TextEditingController(text: "EUR");
  final amt = TextEditingController(text: "10");

  void msg(String s) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.replaceFirst("Exception: ", ""))),
    );
  }

  Future<void> doEx() async {
    final c = cur.text.trim().toUpperCase();
    final a = double.tryParse(amt.text.replaceAll(",", "."));
    if (c.length != 3) return msg("Currency code must be 3 letters (e.g., EUR)");
    if (a == null || a <= 0) return msg("Amount must be greater than 0");
    try {
      await Api.exchange(side, c, a);
      msg("Exchange successful");
    } catch (e) {
      msg(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 16),
        const Text('Currency Exchange', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
        const SizedBox(height: 8),
        const Text('Exchange between PLN and other currencies', style: TextStyle(fontSize: 13, color: Color(0xFF666666))),
        const SizedBox(height: 28),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Transaction Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF666666))),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: side,
                  items: const [
                    DropdownMenuItem(value: "BUY", child: Text("Buy (PLN → Currency)")),
                    DropdownMenuItem(value: "SELL", child: Text("Sell (Currency → PLN)")),
                  ],
                  onChanged: (v) => setState(() => side = v ?? "BUY"),
                  decoration: const InputDecoration(
                    labelText: "Select action",
                    prefixIcon: Icon(Icons.swap_horiz),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Exchange Details', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF666666))),
                const SizedBox(height: 16),
                TextField(
                  controller: cur,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 3,
                  decoration: const InputDecoration(
                    labelText: "Currency Code",
                    hintText: "EUR, USD, GBP...",
                    prefixIcon: Icon(Icons.currency_exchange),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amt,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Amount",
                    hintText: "Enter amount",
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: doEx,
            child: const Text('Execute Exchange', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ================= TRANSACTIONS =================

class TxPage extends StatefulWidget {
  const TxPage({super.key});
  @override
  State<TxPage> createState() => _TxPageState();
}

class _TxPageState extends State<TxPage> {
  bool loading = true;
  List<dynamic> tx = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  void msg(String s) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.replaceFirst("Exception: ", ""))),
    );
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      tx = await Api.transactions();
    } catch (e) {
      msg(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String _getTypeLabel(String type) {
    const typeMap = {'DEPOSIT': 'Top-up', 'EXCHANGE_BUY': 'Buy', 'EXCHANGE_SELL': 'Sell', 'TRANSFER': 'Transfer'};
    return typeMap[type] ?? type;
  }

  String _getStatusLabel(String status) {
    const statusMap = {'PENDING': 'Pending', 'COMPLETED': 'Completed', 'FAILED': 'Failed'};
    return statusMap[status] ?? status;
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return const Color(0xFF4CAF50);
      case 'PENDING':
        return const Color(0xFFFFA500);
      case 'FAILED':
        return const Color(0xFFFF6B6B);
      default:
        return const Color(0xFF999999);
    }
  }

  Icon _getTypeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'DEPOSIT':
        return const Icon(Icons.arrow_downward, color: Color(0xFF4CAF50));
      case 'EXCHANGE_BUY':
        return const Icon(Icons.arrow_outward, color: Color(0xFF1E88E5));
      case 'EXCHANGE_SELL':
        // FIX: zamiast Icons.arrow_inward (nie istnieje)
        return const Icon(Icons.arrow_back, color: Color(0xFF7C4DFF));
      case 'TRANSFER':
        return const Icon(Icons.swap_horiz, color: Color(0xFF00BCD4));
      default:
        return const Icon(Icons.receipt_long, color: Color(0xFF999999));
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}.${date.month}.${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Transaction History',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 4),
                  Text('${tx.length} transactions', style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFF0F7FF), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  tx.isEmpty ? 'Empty' : 'Latest',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E88E5)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (tx.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: const [
                    Icon(Icons.receipt_long, size: 48, color: Color(0xFFCCCCCC)),
                    SizedBox(height: 12),
                    Text('No transactions yet',
                        style: TextStyle(color: Color(0xFF999999), fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            )
          else
            for (final t in tx)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(color: Color(0xFFF5F5F5), shape: BoxShape.circle),
                          child: Center(child: _getTypeIcon(t['type'] as String? ?? '')),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _getTypeLabel(t['type'] as String? ?? 'N/A'),
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1A1A1A)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(t['status'] as String? ?? '').withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _getStatusLabel(t['status'] as String? ?? 'N/A'),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _getStatusColor(t['status'] as String? ?? ''),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _formatDate(t['created_at'] as String? ?? ''),
                                style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _fmt(t),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E88E5)),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  String _fmt(dynamic t) {
    final from = t['from_currency'];
    final to = t['to_currency'];
    final af = t['amount_from'];
    final at = t['amount_to'];

    num n(dynamic v) => (v is num) ? v : 0;

    if (from == null && to == null) return n(af).toString();
    return "${n(af).toStringAsFixed(2)} $from → ${n(at).toStringAsFixed(2)} $to";
  }
}
