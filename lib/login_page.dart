import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import 'menu_page.dart';

const Color primaryBlue = Color(0xFF1A3D74);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _secureStorage = const FlutterSecureStorage();
  final LocalAuthentication _localAuth = LocalAuthentication();

  bool _isAuthenticating = false;
  bool _canCheckBiometrics = false;

  late final AnimationController _animController;
  late final List<Animation<Offset>> _slideAnimations;
  late final List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _checkBiometricSupport();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _slideAnimations = List.generate(
      4,
      (index) =>
          Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
            CurvedAnimation(
              parent: _animController,
              curve: Interval(
                0.2 * index,
                0.2 * index + 0.5,
                curve: Curves.easeOut,
              ),
            ),
          ),
    );

    _fadeAnimations = List.generate(
      4,
      (index) => Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _animController,
          curve: Interval(0.2 * index, 0.2 * index + 0.5, curve: Curves.easeIn),
        ),
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometricSupport() async {
    bool canCheck = await _localAuth.canCheckBiometrics;
    bool isDeviceSupported = await _localAuth.isDeviceSupported();
    setState(() {
      _canCheckBiometrics = canCheck && isDeviceSupported;
    });
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    String username = _usernameController.text.trim();
    String password = _passwordController.text;

    // Simular login y guardar
    await _secureStorage.write(key: 'username', value: username);
    await _secureStorage.write(key: 'password', value: password);

    if (!mounted) return; // <-- chequeo agregado

    _showMessage('Inicio de sesión exitoso');

    if (_canCheckBiometrics) {
      bool? enableBio = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Desea activar ingreso con biometría?'),
          content: const Text(
            'Para futuros accesos podrá ingresar usando huella o reconocimiento facial.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sí'),
            ),
          ],
        ),
      );

      if (!mounted) return; // <-- chequeo agregado

      if (enableBio == true) {
        await _secureStorage.write(key: 'biometry_enabled', value: 'true');
        _showMessage('Ingreso biométrico activado');
      }
    }

    if (!mounted) return; // <-- chequeo antes de navegar

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const MenuPage()));
  }

  Future<void> _loginWithBiometrics() async {
    try {
      setState(() => _isAuthenticating = true);

      bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Autenticarse para iniciar sesión',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      setState(() => _isAuthenticating = false);

      if (didAuthenticate) {
        String? savedUsername = await _secureStorage.read(key: 'username');
        String? savedPassword = await _secureStorage.read(key: 'password');
        String? bioEnabled = await _secureStorage.read(key: 'biometry_enabled');

        if (bioEnabled == 'true' &&
            savedUsername != null &&
            savedPassword != null) {
          _showMessage('Autenticado como $savedUsername');
          // Aquí haces login automático con credenciales guardadas
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MenuPage()),
          );
        } else {
          _showMessage(
            'No hay credenciales guardadas o no está activada la biometría',
          );
        }
      }
    } catch (e) {
      setState(() => _isAuthenticating = false);
      _showMessage('Error en biometría: $e');
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    Widget formFields = Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SlideTransition(
            position: _slideAnimations[0],
            child: FadeTransition(
              opacity: _fadeAnimations[0],
              child: TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person, color: primaryBlue),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Ingrese usuario' : null,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SlideTransition(
            position: _slideAnimations[1],
            child: FadeTransition(
              opacity: _fadeAnimations[1],
              child: TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock, color: primaryBlue),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Ingrese contraseña' : null,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SlideTransition(
            position: _slideAnimations[2],
            child: FadeTransition(
              opacity: _fadeAnimations[2],
              child: ElevatedButton(
                onPressed: _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Ingresar'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_canCheckBiometrics)
            SlideTransition(
              position: _slideAnimations[3],
              child: FadeTransition(
                opacity: _fadeAnimations[3],
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.fingerprint, color: Colors.white),
                  onPressed: _isAuthenticating ? null : _loginWithBiometrics,
                  label: _isAuthenticating
                      ? const Text('Autenticando...')
                      : const Text('Ingresar con biometría'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: isWide
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(child: Container()),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Logo circular pequeño
                              const CircleAvatar(
                                radius: 40,
                                backgroundColor: primaryBlue,
                                backgroundImage: AssetImage(
                                  'assets/icons/icon.png',
                                ),
                              ),
                              const SizedBox(height: 24),
                              formFields,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: Container()),
                  ],
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Logo circular pequeño
                          const CircleAvatar(
                            radius: 40,
                            backgroundColor: primaryBlue,
                            backgroundImage: AssetImage(
                              'assets/icons/icon.png',
                            ),
                          ),
                          const SizedBox(height: 24),
                          formFields,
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
