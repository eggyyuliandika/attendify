import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import 'home_screen.dart';

class AttendanceSuccessScreen extends StatelessWidget {
  final UserModel user;
  final File photo;
  final String location;

  const AttendanceSuccessScreen({
    super.key,
    required this.user,
    required this.photo,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    final String date =
        DateFormat('dd MMMM yyyy – HH:mm').format(DateTime.now());

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// ICON SUCCESS
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 80,
                    ),
                    const SizedBox(height: 8),

                    const Text(
                      "Absensi Berhasil",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 24),

                    /// FOTO
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        photo,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// DATA USER
                    _infoRow("ID", user.id),
                    _infoRow("Nama", user.name),
                    _infoRow("Gender", user.gender),
                    _infoRow("Bidang", user.role),

                    const SizedBox(height: 16),

                    /// LOKASI
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Lokasi",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(location),
                    ),

                    const SizedBox(height: 30),

                    /// BUTTON HOME
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HomeScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        child: const Text(
                          "Kembali ke Home",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// WIDGET BARIS INFO
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../models/user_model.dart';
// import 'home_screen.dart';

// class AttendanceSuccessScreen extends StatelessWidget {
//   final UserModel user;
//   final File photo;
//   final String location;

//   AttendanceSuccessScreen({
//     required this.user,
//     required this.photo,
//     required this.location,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final String date = DateFormat(
//       'dd MMMM yyyy – HH:mm',
//     ).format(DateTime.now());

//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Absensi Berhasil"),
//         automaticallyImplyLeading: false,
//       ),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Center(
//                 child: Column(
//                   children: [
//                     Icon(Icons.check_circle, color: Colors.green, size: 80),
//                     SizedBox(height: 10),
//                     Text(
//                       "Absensi Berhasil",
//                       style: TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               SizedBox(height: 30),

//               Text(
//                 "Tanggal & Waktu",
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//               Text(date),

//               Divider(height: 30),

//               Text(
//                 "Data Pegawai",
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//               Text("ID        : ${user.id}"),
//               Text("Nama      : ${user.name}"),
//               Text("Gender    : ${user.gender}"),
//               Text("Bidang    : ${user.role}"),

//               Divider(height: 30),

//               Text(
//                 "Foto Absensi",
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 10),
//               Image.file(photo, height: 200),

//               Divider(height: 30),

//               Text("Lokasi", style: TextStyle(fontWeight: FontWeight.bold)),
//               Text(location),

//               SizedBox(height: 30),

//               Center(
//                 child: ElevatedButton(
//                   child: Text("Kembali ke Home"),
//                   onPressed: () {
//                     Navigator.pushAndRemoveUntil(
//                       context,
//                       MaterialPageRoute(builder: (_) => HomeScreen()),
//                       (route) => false,
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
