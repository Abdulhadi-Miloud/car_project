import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'car_photo.dart';
import 'car_service.dart';
import 'purchase_orders_page.dart';
import 'sign_in_page.dart';

const detailsRed = Color(0xFFFF0025);
const detailsBackground = Color(0xFF090B0C);
const detailsCard = Color(0xFF151618);

class CarDetailsPage extends StatefulWidget {
  final Map<String, String> car;

  const CarDetailsPage({
    super.key,
    required this.car,
  });

  @override
  State<CarDetailsPage> createState() =>
      _CarDetailsPageState();
}

class _CarDetailsPageState extends State<CarDetailsPage> {
  bool sending = false;

  Future<void> buyCar() async {
    if (sending) return;

    setState(() {
      sending = true;
    });

    try {
      if (FirebaseAuth.instance.currentUser == null) {
        final signedIn = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => SignInPage(
              car: widget.car,
            ),
          ),
        );

        if (!mounted || signedIn != true) return;
      }

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final admin = await UserService().isAdmin(user.uid);

      if (!mounted || admin) return;

      await savePurchaseOrder(widget.car);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Purchase request saved.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to send your request.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sending = false;
        });
      }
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
    final car = widget.car;
    final user = FirebaseAuth.instance.currentUser;

    final carName = car['name'] ?? 'Toyota';
    final carImage = car['image'] ?? '';

    return Scaffold(
      backgroundColor: detailsBackground,

      appBar: AppBar(
        backgroundColor: detailsBackground,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        title: Text(
          carName,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AspectRatio(
            aspectRatio: 2.2,
            child: carPhoto(carImage),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  carName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  '${car['year'] ?? ''}   |   '
                  '${car['category'] ?? ''}   |   '
                  '${car['price'] ?? 'Price on request'}',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Specifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    specification(
                      Icons.settings_outlined,
                      'Engine',
                      car['engine'] ?? 'Not specified',
                      flex: 2,
                    ),

                    const SizedBox(width: 8),

                    specification(
                      Icons.local_gas_station_outlined,
                      'Fuel',
                      car['fuel'] ?? 'Not specified',
                    ),

                    const SizedBox(width: 8),

                    specification(
                      Icons.airline_seat_recline_normal,
                      'Seats',
                      car['seats'] ?? 'Not specified',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Text(
                  car['description'] ??
                      'Discover the Toyota $carName.',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // Purchase is available only to customers.
      bottomNavigationBar: isAdmin
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  16, 8, 16, 12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: detailsCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white24,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.white70,
                            size: 18,
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              user == null
                                  ? 'Sign in to submit a purchase request.'
                                  : 'Signed in as ${user.email ?? ''}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: detailsRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: sending ? null : buyCar,
                        child: Text(
                          sending ? 'Sending...' : 'Buy Now',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget specification(
    IconData icon,
    String title,
    String value, {
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: 74,
        ),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: detailsCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white70,
              size: 22,
            ),

            const SizedBox(height: 4),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),

            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}