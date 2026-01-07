import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../models/user_model.dart';
import '../services/storage_service.dart';
import 'attendance_success_screen.dart';

class AttendanceScreen extends StatefulWidget {
  final UserModel? user;

  const AttendanceScreen({super.key, this.user});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  UserModel? userData;

  CameraController? _cameraController;
  List<CameraDescription>? cameras;
  int selectedCameraIndex = 0;
  XFile? imageFile;

  String locationText = "Belum diset";
  bool lokasiSesuai = false;

  /// Primakara University  -8.68951877658494, 115.23776966868883
  final double targetLat = -8.68951877658494;
  final double targetLng = 115.23776966868883;
  final double radiusMeter = 100;

  @override
  void initState() {
    super.initState();
    loadUser();
    initCamera();
  }

  Future<void> loadUser() async {
    userData = widget.user ?? await StorageService.getUser();
    if (mounted) setState(() {});
  }

  Future<void> initCamera() async {
    cameras = await availableCameras();
    _cameraController = CameraController(
      cameras![selectedCameraIndex],
      ResolutionPreset.medium,
      enableAudio: false,
    );
    await _cameraController!.initialize();
    if (mounted) setState(() {});
  }

  Future<void> flipCamera() async {
    selectedCameraIndex = selectedCameraIndex == 0 ? 1 : 0;
    await _cameraController!.dispose();
    _cameraController = CameraController(
      cameras![selectedCameraIndex],
      ResolutionPreset.medium,
      enableAudio: false,
    );
    await _cameraController!.initialize();
    if (mounted) setState(() {});
  }

  Future<void> takePhoto() async {
    imageFile = await _cameraController!.takePicture();
    setState(() {});
  }

