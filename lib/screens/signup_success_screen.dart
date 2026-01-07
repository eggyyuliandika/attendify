import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'attendance_screen.dart';
import '../services/storage_service.dart';

class SignupSuccessScreen extends StatelessWidget {
  final UserModel user;
  const SignupSuccessScreen({super.key, required this.user});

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
                  const CircleAvatar(
                    radius: 40,
                    backgroundImage:
                        AssetImage('assets/images/avatar_dummy.png'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text("${user.id} • ${user.role}"),
                  const SizedBox(height: 8),
                  const Text(
                    "Akun Berhasil Dibuat",
                    style: TextStyle(color: Colors.green),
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
                      onPressed: () async {
                        await StorageService.saveUser(user);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AttendanceScreen(user: user),
                          ),
                        );
                      },
                      child: const Text("Lanjut Absen"),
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

// import 'package:flutter/material.dart';
// import '../models/user_model.dart';
// import 'attendance_screen.dart';

// class SignupSuccessScreen extends StatelessWidget {
//   final UserModel user;

//   SignupSuccessScreen({required this.user});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text("Akun berhasil dibuat"),
//           Text("ID: ${user.id}"),
//           Text("Nama: ${user.name}"),
//           Text("Gender: ${user.gender}"),
//           Text("Bidang: ${user.role}"),
//           ElevatedButton(
//             child: Text("Lanjut Absen"),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => AttendanceScreen(user: user)),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
