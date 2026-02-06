import 'dart:math';
import 'package:flutter/material.dart';

import '../services/qibla_service.dart';
import '../services/device_orientation_service.dart';
import '../services/location_service.dart';
import '../widgets/app_header.dart';
import '../widgets/location_card.dart';
import '../services/geocoding_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  final deviceOrientation = DeviceOrientationService();

  double? heading;
  double? qibla;

  // 📍 Localisation
  String city = "Votre position";
  double? lat;
  double? lng;
  double? distanceKm;

  @override
  void initState() {
    super.initState();
    _initQibla();
  }
double _angleDifference(double a, double b) {
  final diff = (a - b).abs();
  return diff > 180 ? 360 - diff : diff;
}

  Future<void> _initQibla() async {
    final pos = await LocationService.getCurrentLocation();

    lat = pos.latitude;
    lng = pos.longitude;

qibla = QiblaService.calculateQiblaBearing(lat!, lng!);
distanceKm = QiblaService.calculateDistanceKm(lat!, lng!);

// 📍 RÉCUPÉRER LA VILLE
city = await GeocodingService.getCityFromCoordinates(
  lat!,
  lng!,
);
    deviceOrientation.start((value) {
      if (!mounted) return;
      setState(() => heading = value);
    });

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (heading == null ||
        qibla == null ||
        lat == null ||
        lng == null ||
        distanceKm == null) {
      return const Scaffold(
        body: Center(
          child: Text("Initialisation boussole..."),
        ),
      );
    }

  final double angle =
    (qibla! - heading!) * pi / 180;


final double diff =
    _angleDifference(qibla!, heading!);

// seuil de tolérance (en degrés)
final bool isAligned = diff <= 3;
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 🔝 HEADER
          SliverToBoxAdapter(
            child: AppHeader(
              title: "Direction de la Qibla",
              subtitle: "Suivez la boussole pour vous orienter",
              actionIcon: Icons.refresh,
              onAction: _initQibla,
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 16),
          ),

          // 📍 LOCATION CARD
          SliverToBoxAdapter(
            child: locationCard(
              city: city,
              lat: lat!,
              lng: lng!,
              distanceKm: distanceKm!,
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 24),
          ),
        if (isAligned)
  SliverToBoxAdapter(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 8),
          Text(
            "Qibla alignée avec succès",
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    ),
  ),

          // 🧭 BOUSSOLE
          SliverToBoxAdapter(
            child: Center(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Center(
                  child: Transform.rotate(
                    angle: angle,
                    child: const Icon(
                      Icons.navigation,
                      size: 120,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 24),
          ),

          // 📐 INFO DIRECTION
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF6E5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.navigation,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Direction Qibla",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "${qibla!.toStringAsFixed(0)}° depuis le Nord",
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),

          // 💡 ASTUCE
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.teal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                "Astuce : Pour de meilleurs résultats, "
                "calibrez votre boussole loin des objets métalliques.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 40),
          ),
        ],
      ),
    );
  }
}
