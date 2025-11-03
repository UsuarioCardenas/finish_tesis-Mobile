import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../components/restaurante/restaurante_bottom_nav_bar.dart';
import '../../models/restaurante/transacciones_hoy_response.dart';
import '../../services/restaurante/restaurante_service.dart';
import '../../services/auth_service.dart';

class TransaccionesPage extends StatefulWidget {
  final String nombreRestaurante;

  const TransaccionesPage({Key? key, required this.nombreRestaurante})
    : super(key: key);

  @override
  State<TransaccionesPage> createState() => _TransaccionesPageState();
}

class _TransaccionesPageState extends State<TransaccionesPage> {
  final RestauranteService _restauranteService = RestauranteService();
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  String? _errorMessage;
  TransaccionesHoyResponse? _transaccionesHoy;

  final currencyFormatter = NumberFormat.currency(
    locale: 'es_PE',
    symbol: 'S/',
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();
    _loadTransacciones();
  }

  Future<void> _loadTransacciones() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final transacciones = await _restauranteService.getTransaccionesHoy();

      if (!mounted) return;

      setState(() {
        _transaccionesHoy = transacciones;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error al cargar transacciones: ${e.toString()}';
        _isLoading = false;
      });
      print('Error cargando transacciones: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A47B8),
        automaticallyImplyLeading: false,
        title: const Text(
          'Transacciones del Día',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'actualizar') {
                _loadTransacciones();
              } else if (value == 'cerrar_sesion') {
                _cerrarSesion();
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'actualizar',
                child: Row(
                  children: [
                    Icon(Icons.refresh, color: Colors.black87),
                    SizedBox(width: 12),
                    Text('Actualizar'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'cerrar_sesion',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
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
          ? Center(child: Text(_errorMessage!))
          : RefreshIndicator(
              onRefresh: _loadTransacciones,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tarjeta de resumen
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: Color(0xFF1A47B8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              'Resumen del Día',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildResumenItem(
                                  'Fecha',
                                  _transaccionesHoy?.fecha ??
                                      DateFormat(
                                        'yyyy-MM-dd',
                                      ).format(DateTime.now()),
                                  Icons.calendar_today,
                                ),
                                _buildDivider(),
                                _buildResumenItem(
                                  'Transacciones',
                                  _transaccionesHoy?.totalTransacciones
                                          .toString() ??
                                      '0',
                                  Icons.receipt_long,
                                ),
                                _buildDivider(),
                                _buildResumenItem(
                                  'Monto Total',
                                  currencyFormatter.format(
                                    _transaccionesHoy?.montoTotal ?? 0,
                                  ),
                                  Icons.attach_money,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Lista de transacciones
                    const Text(
                      'Detalle de Transacciones',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_transaccionesHoy != null &&
                        _transaccionesHoy!.transacciones.isNotEmpty)
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _transaccionesHoy!.transacciones.length,
                        itemBuilder: (context, index) {
                          final transaccion =
                              _transaccionesHoy!.transacciones[index];
                          return Card(
                            elevation: 1,
                            margin: const EdgeInsets.only(bottom: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ExpansionTile(
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${DateFormat('HH:mm').format(transaccion.fechaTransaccion)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    currencyFormatter.format(transaccion.monto),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Color(0xFF3F7AAF),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                transaccion.policia.nombreCompleto,
                                style: const TextStyle(fontSize: 14),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      _buildDetailRow(
                                        'Ticket',
                                        transaccion.codigoTicket,
                                      ),
                                      _buildDetailRow(
                                        'Policía',
                                        '${transaccion.policia.grado} ${transaccion.policia.nombreCompleto}',
                                      ),
                                      _buildDetailRow(
                                        'DNI',
                                        transaccion.policia.dni,
                                      ),
                                      _buildDetailRow(
                                        'Fecha',
                                        DateFormat(
                                          'dd/MM/yyyy',
                                        ).format(transaccion.fechaTransaccion),
                                      ),
                                      _buildDetailRow(
                                        'Hora',
                                        DateFormat(
                                          'HH:mm:ss',
                                        ).format(transaccion.fechaTransaccion),
                                      ),
                                      _buildDetailRow('Tipo', transaccion.tipo),
                                      _buildDetailRow(
                                        'Monto',
                                        currencyFormatter.format(
                                          transaccion.monto,
                                        ),
                                      ),
                                      if (transaccion.observaciones.isNotEmpty)
                                        _buildDetailRow(
                                          'Observaciones',
                                          transaccion.observaciones,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    else
                      Card(
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.receipt_long,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No hay transacciones registradas hoy',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Las transacciones aparecerán aquí cuando los policías utilicen sus tickets',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
        currentIndex: 1,
        nombreRestaurante: widget.nombreRestaurante,
      ),
    );
  }

  Widget _buildResumenItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white.withOpacity(0.3),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label + ':',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Está seguro que desea cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }
}
