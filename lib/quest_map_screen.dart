import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

/// Basit bir görev noktası veri modeli.
class QuestPoint {
  final String id;
  final String title;
  final String description;
  final LatLng location;
  bool isReachable;
  double distanceMeters;

  QuestPoint({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    this.isReachable = false,
    this.distanceMeters = 0,
  });
}

class QuestMapScreen extends StatefulWidget {
  const QuestMapScreen({super.key});

  @override
  State<QuestMapScreen> createState() => _QuestMapScreenState();
}

class _QuestMapScreenState extends State<QuestMapScreen> {
  Position? _currentPosition;
  bool _permissionDenied = false;
  bool _isInitializing = true;
  String _statusMessage = 'Konum izin bekleniyor...';
  QuestPoint? _selectedQuest;
  StreamSubscription<Position>? _positionStreamSubscription;

  final List<QuestPoint> _questPoints = [
    QuestPoint(
      id: 'quest_1',
      title: 'Ejderha Mağarası',
      description: 'Ejderhanın saklandığı mağarayı keşfet.',
      location: const LatLng(41.015137, 28.979530),
    ),
    QuestPoint(
      id: 'quest_2',
      title: 'Gizemli Kütüphane',
      description: 'Antik kitapları topla.',
      location: const LatLng(41.008240, 28.978359),
    ),
    QuestPoint(
      id: 'quest_3',
      title: 'Kutsal Çeşme',
      description: 'Şifalı suyu bulun ve ödül al.',
      location: const LatLng(41.012241, 28.972111),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initializeLocationTracking();
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeLocationTracking() async {
    final PermissionStatus status = await Permission.locationWhenInUse.request();

    if (status.isGranted) {
      _permissionDenied = false;
      await _loadCurrentPosition();
      _startPositionStream();
    } else {
      _permissionDenied = true;
      _statusMessage =
          'Konum izni reddedildi. Ayarlardan konum iznini açın.';
    }

    if (mounted) {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  Future<void> _loadCurrentPosition() async {
    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _updateQuestDistances();
      await _moveCameraToCurrentLocation();
    } catch (e) {
      _statusMessage = 'Konum alınırken hata oluştu: $e';
    }
  }

  void _startPositionStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStreamSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen((Position position) {
      _currentPosition = position;
      _updateQuestDistances();
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _updateQuestDistances() {
    if (_currentPosition == null) {
      return;
    }

    for (final quest in _questPoints) {
      final distance = Geolocator.distanceBetween(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        quest.location.latitude,
        quest.location.longitude,
      );

      quest.distanceMeters = distance;
      quest.isReachable = distance <= 50;
    }

    if (_selectedQuest != null) {
      final refreshed =
          _questPoints.firstWhere((quest) => quest.id == _selectedQuest!.id);
      _selectedQuest = refreshed;
    }
  }

  Future<void> _moveCameraToCurrentLocation() async {
    if (_currentPosition == null) {
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konumunuza gitme işlevi harita modu etkin olmadığında devre dışı.'),
        ),
      );
    }
  }

  Widget _buildStatusCard() {
    if (_isInitializing) {
      return const Text('Konum hazırlanıyor...');
    }

    if (_permissionDenied) {
      return const Text(
        'Konum izni verilmedi. Harita aktif değil.',
        style: TextStyle(color: Colors.redAccent),
      );
    }

    if (_currentPosition == null) {
      return Text(_statusMessage);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mevcut konum: ${_currentPosition!.latitude.toStringAsFixed(5)}, ${_currentPosition!.longitude.toStringAsFixed(5)}',
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          _statusMessage,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildQuestActionArea() {
    if (_selectedQuest == null) {
      return const Text('Haritadaki bir göreve dokun ve ilerlemeyi gör.');
    }

    final quest = _selectedQuest!;
    final isReachable = quest.isReachable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          quest.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(quest.description),
        const SizedBox(height: 8),
        Text(
          'Mesafe: ${quest.distanceMeters.toStringAsFixed(0)} metre',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: isReachable ? () => _completeQuest(quest) : null,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          child: Text(isReachable ? 'Görevi Tamamla / Ödülü Al' : 'Hedefe çok uzaksın'),
        ),
      ],
    );
  }

  void _completeQuest(QuestPoint quest) {
    if (!quest.isReachable) return;

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tebrikler!'),
          content: Text('${quest.title} noktasını başarıyla tamamladın.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tamam'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LifeQuest Haritası'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          _buildGoogleMap(),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: _buildStatusCard(),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 12,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: _buildQuestActionArea(),
            ),
          ),
        ],
      ),
      floatingActionButton: _currentPosition == null
          ? null
          : FloatingActionButton.extended(
              label: const Text('Konuma Git'),
              icon: const Icon(Icons.my_location),
              onPressed: _moveCameraToCurrentLocation,
            ),
    );
  }

  Widget _buildGoogleMap() {
    return Container(
      color: Colors.grey.shade200,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.map, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Harita modu şu anda API anahtarı olmadan devre dışı bırakıldı.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              SizedBox(height: 8),
              Text(
                'Google Maps API anahtarını AndroidManifest.xml içinde ekleyerek harita ekranını etkinleştirebilirsiniz.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
