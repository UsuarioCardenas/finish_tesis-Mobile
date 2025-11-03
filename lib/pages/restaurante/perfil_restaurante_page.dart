import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../components/restaurante/restaurante_bottom_nav_bar.dart';
import '../../models/restaurante/perfil_restaurante.dart';
import '../../models/restaurante/cambiar_password.dart';
import '../../models/restaurante/actualizar_perfil.dart';
import '../../services/restaurante/restaurante_service.dart';
import '../../services/auth_service.dart';

class PerfilRestaurantePage extends StatefulWidget {
  final String nombreRestaurante;

  const PerfilRestaurantePage({Key? key, required this.nombreRestaurante})
    : super(key: key);

  @override
  State<PerfilRestaurantePage> createState() => _PerfilRestaurantePageState();
}

class _PerfilRestaurantePageState extends State<PerfilRestaurantePage> {
  final RestauranteService _restauranteService = RestauranteService();
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  String? _errorMessage;
  PerfilRestaurante? _perfilRestaurante;

  // Controladores para la edición de perfil
  late TextEditingController _nombresController;
  late TextEditingController _apellidosController;
  late TextEditingController _telefonoController;
  late TextEditingController _cargoController;

  // Controladores para cambio de contraseña
  final TextEditingController _passwordActualController =
      TextEditingController();
  final TextEditingController _passwordNuevaController =
      TextEditingController();
  final TextEditingController _confirmarPasswordController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _nombresController = TextEditingController();
    _apellidosController = TextEditingController();
    _telefonoController = TextEditingController();
    _cargoController = TextEditingController();
    _loadPerfil();
  }

  @override
  void dispose() {
    _nombresController.dispose();
    _apellidosController.dispose();
    _telefonoController.dispose();
    _cargoController.dispose();
    _passwordActualController.dispose();
    _passwordNuevaController.dispose();
    _confirmarPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadPerfil() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final perfil = await _restauranteService.getPerfil();

      if (!mounted) return;

      _nombresController.text = perfil.usuario.nombres;
      _apellidosController.text = perfil.usuario.apellidos;
      _telefonoController.text = perfil.usuario.telefono;
      _cargoController.text = perfil.usuario.cargo;

      setState(() {
        _perfilRestaurante = perfil;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error al cargar perfil: ${e.toString()}';
        _isLoading = false;
      });
      print('Error cargando perfil: $e');
    }
  }

  Future<void> _actualizarPerfil() async {
    // Validación básica
    if (_nombresController.text.isEmpty || _apellidosController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nombres y apellidos son requeridos')),
      );
      return;
    }

    try {
      // Mostrar indicador de carga
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Actualizando perfil...')));

      final response = await _restauranteService.actualizarPerfil(
        nombres: _nombresController.text,
        apellidos: _apellidosController.text,
        telefono: _telefonoController.text,
        cargo: _cargoController.text,
      );

      if (!mounted) return;

      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(response.mensaje)));

      // Recargar perfil para mostrar los cambios
      await _loadPerfil();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _cambiarPassword() async {
    // Validación básica
    if (_passwordActualController.text.isEmpty ||
        _passwordNuevaController.text.isEmpty ||
        _confirmarPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todos los campos son requeridos')),
      );
      return;
    }

    if (_passwordNuevaController.text != _confirmarPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')),
      );
      return;
    }

    try {
      // Mostrar indicador de carga
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cambiando contraseña...')));

      final response = await _restauranteService.cambiarPassword(
        passwordActual: _passwordActualController.text,
        passwordNueva: _passwordNuevaController.text,
        confirmarPassword: _confirmarPasswordController.text,
      );

      if (!mounted) return;

      // Mostrar mensaje de éxito y redirigir al login
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Contraseña Actualizada'),
            content: Text(response.mensaje + '\n\n' + response.nota),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await _authService.logout();
                  if (!mounted) return;
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/login', (route) => false);
                },
                child: const Text('Aceptar'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      // Limpiar campos
      _passwordActualController.clear();
      _passwordNuevaController.clear();
      _confirmarPasswordController.clear();
    }
  }

  void _mostrarDialogoCambioPassword() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cambiar Contraseña'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _passwordActualController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña Actual',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordNuevaController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Nueva Contraseña',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _confirmarPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirmar Contraseña',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _cambiarPassword();
              },
              child: const Text('Cambiar'),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cerrar Sesión'),
          content: const Text('¿Estás seguro que deseas cerrar sesión?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                await _authService.logout();
                if (!mounted) return;

                Navigator.of(context).pop(); // Cierra el diálogo
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                ); // Navega a login y elimina todas las rutas anteriores
              },
              child: const Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A47B8),
        automaticallyImplyLeading: false,
        title: const Text(
          'Mi Perfil',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.white),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : RefreshIndicator(
              onRefresh: _loadPerfil,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Información del establecimiento
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Color(0xFF1A47B8),
                                  child: Icon(
                                    Icons.restaurant,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _perfilRestaurante
                                                ?.establecimiento
                                                .nombreComercial ??
                                            '',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        _perfilRestaurante
                                                ?.establecimiento
                                                .razonSocial ??
                                            '',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _infoRow(
                              Icons.business,
                              'RUC',
                              _perfilRestaurante?.establecimiento.ruc ?? '',
                            ),
                            const SizedBox(height: 8),
                            _infoRow(
                              Icons.pin_drop,
                              'Dirección',
                              _perfilRestaurante?.establecimiento.direccion ??
                                  '',
                            ),
                            const SizedBox(height: 8),
                            _infoRow(
                              Icons.phone,
                              'Teléfono',
                              _perfilRestaurante?.establecimiento.telefono ??
                                  '',
                            ),
                            const SizedBox(height: 8),
                            _infoRow(
                              Icons.email,
                              'Email',
                              _perfilRestaurante
                                      ?.establecimiento
                                      .emailContacto ??
                                  '',
                            ),
                            const SizedBox(height: 8),
                            _infoRow(
                              Icons.calendar_today,
                              'Fecha de Afiliación',
                              DateFormat('dd/MM/yyyy').format(
                                _perfilRestaurante
                                        ?.establecimiento
                                        .fechaAfiliacion ??
                                    DateTime.now(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _infoRow(
                              Icons.circle,
                              'Estado',
                              _perfilRestaurante?.establecimiento.estado ??
                                  'Activo',
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Información del usuario
                    const Text(
                      'Información Personal',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _nombresController,
                              decoration: const InputDecoration(
                                labelText: 'Nombres',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _apellidosController,
                              decoration: const InputDecoration(
                                labelText: 'Apellidos',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _telefonoController,
                              decoration: const InputDecoration(
                                labelText: 'Teléfono',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _cargoController,
                              decoration: const InputDecoration(
                                labelText: 'Cargo',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _actualizarPerfil,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(
                                    0xFF1D9F4E,
                                  ), // Cambiado a verde para botones de acción
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text('Guardar Cambios'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Seguridad
                    const Text(
                      'Seguridad',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.lock_outline,
                          color: Color(0xFF1A47B8),
                        ),
                        title: const Text('Cambiar Contraseña'),
                        subtitle: const Text(
                          'Actualiza tu contraseña de acceso',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _mostrarDialogoCambioPassword,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.exit_to_app,
                          color: Colors.red,
                        ),
                        title: const Text('Cerrar Sesión'),
                        subtitle: const Text('Salir de la cuenta'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _showLogoutDialog(context),
                      ),
                    ),

                    const SizedBox(
                      height: 40,
                    ), // Espacio para el bottom nav bar
                  ],
                ),
              ),
            ),
      bottomNavigationBar: RestauranteBottomNavBar(
        currentIndex: 3,
        nombreRestaurante: widget.nombreRestaurante,
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}
