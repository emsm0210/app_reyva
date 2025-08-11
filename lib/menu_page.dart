import 'package:flutter/material.dart';
import 'token_page.dart'; // Aquí va la pantalla Token (que crearás)
import 'presupuestos_page.dart'; // Aquí va la pantalla Presupuestos (que crearás)

const Color primaryBlue = Color(0xFF1A3D74);

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Defino lista de accesos
    final List<MenuAccess> accesses = [
      MenuAccess(
        title: 'Token',
        icon: Icons.vpn_key,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TokenPage()),
          );
        },
      ),
      MenuAccess(
        title: 'Presupuestos',
        icon: Icons.description,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PresupuestosPage()),
          );
        },
      ),
      // Podés agregar más accesos aquí...
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Menú Principal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: accesses.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 columnas
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 3 / 2, // Ajusta según el alto/ancho deseado
          ),
          itemBuilder: (context, index) {
            final access = accesses[index];
            return GestureDetector(
              onTap: access.onTap,
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: primaryBlue.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Icon(access.icon, size: 36, color: primaryBlue),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        access.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class MenuAccess {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  MenuAccess({required this.title, required this.icon, required this.onTap});
}
