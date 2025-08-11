import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

const Color primaryBlue = Color(0xFF1A3D74);
const Color accentOrange = Color(0xFFEF6C00); // un naranja fuerte y visible

class TokenPage extends StatefulWidget {
  const TokenPage({super.key});

  @override
  State<TokenPage> createState() => _TokenPageState();
}

class _TokenPageState extends State<TokenPage> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Timer _timer;

  static const int totalSeconds = 30; // duración del token (ajustable)
  int remainingSeconds = totalSeconds;

  String token = '';

  @override
  void initState() {
    super.initState();

    // Generar token aleatorio de 6 dígitos
    token = _generateToken();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: totalSeconds),
    )..forward();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (remainingSeconds > 0) {
          remainingSeconds--;
        } else {
          // Token expirado, generar uno nuevo y reiniciar animación y timer
          token = _generateToken();
          remainingSeconds = totalSeconds;
          _controller.forward(from: 0);
        }
      });
    });
  }

  String _generateToken() {
    final random = Random();
    return (random.nextInt(900000) + 100000).toString(); // 6 dígitos
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    super.dispose();
  }

  String get expirationDate {
    final now = DateTime.now();
    final expire = now.add(Duration(seconds: remainingSeconds));
    return '${expire.day.toString().padLeft(2, '0')}/${expire.month.toString().padLeft(2, '0')}/${expire.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generar Token'),
        backgroundColor: primaryBlue,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Úsalo para las operaciones en\nBanca por internet',
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              const Text(
                'Tu Token Digital es',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),

              // El token y círculo animado
              SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Círculo de fondo gris claro
                    CircularProgressIndicator(
                      value: 1,
                      strokeWidth: 8,
                      color: primaryBlue.withOpacity(0.1),
                    ),

                    // Círculo animado con progreso inverso (quedan segundos)
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return CircularProgressIndicator(
                          value: 1 - _controller.value,
                          strokeWidth: 8,
                          color: accentOrange,
                        );
                      },
                    ),

                    // Token número grande
                    Text(
                      token,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: accentOrange,
                        letterSpacing: 8,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              Text(
                'Expira en $remainingSeconds seg',
                style: const TextStyle(
                  color: primaryBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Tu token digital vence el $expirationDate',
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),

              const SizedBox(height: 40),
              // Botón para generar nuevo token manual (opcional)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(180, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    token = _generateToken();
                    remainingSeconds = totalSeconds;
                    _controller.forward(from: 0);
                  });
                },
                child: const Text('Generar nuevo token'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
