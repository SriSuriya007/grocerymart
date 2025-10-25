// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const GroceryApp());
}

/* -------------------------
   Simple global cart using ValueNotifier
   Product equality based on name (feel free to add ids)
   ------------------------- */
class Product {
  final String name;
  final String image;
  final int price;
  Product({required this.name, required this.image, required this.price});

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Product && runtimeType == other.runtimeType && name == other.name;

  @override
  int get hashCode => name.hashCode;
}

final ValueNotifier<Map<Product, int>> cartNotifier = ValueNotifier({});

/* -------------------------
   Theme & App
   ------------------------- */
class GroceryApp extends StatelessWidget {
  const GroceryApp({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GroceryMart',
      theme: base.copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0F14),
        colorScheme: base.colorScheme.copyWith(primary: const Color(0xFF00E5CF), secondary: const Color(0xFF00E5CF)),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF071017), elevation: 0),
        textTheme: base.textTheme.apply(bodyColor: Colors.white),
      ),
      home: const AuthWrapper(),
    );
  }
}

/* -------------------------
   Auth wrapper (keeps firebase logic intact)
   ------------------------- */
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snap.hasData ? const MainShell() : const LoginPage();
      },
    );
  }
}

/* -------------------------
   LOGIN / SIGNUP (logic unchanged; UI restyled)
   ------------------------- */
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool busy = false;

  Future<void> login() async {
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: emailCtrl.text.trim(), password: passCtrl.text.trim());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    } finally {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Icon(Icons.local_grocery_store, size: 86, color: Color(0xFF00E5CF)),
                const SizedBox(height: 12),
                const Text('GroceryMart', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
                const SizedBox(height: 24),
                _NeonTextField(controller: emailCtrl, hint: 'Email', icon: Icons.email),
                const SizedBox(height: 12),
                _NeonTextField(controller: passCtrl, hint: 'Password', icon: Icons.lock, obscure: true),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: busy ? null : login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00E5CF),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: busy ? const CircularProgressIndicator(color: Colors.black) : const Text('Login', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupPage())),
                  child: const Text('Create account', style: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}
class _SignupPageState extends State<SignupPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool busy = false;

  Future<void> signup() async {
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(email: emailCtrl.text.trim(), password: passCtrl.text.trim());
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Signup failed: $e')));
    } finally {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                const SizedBox(height: 60),
                const Text('Create account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                const SizedBox(height: 24),
                _NeonTextField(controller: emailCtrl, hint: 'Email', icon: Icons.email),
                const SizedBox(height: 12),
                _NeonTextField(controller: passCtrl, hint: 'Password', icon: Icons.lock, obscure: true),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: busy ? null : signup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00E5CF),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: busy ? const CircularProgressIndicator(color: Colors.black) : const Text('Sign up', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* -------------------------
   Minimal neon input widget used above
   ------------------------- */
class _NeonTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  const _NeonTextField({required this.controller, required this.hint, required this.icon, this.obscure = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0E1418),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF00E5CF)),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

/* -------------------------
   MainShell with Bottom Navigation (Home, Cart, Profile)
   ------------------------- */
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int index = 0;
  final pages = [const HomeScreen(), const CartScreen(), const ProfileScreen()];

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      body: SafeArea(child: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: pages[index])),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: Color(0xFF071017), boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 8)]),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavButton(icon: Icons.home, label: 'Home', selected: index == 0, onTap: () => setState(() => index = 0)),
            ValueListenableBuilder<Map<Product,int>>(
              valueListenable: cartNotifier,
              builder: (_, map, __) {
                final totalItems = map.values.fold<int>(0, (a,b)=>a+b);
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _NavButton(icon: Icons.shopping_cart, label: 'Cart', selected: index == 1, onTap: () => setState(() => index = 1)),
                    if (totalItems > 0)
                      Positioned(
                        right: -6, top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 6)]),
                          child: Text('$totalItems', style: const TextStyle(fontSize: 12, color: Colors.white)),
                        ),
                      ),
                  ],
                );
              },
            ),
            _NavButton(icon: Icons.person, label: 'Profile', selected: index == 2, onTap: () => setState(() => index = 2)),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon; final String label; final bool selected; final VoidCallback onTap;
  const _NavButton({required this.icon, required this.label, required this.selected, required this.onTap, super.key});
  @override
  Widget build(BuildContext c) {
    return GestureDetector(
      onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 26, color: selected ? const Color(0xFF00E5CF) : Colors.white54),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: selected ? const Color(0xFF00E5CF) : Colors.white54)),
      ]),
    );
  }
}

