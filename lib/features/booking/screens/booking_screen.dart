import 'package:flutter/material.dart';

class BookingScreen extends StatelessWidget {
  final String serviceId;
  
  const BookingScreen({super.key, required this.serviceId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Réservation'),
      ),
      body: Center(
        child: Text('Écran de réservation pour le service: $serviceId'),
      ),
    );
  }
}