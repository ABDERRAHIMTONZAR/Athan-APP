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
  double? heading; // direction téléphone
  double? qibla;   // direction Qibla absolue

  StreamSubscription<CompassEvent>? _compassSub;

  String city = "";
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

  Future<void> _initQibla() async {
    LocationPermission permission =
        await Geolocator.requestPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    lat = pos.latitude;
    lng = pos.longitude;

    // Direction Qibla réelle
    qibla = Qibla.qibla(Coordinates(lat!, lng!));

    // Distance Kaaba
    distanceKm =
        Geolocator.distanceBetween(lat!, lng!, 21.4225, 39.8262) / 1000;

    // Ville
    city = await GeocodingService.getCityFromCoordinates(lat!, lng!);

    // Boussole
    
 _compassSub = FlutterCompass.events?.listen((event) {
  if (!mounted || event.heading == null) return;

  final newHeading = event.heading!;
  if (heading == null || (newHeading - heading!).abs() > 1) {
    setState(() => heading = newHeading);
  }
});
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

    // 🌍 Rotation du monde
    final double worldRotation = -heading! * pi / 180;

    // 🕋 Direction Qibla relative au monde
    final double qiblaRotation = qibla! * pi / 180;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: AppHeader(
              title: "Direction de la Qibla",
              subtitle: "Boussole basée sur votre position réelle",
              onAction: _initQibla,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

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

          // 🧭 BOUSSOLE CORRECTE
          SliverToBoxAdapter(
            child: Center(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 🌍 MONDE + CARDINAUX (TOURNENT)
                    Transform.rotate(
                      angle: worldRotation,
                      child: Stack(
                        alignment: Alignment.center,
                        children: const [
                          Positioned(top: 12, child: _Cardinal("N", Colors.red)),
                          Positioned(bottom: 12, child: _Cardinal("S", Colors.grey)),
                          Positioned(left: 12, child: _Cardinal("W", Colors.grey)),
                          Positioned(right: 12, child: _Cardinal("E", Colors.grey)),
                        ],
                      ),
                    ),

                    // 🕋 KAABA (LIÉE AU MONDE)
                    Transform.rotate(
                      angle: qiblaRotation + worldRotation,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/kaaba.png',
                            width: 42,
                            height: 42,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 4,
                            height: 90,
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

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
                  const Icon(Icons.explore, color: Colors.orange),
                  const SizedBox(width: 12),
                  Text(
                    "${qibla!.toStringAsFixed(0)}° depuis le Nord",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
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

// 🔤 Widget cardinal
class _Cardinal extends StatelessWidget {
  final String label;
  final Color color;

  const _Cardinal(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }
}
