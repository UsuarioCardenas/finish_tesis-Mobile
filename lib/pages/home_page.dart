import 'package:flutter/material.dart';
import '../components/bottom_nav_bar.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/storage_service.dart';
import '../models/perfil_completo.dart';
import '../utils/constants.dart';
import '../utils/session_manager.dart';

class HomePage extends StatefulWidget {
  final String username;

  const HomePage({super.key, required this.username});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();
  final StorageService _storageService = StorageService();
  final SessionManager _sessionManager = SessionManager();

  bool _isLoading = true;
  String? _errorMessage;
  PerfilCompleto? _perfilData;
  bool _isSessionActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadPerfilData();
    _sessionManager.startSessionHeartbeat();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionManager.stopSessionHeartbeat();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Cuando la app vuelve a primer plano, verificamos la sesión
    if (state == AppLifecycleState.resumed) {
      _verifySession();
    }
  }

  // Verificar si la sesión sigue activa cuando la app vuelve a primer plano
  Future<void> _verifySession() async {
    bool isSessionActive = await _sessionManager.performImmediateHeartbeat();
    if (mounted) {
      setState(() {
        _isSessionActive = isSessionActive;
      });

      if (!isSessionActive) {
        // Opcionalmente, mostrar un diálogo de sesión expirada
        _showSessionExpiredDialog();
      }
    }
  }

  Future<void> _loadPerfilData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final perfil = await _profileService.fetchPerfilCompleto();

      // Mostramos los datos que estamos recibiendo para depuración
      print(
        'Perfil recibido - ID: "${perfil.informacionPersonal.id}", Nombres: "${perfil.informacionPersonal.nombres}"',
      );

      // Verificamos si los datos son válidos (cualquier campo importante vacío indica problema)
      if (perfil.informacionPersonal.id.isEmpty ||
          perfil.informacionPersonal.nombres.isEmpty) {
        throw Exception('No se pudo obtener información de perfil válida');
      }

      if (!mounted) return;

      setState(() {
        _perfilData = perfil;
        _isLoading = false;
      });

      print('Perfil cargado: ${perfil.informacionPersonal.nombresCompletos}');
      print('Tickets activos: ${perfil.resumenTickets.ticketsActivos}');
      print('Ahorro: S/ ${perfil.resumenTickets.ahorroTotal}');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error al cargar perfil: ${e.toString()}';
        _isLoading = false;
      });
      print('Error cargando perfil: $e');

      // Mostrar mensaje en la consola para ayudar en depuración
      print(
        'Asegúrate de que el servidor esté en ejecución en la URL: ${Constants.perfilPoliciaEndpoint}',
      );
    }
  }

  // Diálogo para cerrar sesión manualmente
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
                _sessionManager.stopSessionHeartbeat();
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

  // Diálogo para cuando la sesión ha expirada
  void _showSessionExpiredDialog() {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sesión Expirada'),
          content: const Text(
            'Tu sesión ha expirado o se ha cerrado. Por favor, inicia sesión nuevamente.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                await _authService.logout();
                if (!mounted) return;

                Navigator.of(context).pop(); // Cierra el diálogo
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
  }

  // Refrescar datos periódicamente
  Future<void> _refreshData() async {
    if (!_isLoading && mounted) {
      await _loadPerfilData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D5F3F),
        automaticallyImplyLeading: false, // No mostrar botón de retroceso
        title: const Text(
          'Mi Perfil',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog(context);
              } else if (value == 'refresh') {
                _loadPerfilData();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Actualizar'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(_errorMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loadPerfilData,
                    child: const Text('Intentar nuevamente'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Header con avatar y nombre
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Avatar
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D5F3F),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Nombre
                          Text(
                            _perfilData?.informacionPersonal.nombresCompletos ??
                                'Cargando...',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Cargo
                          Text(
                            _perfilData?.informacionPersonal.grado ??
                                'Cargando...',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // DNI
                          Text(
                            'DNI: ${_perfilData?.informacionPersonal.dni ?? ""}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Estadísticas
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildStatCard(
                                _perfilData?.resumenTickets.ticketsActivos
                                        .toString() ??
                                    '0',
                                'Tickets Activos',
                              ),
                              _buildStatCard(
                                _perfilData?.resumenTickets.ticketsUsadosEsteMes
                                        .toString() ??
                                    '0',
                                'Usados Este Mes',
                              ),
                              _buildStatCard(
                                'S/ ${_perfilData?.resumenTickets.ahorroTotal.toStringAsFixed(2) ?? '0.00'}',
                                'Ahorro Total',
                                isOrange: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Información Personal
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.person,
                                size: 18,
                                color: Colors.grey[700],
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Información Personal',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          _buildInfoRow(
                            'Rango:',
                            _perfilData?.informacionPersonal.grado ?? '-',
                          ),
                          _buildDivider(),
                          _buildInfoRow(
                            'DNI:',
                            _perfilData?.informacionPersonal.dni ?? '-',
                          ),
                          _buildDivider(),
                          _buildInfoRow(
                            'Área:',
                            _perfilData?.ubicacionOrganizacional.area ?? '-',
                          ),
                          _buildDivider(),
                          _buildInfoRow(
                            'ID:',
                            _perfilData?.informacionPersonal.id ?? '-',
                          ),
                          _buildDivider(),
                          _buildInfoRow(
                            'Email:',
                            _perfilData?.informacionPersonal.email ?? '-',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Estado de Cuenta
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estado de Cuenta',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _perfilData
                                                ?.informacionPersonal
                                                .nombresCompletos ??
                                            'Cargando...',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Usuario ID: ${_perfilData?.informacionPersonal.id != null && _perfilData!.informacionPersonal.id.length >= 8 ? _perfilData!.informacionPersonal.id.substring(0, 8) : _perfilData?.informacionPersonal.id ?? "-"}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Estado',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      'Sesión activa',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Tickets disponibles',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      '${_perfilData?.resumenTickets.ticketsActivos ?? 0} activos',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Acciones Rápidas
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.flash_on,
                                size: 18,
                                color: Colors.orange,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Acciones Rápidas',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          _buildActionTile(
                            icon: Icons.confirmation_number,
                            title: 'Mis Tickets',
                            subtitle: 'Ver tickets disponibles',
                            color: const Color(0xFF2D5F3F),
                          ),
                          _buildActionTile(
                            icon: Icons.add_circle,
                            title: 'Usar Ticket',
                            subtitle: 'Marcar salida',
                            color: Colors.green,
                          ),
                          _buildActionTile(
                            icon: Icons.history,
                            title: 'Historial',
                            subtitle: 'Ver tickets usados',
                            color: Colors.orange,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Soporte Técnico
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D5F3F),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.headset_mic,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Soporte Técnico',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '¿Tienes algún problema o consulta? Nuestro equipo está aquí para ayudarte.',
                            style: TextStyle(
                              color: Colors.grey[300],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    // Mostrar diálogo con información de contacto
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Contacto Soporte'),
                                        content: const Text(
                                          'Línea de ayuda: (01) 328-6700\nHorario: Lunes a Viernes 8:00 - 17:00',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text('Cerrar'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.phone, size: 16),
                                  label: const Text('Llamar'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white.withOpacity(
                                      0.2,
                                    ),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    // Mostrar diálogo con información de WhatsApp
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('WhatsApp Soporte'),
                                        content: const Text(
                                          'WhatsApp: +51 987 654 321\nResponderemos a la brevedad posible.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text('Cerrar'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.chat, size: 16),
                                  label: const Text('WhatsApp'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white.withOpacity(
                                      0.2,
                                    ),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 0,
        username: _perfilData?.informacionPersonal.nombres ?? widget.username,
      ),
    );
  }

  Widget _buildStatCard(String value, String label, {bool isOrange = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isOrange ? Colors.orange : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      height: 1,
      color: Colors.grey[200],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    // Determinar la ruta según el título
    String route = '/';
    if (title == 'Mis Tickets') {
      route = '/tickets';
    } else if (title == 'Usar Ticket') {
      route = '/use_ticket';
    } else if (title == 'Historial') {
      route = '/history';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        onTap: () {
          // Navegar a la ruta correspondiente
          Navigator.pushNamed(
            context,
            route,
            arguments: {
              'username':
                  _perfilData?.informacionPersonal.nombres ?? widget.username,
            },
          );
        },
      ),
    );
  }
}
