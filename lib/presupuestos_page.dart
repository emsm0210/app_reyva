import 'package:flutter/material.dart';

const Color primaryBlue = Color(0xFF1A3D74);

class PresupuestosPage extends StatelessWidget {
  const PresupuestosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Presupuestos')),
      body: const Center(
        child: Text('Aquí irá la funcionalidad de presupuestos'),
      ),
    );
  }
}
