import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import 'account_page.dart';
import 'car_service.dart';

const ordersRed = Color(0xFFFF0025);
const ordersBackground = Color(0xFF090B0C);
const ordersCardColor = Color(0xFF151618);

const ordersDatabaseUrl =
    'https://toyota-elite-default-rtdb.firebaseio.com/';

DatabaseReference purchaseOrdersReference(String uid) {
  return FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: ordersDatabaseUrl,
  ).ref('purchaseOrders/$uid');
}

Future<void> savePurchaseOrder(
  Map<String, String> car,
) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null || user.email == null) {
    throw StateError('Sign in first.');
  }

  final isAdmin = await UserService().isAdmin(user.uid);

  if (isAdmin) {
    throw StateError('Admins cannot purchase cars.');
  }

  final reference = purchaseOrdersReference(user.uid).push();

  final key = reference.key;

  if (key == null) {
    throw StateError('Could not create an order.');
  }

  await reference.set({
    'code': 'TE${key.substring(key.length - 6).toUpperCase()}',
    'carName': car['name'] ?? 'Toyota',
    'year': car['year'] ?? '',
    'category': car['category'] ?? '',
    'image': car['image'] ?? '',
    'email': user.email!,
    'status': 'Pending',
    'createdAt': ServerValue.timestamp,
  });
}

class PurchaseOrdersPage extends StatefulWidget {
  const PurchaseOrdersPage({super.key});

  @override
  State<PurchaseOrdersPage> createState() =>
      _PurchaseOrdersPageState();
}

class _PurchaseOrdersPageState
    extends State<PurchaseOrdersPage> {
  static final Map<String, DatabaseEvent> ordersCache = {};

  static bool watchingAuth = false;

  Stream<DatabaseEvent>? ordersStream;
  String? ordersUid;

  @override
  void initState() {
    super.initState();

    if (!watchingAuth) {
      watchingAuth = true;

      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user == null) {
          ordersCache.clear();
        }
      });
    }
  }

  Stream<DatabaseEvent> getOrdersStream(String uid) {
    if (ordersUid != uid || ordersStream == null) {
      ordersUid = uid;

      ordersStream =
          purchaseOrdersReference(uid).onValue;
    }

    return ordersStream!;
  }

  @override
  Widget build(BuildContext context) {
    return RoleGate(
      builder: (context, isAdmin) {
        if (isAdmin) {
          return Scaffold(
            backgroundColor: ordersBackground,
            appBar: AppBar(
              backgroundColor: ordersBackground,
              foregroundColor: Colors.white,
              title: const Text('Purchase Orders'),
            ),
            body: const Center(
              child: Text(
                'Customers only.',
                style: TextStyle(color: Colors.white60),
              ),
            ),
          );
        }

        return buildPage();
      },
    );
  }

  Widget buildPage() {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: ordersBackground,

      appBar: AppBar(
        backgroundColor: ordersBackground,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text(
          'Purchase Orders',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: user == null
          ? const Center(
              child: Text(
                'Sign in to view your orders.',
                style: TextStyle(color: Colors.white60),
              ),
            )
          : StreamBuilder<DatabaseEvent>(
              stream: getOrdersStream(user.uid),

              initialData: ordersCache[user.uid],

              builder: (context, snapshot) {
                if (snapshot.hasError && !snapshot.hasData) {
                  return const Center(
                    child: Text(
                      'Unable to load orders.',
                      style: TextStyle(
                        color: Colors.white60,
                      ),
                    ),
                  );
                }

                // Wait without displaying a loading circle.
                if (!snapshot.hasData) {
                  return const SizedBox.shrink();
                }

                ordersCache[user.uid] = snapshot.data!;

                final orders = <Map<String, dynamic>>[];

                for (final child
                    in snapshot.data!.snapshot.children) {
                  if (child.value is Map) {
                    final order = Map<String, dynamic>.from(
                      child.value as Map,
                    );

                    orders.add(order);
                  }
                }

                orders.sort((first, second) {
                  final a = first['createdAt'] as num? ?? 0;
                  final b = second['createdAt'] as num? ?? 0;

                  return b.compareTo(a);
                });

                if (orders.isEmpty) {
                  return const Center(
                    child: Text(
                      'No orders yet.',
                      style: TextStyle(
                        color: Colors.white60,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    return orderCard(orders[index]);
                  },
                );
              },
            ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: ordersBackground,
        type: BottomNavigationBarType.fixed,
        currentIndex: 2,
        selectedItemColor: ordersRed,
        unselectedItemColor: Colors.white60,

        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).popUntil(
              (route) => route.isFirst,
            );
          } else if (index == 1) {
            Navigator.of(context).popUntil(
              (route) =>
                  route.settings.name == '/cars' ||
                  route.isFirst,
            );
          } else if (index == 3) {
            openAccountPage(context);
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car_outlined),
            label: 'Cars',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget orderCard(Map<String, dynamic> order) {
    final status = order['status']?.toString() ?? 'Pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ordersCardColor,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              "assets/images/${order['image'] ?? ''}",
              width: 85,
              height: 85,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  width: 85,
                  height: 85,
                  child: Icon(
                    Icons.directions_car,
                    color: Colors.white60,
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "#${order['code'] ?? ''}",
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  order['carName']?.toString() ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "${order['year'] ?? ''} | "
                  "${order['category'] ?? ''}",
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),

                const Text(
                  'Purchase request',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: status == 'Approved'
                  ? Colors.green
                  : Colors.amber,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}