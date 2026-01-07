import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'signup_success_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final idController = TextEditingController();
  final nameController = TextEditingController();

  String gender = '';
  String role = 'Staff';

  void submit() {
    if (idController.text.isEmpty ||
        nameController.text.isEmpty ||
        gender.isEmpty) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Text("Lengkapi data anda"),
        ),
      );
      return;
    }

    final user = UserModel(
      id: idController.text,
      name: nameController.text,
      gender: gender,
      role: role,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignupSuccessScreen(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg_attendance.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Get Started",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: idController,
                    decoration: const InputDecoration(labelText: "ID Pegawai"),
                  ),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Nama"),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Radio(
                        value: 'Laki-laki',
                        groupValue: gender,
                        onChanged: (v) => setState(() => gender = v!),
                      ),
                      const Text('Laki-laki'),
                      Radio(
                        value: 'Perempuan',
                        groupValue: gender,
                        onChanged: (v) => setState(() => gender = v!),
                      ),
                      const Text('Perempuan'),
                    ],
                  ),
                  DropdownButtonFormField(
                    value: role,
                    items: const [
                      DropdownMenuItem(value: 'Staff', child: Text('Staff')),
                      DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                      DropdownMenuItem(
                          value: 'Manager', child: Text('Manager')),
                    ],
                    onChanged: (v) => setState(() => role = v!),
                    decoration: const InputDecoration(labelText: "Bidang"),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: submit,
                      child: const Text("Submit"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