/* -------------------------
   Home Screen (dark modern UI)
   ------------------------- */
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TextEditingController searchCtrl = TextEditingController();
  late List<Product> products;
  late List<Product> filtered;
  final Duration animDur = const Duration(milliseconds: 320);

  @override
  void initState() {
    super.initState();
    products = [
      Product(name: 'Apple', image: 'assets/images/apple.jpg', price: 50),
      Product(name: 'Banana', image: 'assets/images/banana.jpg', price: 30),
      Product(name: 'Milk', image: 'assets/images/milk.jpg', price: 40),
      Product(name: 'Bread', image: 'assets/images/bread.jpg', price: 60),
      Product(name: 'Carrot', image: 'assets/images/Carrot.jpg', price: 20),
      Product(name: 'Cheese', image: 'assets/images/cheese.jpg', price: 30),
      Product(name: 'Tomato', image: 'assets/images/tomato.jpg', price: 40),
    ];
    filtered = List.from(products);
  }

  void onSearch(String q) {
    setState(() {
      filtered = products.where((p) => p.name.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  void add(Product p) {
    cartNotifier.value = Map<Product,int>.from(cartNotifier.value)..update(p, (v) => v+1, ifAbsent: ()=>1);
    // small floating +1 animation: snack bar with icon
    final s = ScaffoldMessenger.of(context);
    s.clearSnackBars();
    s.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF0B0F14),
      content: Row(children: [
        Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF00E5CF), shape: BoxShape.circle), child: const Icon(Icons.check, size: 16, color: Colors.black)),
        const SizedBox(width: 12),
        Text('${p.name} added', style: const TextStyle(color: Colors.white)),
      ]),
      duration: const Duration(milliseconds: 900),
    ));
  }

  @override
  Widget build(BuildContext c) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                const Text('Good evening', style: TextStyle(color: Colors.white70)),
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Search
            Container(
              decoration: BoxDecoration(color: const Color(0xFF071017), borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 12)]),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                const Icon(Icons.search, color: Colors.white38),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: searchCtrl,
                    onChanged: onSearch,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(border: InputBorder.none, hintText: 'Search groceries', hintStyle: TextStyle(color: Colors.white38)),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    searchCtrl.clear();
                    onSearch('');
                  },
                  child: const Icon(Icons.close, color: Colors.white24),
                )
              ]),
            ),
            const SizedBox(height: 14),
            // Categories (visual chips)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _CategoryChip(label: 'All', selected: true),
                  _CategoryChip(label: 'Fruits'),
                  _CategoryChip(label: 'Dairy'),
                  _CategoryChip(label: 'Bakery'),
                  _CategoryChip(label: 'Veggies'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Grid products
            Expanded(
              child: GridView.builder(
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.78, crossAxisSpacing: 12, mainAxisSpacing: 12),
                itemBuilder: (context, i) {
                  final p = filtered[i];
                  return _ProductCard(product: p, onAdd: () => add(p));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------------
   Product Card (neat dark card with neon accent)
   ------------------------- */
class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;
  const _ProductCard({required this.product, required this.onAdd, super.key});

  @override
  Widget build(BuildContext c) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF071017), Color(0xFF0B1317)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 12, offset: Offset(0,6))],
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Hero(tag: product.name, child: Image.asset(product.image, fit: BoxFit.contain)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('₹${product.price}', style: const TextStyle(fontSize: 14, color: Colors.white70)),
                    ElevatedButton(
                      onPressed: onAdd,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5CF),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Row(children: [Icon(Icons.add_shopping_cart, size: 16), SizedBox(width: 6), Text('Add')]),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

/* -------------------------
   Small visual category chip
   ------------------------- */
class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  const _CategoryChip({required this.label, this.selected = false, super.key});
  @override
  Widget build(BuildContext c) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF00E5CF) : const Color(0xFF071017),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: selected ? Colors.transparent : Colors.white12),
      ),
      child: Text(label, style: TextStyle(color: selected ? Colors.black : Colors.white70, fontWeight: FontWeight.w600)),
    );
  }
}

