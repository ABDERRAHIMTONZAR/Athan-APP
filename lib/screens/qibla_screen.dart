import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:adhan_dart/adhan_dart.dart';

import '../widgets/app_header.dart';
import '../widgets/location_card.dart';
import '../services/geocoding_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? heading;
  double? qibla;

  StreamSubscription<CompassEvent>? _compassSub;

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

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }

  // 📐 Différence minimale entre deux angles
  double _angleDifference(double a, double b) {
    final diff = (a - b).abs();
    return diff > 180 ? 360 - diff : diff;
  }

  // 🔁 Initialisation GPS + Qibla + Boussole
  Future<void> _initQibla() async {
    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    final Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    lat = pos.latitude;
    lng = pos.longitude;

    // 🕋 Qibla (adhan_dart)
    final coordinates = Coordinates(lat!, lng!);
    qibla = Qibla.qibla(coordinates);

    // 📍 Ville
    city = await GeocodingService.getCityFromCoordinates(lat!, lng!);

    // 📏 Distance Kaaba
    distanceKm =
        Geolocator.distanceBetween(lat!, lng!, 21.4225, 39.8262) / 1000;

    // 🧭 Boussole réelle
    _compassSub = FlutterCompass.events?.listen((event) {
      if (!mounted || event.heading == null) return;
      setState(() => heading = event.heading!);
    });
      if (!mounted) return;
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
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 🔑 Rotation correcte (le monde tourne)
    final double angle = -((qibla! - heading!) * pi / 180);

    final double diff = _angleDifference(qibla!, heading!);

    final bool isAligned = diff <= 3;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // 📍 LOCATION CARD
          SliverToBoxAdapter(
            child: locationCard(
              city: city,
              lat: lat!,
              lng: lng!,
              distanceKm: distanceKm!,
              context: context,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // ✅ MESSAGE ALIGNÉ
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

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // 🧭 BOUSSOLE
          SliverToBoxAdapter(
            child: Center(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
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
                    child: AnimatedRotation(
                      turns: angle / (2 * pi),
                      duration: const Duration(milliseconds: 200),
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
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // 📐 INFO DIRECTION
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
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
                    child: const Icon(Icons.navigation, color: Colors.white),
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

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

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

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}
