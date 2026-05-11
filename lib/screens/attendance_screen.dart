import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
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
  bool isLoadingLocation = false;

  double? currentLat;
  double? currentLng;

  //-8.689476120417666, 115.23775760000001
  final double targetLat = -8.559408;
  final double targetLng = 115.214320;
  final double radiusMeter = 100;

  @override
  void initState() {
    super.initState();
    loadUser();
    initCamera();
  }

  /// LOAD USER
  Future<void> loadUser() async {
    userData = widget.user ?? await StorageService.getUser();
    if (mounted) setState(() {});
  }

  /// INIT CAMERA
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

  /// FLIP CAMERA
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

  /// TAKE PHOTO
  Future<void> takePhoto() async {
    imageFile = await _cameraController!.takePicture();
    setState(() {});
  }

  /// SET LOCATION + VALIDASI
  Future<void> setLocation() async {
    setState(() => isLoadingLocation = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      setState(() => isLoadingLocation = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => isLoadingLocation = false);
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentLat = position.latitude;
    currentLng = position.longitude;

    final distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      targetLat,
      targetLng,
    );

    lokasiSesuai = distance <= radiusMeter;

    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    final p = placemarks.first;
    locationText = "${p.street}, ${p.subLocality}, ${p.locality}";

    setState(() => isLoadingLocation = false);
  }

  /// SUBMIT ATTENDANCE (API CALL)
  void submitAttendance() async {
    if (imageFile == null) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Text("Silakan ambil foto terlebih dahulu"),
        ),
      );
      return;
    }

    if (!lokasiSesuai) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Text("Lokasi anda tidak sesuai"),
        ),
      );
      return;
    }

    if (userData == null || currentLat == null || currentLng == null) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Text("Data absensi belum lengkap"),
        ),
      );
      return;
    }

    final success = await ApiService.submitAttendance(
      userId: userData!.id,
      location: locationText,
      latitude: currentLat!,
      longitude: currentLng!,
    );

    if (!success) {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: Text("Gagal mengirim absensi"),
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
                    Text(
                      userData?.name ?? '',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text("${userData?.id} • ${userData?.role}"),
                    const SizedBox(height: 16),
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
                    if (imageFile == null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          IconButton(
                            key: Key('cameraButton'),
                            icon: const Icon(Icons.camera_alt, size: 32),
                            onPressed: takePhoto,
                          ),
                          IconButton(
                            icon:
                                const Icon(Icons.flip_camera_android, size: 32),
                            onPressed: flipCamera,
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      key: Key('setLocationButton'),
                      onPressed: isLoadingLocation ? null : setLocation,
                      icon: const Icon(Icons.location_on),
                      label: Text(
                        isLoadingLocation
                            ? "Mengambil lokasi..."
                            : "Set Location",
                      ),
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
                    SizedBox(
                      key: Key('submitAttendanceButton'),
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