/* -------------------------
   CART SCREEN (modern bottom card + steppers)
   ------------------------- */
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}
class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext c) {
    return ValueListenableBuilder<Map<Product,int>>(
      valueListenable: cartNotifier,
      builder: (_, map, __) {
        final items = map.entries.toList();
        final total = items.fold<int>(0, (s, e) => s + e.key.price * e.value);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('Your Cart', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text('${items.length} items', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: const [
                    Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.white12),
                    SizedBox(height: 8),
                    Text('Your cart is empty', style: TextStyle(color: Colors.white54)),
                  ]))),
                if (items.isNotEmpty)
                  Expanded(
                    child: ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_,__) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final p = items[i].key;
                        final qty = items[i].value;
                        return Dismissible(
                          key: ValueKey(p.name),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) {
                            cartNotifier.value = Map<Product,int>.from(cartNotifier.value)..remove(p);
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 18),
                            decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          child: Container(
                            decoration: BoxDecoration(color: const Color(0xFF071017), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              children: [
                                ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(p.image, width: 72, height: 72, fit: BoxFit.cover)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 8),
                                    Text('₹${p.price}  •  Subtotal ₹${p.price * qty}', style: const TextStyle(color: Colors.white70)),
                                  ]),
                                ),
                                const SizedBox(width: 8),
                                Column(children: [
                                  IconButton(
                                    icon: const Icon(Icons.add_circle, color: Color(0xFF00E5CF)),
                                    onPressed: () {
                                      cartNotifier.value = Map<Product,int>.from(cartNotifier.value)..update(p, (v)=>v+1, ifAbsent: ()=>1);
                                    },
                                  ),
                                  Text('$qty', style: const TextStyle(fontSize: 16)),
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle, color: Colors.white70),
                                    onPressed: () {
                                      final curr = cartNotifier.value[p] ?? 0;
                                      if (curr <= 1) {
                                        cartNotifier.value = Map<Product,int>.from(cartNotifier.value)..remove(p);
                                      } else {
                                        cartNotifier.value = Map<Product,int>.from(cartNotifier.value)..update(p, (v)=>v-1);
                                      }
                                    },
                                  ),
                                ]),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                // Checkout card
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF071017), Color(0xFF081217)]),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 12)],
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Total', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text('₹$total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      ]),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: items.isEmpty ? null : () {
                          // keep checkout logic unchanged (here we just show confirmation)
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed!')));
                          cartNotifier.value = {};
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00E5CF),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/* -------------------------
   Profile Screen with logout (UI only)
   ------------------------- */
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext c) {
    final user = FirebaseAuth.instance.currentUser;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          children: [
            Row(children: [
              ClipOval(child: Container(width: 64, height: 64, color: const Color(0xFF0E1418), child: const Icon(Icons.person, color: Colors.white70, size: 36))),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.email ?? 'Guest', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Member since: ${user?.metadata.creationTime?.toLocal().toString().split(' ').first ?? '—'}', style: const TextStyle(color: Colors.white70)),
              ]),
              const Spacer(),
              IconButton(onPressed: () async => await FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout, color: Colors.white70)),
            ]),
            const SizedBox(height: 20),
            // quick actions
            Card(
              color: const Color(0xFF071017),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.history, color: Colors.white70),
                title: const Text('Orders', style: TextStyle(color: Colors.white)),
                trailing: const Icon(Icons.chevron_right, color: Colors.white24),
                onTap: () {},
              ),
            ),
            const SizedBox(height: 8),
            Card(
              color: const Color(0xFF071017),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.settings, color: Colors.white70),
                title: const Text('Settings', style: TextStyle(color: Colors.white)),
                trailing: const Icon(Icons.chevron_right, color: Colors.white24),
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
