import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'cars_page.dart';
import 'purchase_orders_page.dart';
import 'sign_in_page.dart';
import 'car_service.dart';

const accountRed = Color(0xFFFF0025);
const accountBlack = Color(0xFF090B0C);
const accountCard = Color(0xFF17191A);

Future<void> openAccountPage(BuildContext context) async {
  if (FirebaseAuth.instance.currentUser == null) {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (context) => const SignInPage(
          car: {
            'name': 'Camry',
            'image': 'cars_camry.png',
            'year': '2024',
            'category': 'Sedan',
            'price': 'Price on request',
          },
        ),
      ),
    );
  }

  if (!context.mounted ||
      FirebaseAuth.instance.currentUser == null) {
    return;
  }

  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AccountPage(),
    ),
  );
}

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final user = FirebaseAuth.instance.currentUser;

  String fullName = '';
  String phoneNumber = '';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    if (user == null) return;

    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      final data = document.data();

      if (!mounted) return;

      setState(() {
        fullName = data?['fullName'] ?? '';
        phoneNumber = data?['phoneNumber'] ?? '';
      });
    } catch (e) {
      if (!mounted) return;

      showMessage('Could not load account details.');
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();

    UserService().clearRole();
    
    if (!mounted) return;

    Navigator.of(context).popUntil(
      (route) => route.isFirst,
    );
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void openTab(int index, bool isAdmin) {
    final accountIndex = isAdmin ? 2 : 3;

    if (index == accountIndex) return;

    final navigator = Navigator.of(context);

    if (index == 0) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }

    if (index == 1) {
      navigator.popUntil((route) => route.isFirst);

      navigator.push(
        MaterialPageRoute(
          settings: const RouteSettings(name: '/cars'),
          builder: (context) => const CarsPage(),
        ),
      );

      return;
    }

    if (!isAdmin && index == 2) {
      navigator.popUntil((route) => route.isFirst);

      navigator.push(
        MaterialPageRoute(
          builder: (context) => const PurchaseOrdersPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoleGate(
      builder: (context, isAdmin) =>
          buildPage(context, isAdmin),
    );
  }

  Widget buildPage(BuildContext context, bool isAdmin) {
    return Scaffold(
      backgroundColor: accountBlack,

      appBar: AppBar(
        backgroundColor: accountBlack,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.chevron_left),
        ),

        title: const Text(
          'Account Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: accountBody(),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: isAdmin ? 2 : 3,
        type: BottomNavigationBarType.fixed,
        backgroundColor: accountBlack,
        selectedItemColor: accountRed,
        unselectedItemColor: Colors.white60,

        onTap: (index) => openTab(index, isAdmin),

        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),

          const BottomNavigationBarItem(
            icon: Icon(Icons.directions_car_outlined),
            label: 'Cars',
          ),

          if (!isAdmin)
            const BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'Orders',
            ),

          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget accountBody() {
    return ListView(
      padding: const EdgeInsets.all(18),

      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Color(0xFFADB0B8),
              child: Icon(
                Icons.person,
                size: 46,
                color: Colors.white,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fullName.isEmpty ? 'Your name' : fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    user?.email ?? '',
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        Row(
          children: [
            infoCard(
              'Full Name',
              fullName.isEmpty ? 'No name saved' : fullName,
            ),

            const SizedBox(width: 12),

            infoCard(
              'Phone Number',
              phoneNumber.isEmpty
                  ? 'No number saved'
                  : phoneNumber,
            ),
          ],
        ),

        const SizedBox(height: 20),

        SizedBox(
          height: 46,
          child: OutlinedButton(
            onPressed: signOut,

            style: OutlinedButton.styleFrom(
              foregroundColor: accountRed,
              side: const BorderSide(
                color: accountRed,
              ),
            ),

            child: const Text('Sign Out'),
          ),
        ),
      ],
    );
  }

  Widget infoCard(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: accountCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white12,
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}