import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CarService {
  final cars = FirebaseFirestore.instance.collection('cars');

  static List<Map<String, String>>? cachedCars;

  Future<List<Map<String, String>>> getCars({
    bool refresh = false,
  }) async {
    if (!refresh && cachedCars != null) {
      return cachedCars!;
    }

    final result = await cars.get();
    final carList = <Map<String, String>>[];

    for (final document in result.docs) {
      final car = <String, String>{
        'id': document.id,
      };

      document.data().forEach((key, value) {
        if (value != null) {
          car[key] = value.toString();
        }
      });

      carList.add(car);
    }

    cachedCars = carList;

    return carList;
  }

  Future<void> addCar(Map<String, dynamic> car) async {
    await cars.add(car);
    cachedCars = null;
  }

  Future<void> updateCar(
    String id,
    Map<String, dynamic> car,
  ) async {
    await cars.doc(id).update(car);
    cachedCars = null;
  }

  Future<void> deleteCar(String id) async {
    await cars.doc(id).delete();
    cachedCars = null;
  }
}

class UserService {
  static String? savedUid;
  static bool? savedAdmin;
  static Future<bool>? roleFuture;

  Future<bool> isAdmin(String uid) async {
    final admin = await FirebaseFirestore.instance
        .collection('admins')
        .doc(uid)
        .get();

    return admin.exists &&
        admin.data()?['isAdmin'] == true;
  }

  void clearRole() {
    savedUid = null;
    savedAdmin = null;
    roleFuture = null;
  }
 
 //ظيفتها تعرف هل المستخدم أدمن أو لا،
  Future<bool> getRole(String uid) {
    if (savedUid == uid && roleFuture != null) {
      return roleFuture!;
    }

    savedUid = uid;
    savedAdmin = null;

    final future = isAdmin(uid);
    roleFuture = future;

    future.then<void>(
      (result) {
        if (savedUid == uid &&
            identical(roleFuture, future)) {
          savedAdmin = result;
        }
      },
      onError: (Object error, StackTrace stack) {
        if (identical(roleFuture, future)) {
          clearRole();
        }
      },
    );

    return future;
  }

  Future<void> prepareRole([String? uid]) async {
    final id = uid ??
        FirebaseAuth.instance.currentUser?.uid;

    if (id == null) {
      clearRole();
      return;
    }

    await getRole(id);
  }
}

class RoleGate extends StatefulWidget {
  final Widget Function(BuildContext, bool) builder;

  const RoleGate({
    super.key,
    required this.builder,
  });

  @override
  State<RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<RoleGate> {
  static final authStream =
      FirebaseAuth.instance.authStateChanges();

  void retryRole() {
    UserService().clearRole();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authStream,
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, auth) {
        if (auth.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Unable to check account.'),
            ),
          );
        }

        final user = auth.data;

        if (user == null) {
          UserService().clearRole();

          return widget.builder(context, false);
        }

        if (UserService.savedUid == user.uid &&
            UserService.savedAdmin != null) {
          return widget.builder(
            context,
            UserService.savedAdmin!,
          );
        }

        return FutureBuilder<bool>(
          key: ValueKey(user.uid),
          future: UserService().getRole(user.uid),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: retryRole,
                    child: const Text('Retry'),
                  ),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Scaffold(
                backgroundColor: Color(0xFF090B0C),
              );
            }

            return widget.builder(
              context,
              snapshot.data!,
            );
          },
        );
      },
    );
  }
}