  /// SET LOKASI + VALIDASI JARAK
  Future<void> setLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) return;

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    double distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      targetLat,
      targetLng,
    );

    lokasiSesuai = distance <= radiusMeter;

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    final placemark = placemarks.first;
    locationText =
        "${placemark.street}, ${placemark.subLocality}, ${placemark.locality}";

    setState(() {});
  }

  void submitAttendance() {
    if (imageFile == null) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Text("Silakan ambil foto terlebih dahulu"),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AttendanceSuccessScreen(
          user: userData!,
          photo: File(imageFile!.path),
          location: locationText,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// USER INFO
                    Text(
                      userData?.name ?? '',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text("${userData?.id} • ${userData?.role}"),
                    const SizedBox(height: 16),

                    /// CAMERA PREVIEW / PHOTO
                    if (imageFile == null)
                      AspectRatio(
                        aspectRatio: 1 / 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: CameraPreview(_cameraController!),
                        ),
                      ),

                    if (imageFile != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(imageFile!.path),
                          height: 260,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                    const SizedBox(height: 12),

                    /// CAMERA BUTTONS
                    if (imageFile == null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.camera_alt, size: 32),
                            onPressed: takePhoto,
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.flip_camera_android,
                              size: 32,
                            ),
                            onPressed: flipCamera,
                          ),
                        ],
                      ),

                    const SizedBox(height: 12),

                    /// LOCATION
                    ElevatedButton.icon(
                      onPressed: setLocation,
                      icon: const Icon(Icons.location_on),
                      label: const Text("Set Location"),
                    ),

                    const SizedBox(height: 6),
                    Text("Alamat: $locationText"),
                    Text(
                      lokasiSesuai ? "Lokasi sesuai" : "Lokasi tidak sesuai",
                      style: TextStyle(
                        color: lokasiSesuai ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// SUBMIT BUTTON (AUTO ENABLE / DISABLE)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              lokasiSesuai ? Colors.black : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: lokasiSesuai ? submitAttendance : null,
                        child: const Text("Submit"),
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
}

// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';

// import '../models/user_model.dart';
// import '../services/storage_service.dart';
// import 'attendance_success_screen.dart';

// class AttendanceScreen extends StatefulWidget {
//   final UserModel? user;

//   const AttendanceScreen({super.key, this.user});

//   @override
//   State<AttendanceScreen> createState() => _AttendanceScreenState();
// }

// class _AttendanceScreenState extends State<AttendanceScreen> {
//   UserModel? userData;

//   CameraController? _cameraController;
//   List<CameraDescription>? cameras;
//   int selectedCameraIndex = 0;
//   XFile? imageFile;

//   String locationText = "Belum diset";
//   bool lokasiSesuai = false;

//   /// KOORDINAT TEST (Sesetan – Gang Lumba Lumba III)
//   // final double targetLat = -8.701134;
//   // final double targetLng = 115.220131;
//   // final double radiusMeter = 100;
//   final double primakaraLat = -8.657553;
//   final double primakaraLng = 115.216662;
//   final double radiusMeter = 150;

//   @override
//   void initState() {
//     super.initState();
//     loadUser();
//     initCamera();
//   }

//   Future<void> loadUser() async {
//     userData = widget.user ?? await StorageService.getUser();
//     if (mounted) setState(() {});
//   }

//   Future<void> initCamera() async {
//     cameras = await availableCameras();
//     _cameraController = CameraController(
//       cameras![selectedCameraIndex],
//       ResolutionPreset.medium,
//       enableAudio: false,
//     );
//     await _cameraController!.initialize();
//     if (mounted) setState(() {});
//   }

//   Future<void> flipCamera() async {
//     selectedCameraIndex = selectedCameraIndex == 0 ? 1 : 0;
//     await _cameraController!.dispose();
//     _cameraController = CameraController(
//       cameras![selectedCameraIndex],
//       ResolutionPreset.medium,
//       enableAudio: false,
//     );
//     await _cameraController!.initialize();
//     if (mounted) setState(() {});
//   }

//   Future<void> takePhoto() async {
//     imageFile = await _cameraController!.takePicture();
//     setState(() {});
//   }

//   Future<void> setLocation() async {
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       await Geolocator.openLocationSettings();
//       return;
//     }

//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//     }

//     if (permission == LocationPermission.deniedForever) return;

//     Position position = await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );

//     double distance = Geolocator.distanceBetween(
//       position.latitude,
//       position.longitude,
//       primakaraLat,
//       primakaraLng,
//     );

//     lokasiSesuai = distance <= radiusMeter;

//     List<Placemark> placemarks = await placemarkFromCoordinates(
//       position.latitude,
//       position.longitude,
//     );

//     locationText = "${placemarks.first.street}, ${placemarks.first.locality}";
//     setState(() {});
//   }

//   void submitAttendance() {
//     if (imageFile == null) {
//       showDialog(
//         context: context,
//         builder: (_) => const AlertDialog(
//           content: Text("Silakan ambil foto terlebih dahulu"),
//         ),
//       );
//       return;
//     }

//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(
//         builder: (_) => AttendanceSuccessScreen(
//           user: userData!,
//           photo: File(imageFile!.path),
//           location: locationText,
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _cameraController?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_cameraController == null || !_cameraController!.value.isInitialized) {
//       return const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }

//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage('assets/images/bg_attendance.png'),
//             fit: BoxFit.cover,
//           ),
//         ),
//         child: Center(
//           child: Card(
//             margin: const EdgeInsets.symmetric(horizontal: 24),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(24),
//             ),
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     /// USER INFO
//                     Text(
//                       userData?.name ?? '',
//                       style: const TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Text("${userData?.id} • ${userData?.role}"),
//                     const SizedBox(height: 16),

//                     /// CAMERA / PHOTO
//                     if (imageFile == null)
//                       AspectRatio(
//                         aspectRatio: 1 / 1,
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(16),
//                           child: CameraPreview(_cameraController!),
//                         ),
//                       ),

//                     if (imageFile != null)
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(16),
//                         child: Image.file(
//                           File(imageFile!.path),
//                           height: 260,
//                           width: double.infinity,
//                           fit: BoxFit.cover,
//                         ),
//                       ),

//                     const SizedBox(height: 12),

//                     /// CAMERA BUTTONS
//                     if (imageFile == null)
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceAround,
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.camera_alt, size: 32),
//                             onPressed: takePhoto,
//                           ),
//                           IconButton(
//                             icon:
//                                 const Icon(Icons.flip_camera_android, size: 32),
//                             onPressed: flipCamera,
//                           ),
//                         ],
//                       ),

//                     const SizedBox(height: 12),

//                     /// LOCATION
//                     ElevatedButton.icon(
//                       onPressed: setLocation,
//                       icon: const Icon(Icons.location_on),
//                       label: const Text("Set Location"),
//                     ),

//                     const SizedBox(height: 6),
//                     Text("Alamat: $locationText"),
//                     Text(
//                       lokasiSesuai ? "Lokasi sesuai" : "Lokasi tidak sesuai",
//                       style: TextStyle(
//                         color: lokasiSesuai ? Colors.green : Colors.red,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),

//                     const SizedBox(height: 20),

//                     /// SUBMIT
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.black,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//                         ),
//                         onPressed: submitAttendance,
//                         child: const Text("Submit"),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
