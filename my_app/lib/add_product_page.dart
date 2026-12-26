import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const productRed = Color(0xFFFF0025);
const productBlack = Color(0xFF090B0C);
const productCard = Color(0xFF151618);

class AddProductPage extends StatefulWidget {
  final Map<String, String>? car;

  const AddProductPage({
    super.key,
    this.car,
  });

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final List<String> imageOptions = [
    'cars_camry.png',
    'home_camry.png',

    'cars_camry_2.png',
    'cars_camry_3.png',

    'cars_corolla.png',
    'home_corolla.png',

    'cars_corolla_2.png',
    'cars_corolla_3.png',

    'cars_hilux.png',
    'cars_hilux_2.png',
    'cars_hilux_3.png',

    'cars_land_cruiser.png',
    'details_land_cruiser.png',
    'details_land_cruiser_interior.png',
  ];

  String photo = 'cars_land_cruiser.png';
  String name = 'Land Cruiser';
  String category = 'SUV';
  String year = '2025';
  String price = 'Price on request';
  String description = '';

  bool saving = false;

  @override
  void initState() {
    super.initState();

    if (widget.car != null) {
      final car = widget.car!;

      photo = car['image'] ?? photo;
      name = car['name'] ?? name;
      category = car['category'] ?? category;
      year = car['year'] ?? year;
      price = car['price'] ?? price;
      description = car['description'] ?? '';

      if (!imageOptions.contains(photo)) {
        imageOptions.add(photo);
      }
    }
  }

  Future<void> saveProduct() async {
    if (saving) return;

    if (name.trim().isEmpty ||
        description.trim().isEmpty) {
      showMessage('Enter the car name and description.');
      return;
    }

    final product = <String, dynamic>{
      'name': name.trim(),
      'category': category,
      'year': year,
      'price': price.trim(),
      'description': description.trim(),
      'image': photo,
    };

    setState(() {
      saving = true;
    });

    try {
      final cars =
          FirebaseFirestore.instance.collection('cars');

      if (widget.car == null) {
        await cars.add(product);
      } else {
        final id = widget.car!['id'];

        if (id == null || id.isEmpty) {
          showMessage('Car ID is missing.');
          return;
        }

        await cars.doc(id).update(product);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      showMessage('Could not save the car.');
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: productBlack,
      appBar: AppBar(
        backgroundColor: productBlack,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          widget.car == null
              ? 'Add Product'
              : 'Edit Product',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: Text(
                'ADMIN',
                style: TextStyle(
                  color: productRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Selected image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/$photo',
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  height: 150,
                  child: Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),

          // One image only
          dropdown(
            'Photo',
            photo,
            imageOptions,
            (value) {
              setState(() {
                photo = value;
              });
            },
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: textField(
                  'Model Name',
                  name,
                  (value) {
                    name = value;
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: dropdown(
                  'Category',
                  category,
                  ['Sedan', 'SUV', 'Pickup'],
                  (value) {
                    setState(() {
                      category = value;
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: dropdown(
                  'Year',
                  year,
                  ['2024', '2025', '2026'],
                  (value) {
                    setState(() {
                      year = value;
                    });
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: textField(
                  'Price',
                  price,
                  (value) {
                    price = value;
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          textField(
            'Description',
            description,
            (value) {
              description = value;
            },
            lines: 3,
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: saving ? null : saveProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: productRed,
                foregroundColor: Colors.white,
              ),
              child: Text(
                saving
                    ? 'Saving...'
                    : widget.car == null
                        ? 'Save Product'
                        : 'Update Product',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget dropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 5),

        DropdownButtonFormField<String>(
          initialValue:
              options.contains(value) ? value : null,
          isExpanded: true,
          dropdownColor: productCard,
          style: const TextStyle(
            color: Colors.white,
          ),
          decoration: inputDecoration(),
          items: options.map((option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(
                option,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: saving
              ? null
              : (newValue) {
                  if (newValue != null) {
                    onChanged(newValue);
                  }
                },
        ),
      ],
    );
  }

  Widget textField(
    String label,
    String value,
    ValueChanged<String> onChanged, {
    int lines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 5),

        TextFormField(
          initialValue: value,
          enabled: !saving,
          maxLines: lines,
          style: const TextStyle(
            color: Colors.white,
          ),
          cursorColor: productRed,
          decoration: inputDecoration(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  InputDecoration inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: productCard,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Colors.white24,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: productRed,
        ),
      ),
    );
  }
}