import 'package:flutter/material.dart';

import 'account_page.dart';
import 'add_product_page.dart';
import 'car_details_page.dart';
import 'car_photo.dart';
import 'car_service.dart';
import 'purchase_orders_page.dart';

const carsRed = Color(0xFFFF0025);
const carsBlack = Color(0xFF090B0C);
const carsCard = Color(0xFF151618);

class CarsPage extends StatefulWidget {
  const CarsPage({super.key});

  @override
  State<CarsPage> createState() => _CarsPageState();
}

class _CarsPageState extends State<CarsPage> {
  String search = '';
  String category = 'Category';
  String year = 'Year';
  String price = 'Price';

  late Future<List<Map<String, String>>> carsFuture;

  @override
  void initState() {
    super.initState();

    carsFuture = CarService().getCars();
  }

  void refreshCars() {
    if (!mounted) return;

    setState(() {
      carsFuture = CarService().getCars(refresh: true);

      category = 'Category';
      year = 'Year';
      price = 'Price';
    });
  }

  Future<void> openAddPage() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddProductPage(),
      ),
    );

    if (result == true) {
      refreshCars();
    }
  }

  Future<void> openEditPage(
    Map<String, String> car,
  ) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductPage(car: car),
      ),
    );

    if (result == true) {
      refreshCars();
    }
  }

  Future<void> deleteCar(
    Map<String, String> car,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: carsCard,
          title: const Text(
            'Delete Car?',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            "Delete ${car['name']}?",
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: carsRed),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    final id = car['id'];

    if (id == null || id.isEmpty) return;

    try {
      await CarService().deleteCar(id);

      if (!mounted) return;

      refreshCars();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Car deleted.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete car.'),
        ),
      );
    }
  }

  void openDetails(Map<String, String> car) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CarDetailsPage(car: car),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RoleGate(
      builder: (context, isAdmin) {
        return buildPage(isAdmin);
      },
    );
  }

  Widget buildPage(bool isAdmin) {
    return Scaffold(
      backgroundColor: carsBlack,

      appBar: AppBar(
        backgroundColor: carsBlack,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.chevron_left),
        ),
        title: const Text(
          'Cars',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          if (isAdmin)
            IconButton(
              onPressed: openAddPage,
              icon: const Icon(Icons.add),
            ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              style: const TextStyle(
                color: Colors.white,
              ),
              onChanged: (value) {
                setState(() {
                  search = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search Toyota models',
                hintStyle: const TextStyle(
                  color: Colors.white54,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.white60,
                ),
                filled: true,
                fillColor: carsCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: FutureBuilder<List<Map<String, String>>>(
                future: carsFuture,

                initialData: CarService.cachedCars,

                builder: (context, snapshot) {
                  if (snapshot.hasError && !snapshot.hasData) {
                    return Center(
                      child: TextButton(
                        onPressed: refreshCars,
                        child: const Text('Retry'),
                      ),
                    );
                  }

                  // Keep the page visible during the first fetch.
                  if (!snapshot.hasData) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            filterBox(
                              'Category',
                              ['Category'],
                              (_) {},
                            ),
                            const SizedBox(width: 8),
                            filterBox(
                              'Year',
                              ['Year'],
                              (_) {},
                            ),
                            const SizedBox(width: 8),
                            filterBox(
                              'Price',
                              ['Price'],
                              (_) {},
                            ),
                          ],
                        ),
                      ],
                    );
                  }

                  final cars = snapshot.data!;

                  final categories = <String>{};
                  final years = <String>{};
                  final prices = <String>{};

                  for (final car in cars) {
                    if ((car['category'] ?? '').isNotEmpty) {
                      categories.add(car['category']!);
                    }

                    if ((car['year'] ?? '').isNotEmpty) {
                      years.add(car['year']!);
                    }

                    if ((car['price'] ?? '').isNotEmpty) {
                      prices.add(car['price']!);
                    }
                  }

                  final visibleCars = cars.where((car) {
                    final name =
                        (car['name'] ?? '').toLowerCase();

                    return name.contains(search) &&
                        (category == 'Category' ||
                            car['category'] == category) &&
                        (year == 'Year' ||
                            car['year'] == year) &&
                        (price == 'Price' ||
                            car['price'] == price);
                  }).toList();

                  return Column(
                    children: [
                      Row(
                        children: [
                          filterBox(
                            category,
                            [
                              'Category',
                              ...categories.where(
                                (item) => item != 'Category',
                              ),
                            ],
                            (value) {
                              setState(() => category = value);
                            },
                          ),

                          const SizedBox(width: 8),

                          filterBox(
                            year,
                            [
                              'Year',
                              ...years.where(
                                (item) => item != 'Year',
                              ),
                            ],
                            (value) {
                              setState(() => year = value);
                            },
                          ),

                          const SizedBox(width: 8),

                          filterBox(
                            price,
                            [
                              'Price',
                              ...prices.where(
                                (item) => item != 'Price',
                              ),
                            ],
                            (value) {
                              setState(() => price = value);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Expanded(
                        child: visibleCars.isEmpty
                            ? const Center(
                                child: Text(
                                  'No cars found.',
                                  style: TextStyle(
                                    color: Colors.white60,
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: () async {
                                  refreshCars();
                                  await carsFuture;
                                },
                                child: GridView.builder(
                                  padding: EdgeInsets.zero,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 10,
                                    childAspectRatio:
                                        isAdmin ? 0.60 : 0.85,
                                  ),
                                  itemCount: visibleCars.length,
                                  itemBuilder: (context, index) {
                                    return carCard(
                                      visibleCars[index],
                                      isAdmin,
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: carsBlack,
        type: BottomNavigationBarType.fixed,
        currentIndex: 1,
        selectedItemColor: carsRed,
        unselectedItemColor: Colors.white60,

        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).popUntil(
              (route) => route.isFirst,
            );
          } else if (index == 2 && !isAdmin) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const PurchaseOrdersPage(),
              ),
            );
          } else if (index == (isAdmin ? 2 : 3)) {
            openAccountPage(context);
          }
        },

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
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget filterBox(
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: carsCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white12,
          ),
        ),
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: carsCard,
          underline: const SizedBox(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
          items: options.map((option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(
                option,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
      ),
    );
  }

  Widget carCard(
    Map<String, String> car,
    bool isAdmin,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: carsCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white12,
        ),
      ),
      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2.1,
            child: carPhoto(car['image'] ?? ''),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    car['name'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "${car['year'] ?? ''} | ${car['price'] ?? ''}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),

                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: carsRed,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => openDetails(car),
                      child: const Text(
                        'View Details',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  if (isAdmin)
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 36),
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => openEditPage(car),
                            child: const Text(
                              'Edit',
                              maxLines: 1,
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 36),
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              foregroundColor: carsRed,
                            ),
                            onPressed: () => deleteCar(car),
                            child: const Text(
                              'Delete',
                              maxLines: 1,
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ],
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