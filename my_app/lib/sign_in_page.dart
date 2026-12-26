import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const signInRed = Color(0xFFFF0025);
const signInBackground = Color(0xFF090B0C);
const signInCard = Color(0xFF151618);

class SignInPage extends StatefulWidget {
  final Map<String, String> car;

  const SignInPage({
    super.key,
    required this.car,
  });

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool createAccount = false;
  bool busy = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> submit() async {
    if (busy) return;

    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      message('Enter your email and password.');
      return;
    }

    if (createAccount) {
      if (nameController.text.trim().isEmpty ||
          phoneController.text.trim().isEmpty) {
        message('Enter your name and phone number.');
        return;
      }

      if (password != confirmPasswordController.text) {
        message('Passwords do not match.');
        return;
      }
    }

    setState(() => busy = true);

    try {
      if (createAccount) {
        final result =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

      await FirebaseFirestore.instance
        .collection('users')
        .doc(result.user!.uid)
        .set({
       'fullName': nameController.text.trim(),
       'phoneNumber': phoneController.text.trim(),
       'email': email,
      });
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } on FirebaseAuthException catch (error) {
      message(error.message ?? 'Unable to continue.');
    } catch (_) {
      message('Unable to connect. Please try again.');
    }

    if (mounted) {
      setState(() => busy = false);
    }
  }

  void backToCars() {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == '/cars' || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;
    final picture = car['detailsImage'] ?? car['image']!;

    return Scaffold(
      backgroundColor: signInBackground,
      appBar: AppBar(
        backgroundColor: signInBackground,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: backToCars,
          icon: const Icon(Icons.chevron_left),
        ),
        title: Text(
          createAccount ? 'Create Account' : 'Sign In to Continue',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          Text(
            createAccount
                ? 'Create an account to continue'
                : 'Continue your purchase request',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 18),

          Container(
            decoration: BoxDecoration(
              color: signInCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Image.asset(
                    'assets/images/$picture',
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          car['name']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${car['year']} | ${car['category']}\n'
                          '${car['price']}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          if (createAccount) ...[
            inputField(
              nameController,
              'Full name',
              Icons.person_outline,
            ),
            const SizedBox(height: 12),
            inputField(
              phoneController,
              'Phone number',
              Icons.phone_outlined,
              phone: true,
            ),
            const SizedBox(height: 12),
          ],

          inputField(
            emailController,
            'Email',
            Icons.mail_outline,
            email: true,
          ),
          const SizedBox(height: 12),

          inputField(
            passwordController,
            'Password',
            Icons.lock_outline,
            password: true,
          ),

          if (createAccount) ...[
            const SizedBox(height: 12),
            inputField(
              confirmPasswordController,
              'Confirm password',
              Icons.lock_outline,
              password: true,
            ),
          ],

          const SizedBox(height: 18),

          ElevatedButton(
            onPressed: busy ? null : submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: signInRed,
              foregroundColor: Colors.white,
            ),
            child: Text(
              busy
                  ? 'Please wait...'
                  : createAccount
                      ? 'Create Account & Continue'
                      : 'Sign In & Continue',
            ),
          ),

          const SizedBox(height: 12),

          OutlinedButton(
            onPressed: busy
                ? null
                : () {
                    setState(() {
                      createAccount = !createAccount;
                    });
                  },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
            ),
            child: Text(
              createAccount ? 'Back to Sign In' : 'Create Account',
            ),
          ),

          TextButton(
            onPressed: backToCars,
            child: const Text(
              'Back to Cars',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget inputField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool password = false,
    bool phone = false,
    bool email = false,
  }) {
    return TextField(
      controller: controller,
      enabled: !busy,
      obscureText: password && hidePassword,
      keyboardType: password
          ? TextInputType.visiblePassword
          : phone
              ? TextInputType.phone
              : email
                  ? TextInputType.emailAddress
                  : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white60),
        filled: true,
        fillColor: signInCard,
        prefixIcon: Icon(icon, color: Colors.white70),
        suffixIcon: password
            ? IconButton(
                onPressed: () {
                  setState(() {
                    hidePassword = !hidePassword;
                  });
                },
                icon: Icon(
                  hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white70,
                ),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}