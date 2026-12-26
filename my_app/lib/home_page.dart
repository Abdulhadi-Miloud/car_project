import 'package:flutter/material.dart';

import 'account_page.dart';
import 'cars_page.dart';
import 'car_details_page.dart';
import 'car_service.dart';

const homeRed = Color(0xFFFF0025);
const homeBlack = Color(0xFF08090A);
const homeCard = Color(0xFF151618);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool camryFavorite = false;
  bool corollaFavorite = false;
  bool loading = false;

  void openCars() {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: '/cars'),
        builder: (context) => const CarsPage(),
      ),
    );
  }

  Future<void> openDetails(String name) async {
    if (loading) return;

    setState(() => loading = true);

    try {
      final cars = await CarService().getCars();

      if (!mounted) return;

      for (final car in cars) {
        if (car['name'] == name) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  CarDetailsPage(car: car),
            ),
          );

          return;
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Car not found.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load car.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FavoritesPage(
          camryFavorite: camryFavorite,
          corollaFavorite: corollaFavorite,
          openDetails: openDetails,
        ),
      ),
    );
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
      backgroundColor: homeBlack,

      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: homeCard,
                  child: IconButton(
                    icon: const Icon(
                      Icons.person_outline,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      openAccountPage(context);
                    },
                  ),
                ),

                Row(
                  children: [
                    Image.asset(
                      'assets/images/toyota_logo.png',
                      width: 40,
                      height: 28,
                    ),

                    const SizedBox(width: 6),

                    const Text(
                      'TOYOTA',
                      style: TextStyle(
                        color: homeRed,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Discover Toyota',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Your next car starts here',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 24),

            heroCard(),

            const SizedBox(height: 18),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: openCars,
                  child: const Text(
                    'View All >',
                    style: TextStyle(
                      color: homeRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Text(
                  'Featured Models',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: modelCard(
                    'Camry',
                    'home_camry.png',
                    camryFavorite,
                    isAdmin,
                    () {
                      setState(() {
                        camryFavorite = !camryFavorite;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: modelCard(
                    'Corolla',
                    'home_corolla.png',
                    corollaFavorite,
                    isAdmin,
                    () {
                      setState(() {
                        corollaFavorite = !corollaFavorite;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: homeBlack,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              bottomItem(
                'Profile',
                Icons.person_outline,
                () => openAccountPage(context),
              ),

              if (!isAdmin)
                bottomItem(
                  'Favorites',
                  Icons.favorite_border,
                  openFavorites,
                ),

              bottomItem(
                'Cars',
                Icons.directions_car_outlined,
                openCars,
              ),

              bottomItem(
                'Home',
                Icons.home,
                () {},
                active: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget heroCard() {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/home_land_cruiser.png',
              fit: BoxFit.cover,
            ),

            const Positioned(
              top: 20,
              right: 12,
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  Text(
                    'Land Cruiser',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 6),

                  Text(
                    'Power that drives\nambition',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget modelCard(
    String name,
    String image,
    bool favorite,
    bool isAdmin,
    VoidCallback onFavorite,
  ) {
    return AspectRatio(
      aspectRatio: 0.92,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: () => openDetails(name),
              child: Image.asset(
                'assets/images/$image',
                fit: BoxFit.cover,
              ),
            ),

            if (!isAdmin)
              Positioned(
                top: 4,
                left: 4,
                child: IconButton(
                  onPressed: onFavorite,
                  icon: Icon(
                    favorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: favorite
                        ? homeRed
                        : Colors.white,
                    size: 24,
                  ),
                ),
              ),

            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => openDetails(name),
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget bottomItem(
    String title,
    IconData icon,
    VoidCallback onTap, {
    bool active = false,
  }) {
    final color = active ? homeRed : Colors.white60;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 27),

            const SizedBox(height: 5),

            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 6),

            Container(
              width: 40,
              height: 3,
              color: active ? homeRed : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  final bool camryFavorite;
  final bool corollaFavorite;
  final void Function(String) openDetails;

  const FavoritesPage({
    super.key,
    required this.camryFavorite,
    required this.corollaFavorite,
    required this.openDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: homeBlack,

      appBar: AppBar(
        backgroundColor: homeBlack,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Favorites'),
      ),

      body: !camryFavorite && !corollaFavorite
          ? const Center(
              child: Text(
                'No favorites yet.',
                style: TextStyle(color: Colors.white60),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (camryFavorite)
                  favoriteCard('Camry', 'home_camry.png'),

                if (corollaFavorite)
                  favoriteCard('Corolla', 'home_corolla.png'),
              ],
            ),
    );
  }

  Widget favoriteCard(String name, String image) {
    return Card(
      color: homeCard,
      child: ListTile(
        leading: Image.asset(
          'assets/images/$image',
          width: 70,
          fit: BoxFit.cover,
        ),

        title: Text(
          name,
          style: const TextStyle(color: Colors.white),
        ),

        subtitle: const Text(
          'Sedan',
          style: TextStyle(color: Colors.white60),
        ),

        onTap: () => openDetails(name),
      ),
    );
  }
}