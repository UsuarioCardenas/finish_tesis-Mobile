import 'package:flutter/material.dart';
import '../components/bottom_nav_bar.dart';
import '../models/ticket.dart';
import '../models/mis_tickets_response.dart';
import '../services/ticket_service.dart';
import '../services/auth_service.dart';

class TicketsPage extends StatefulWidget {
  final String username;

  const TicketsPage({super.key, required this.username});

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage>
    with AutomaticKeepAliveClientMixin {
  String selectedFilter = 'Activos';
  final TicketService _ticketService = TicketService();
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  String? _errorMessage;

  // Datos de tickets
  MisTicketsResponse? _ticketsData;

  // Valores calculados (para evitar recalcular en cada build)
  int _cachedTotalValor = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    // Verificar si el widget sigue montado antes de actualizar el estado
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ticketsResponse = await _ticketService.fetchMisTickets();
      // Verificar si el widget sigue montado después de la operación asíncrona
      if (!mounted) return;

      // Calcular valor total UNA VEZ cuando se cargan los datos
      double totalValor = 0;
      for (var ticket in ticketsResponse.activos) {
        totalValor += ticket.valor;
      }

      setState(() {
        _ticketsData = ticketsResponse;
        _cachedTotalValor = totalValor.toInt();
        _isLoading = false;
      });
    } catch (e) {
      // Verificar si el widget sigue montado después de la operación asíncrona
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error al cargar tickets: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Necesario para AutomaticKeepAliveClientMixin

    List<Ticket> currentData = [];
    int totalActivos = 0;
    int totalValor = 0;

    // Usar datos de API si están disponibles
    if (_ticketsData != null) {
      if (selectedFilter == 'Activos') {
        currentData = _ticketsData!.activos;
      } else if (selectedFilter == 'Usados') {
        currentData = _ticketsData!.usados;
      } else {
        currentData = _ticketsData!.expirados;
      }
      totalActivos = _ticketsData!.totalActivos;
      // Usar el valor ya calculado en lugar de recalcular
      totalValor = _cachedTotalValor;
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D5F3F),
        automaticallyImplyLeading: false, // No mostrar botón de retroceso
        title: const Text(
          'Mis Tickets',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'actualizar') {
                _loadTickets();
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
          : Column(
              children: [
                // Tarjetas superiores
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          '$totalActivos',
                          'Tickets Activos',
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'S/ $totalValor',
                          'Valor Total',
                          Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),

                // Filtros
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildFilterChip(
                        'Activos',
                        selectedFilter == 'Activos',
                        Colors.green,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'Usados',
                        selectedFilter == 'Usados',
                        Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'Expirados',
                        selectedFilter == 'Expirados',
                        Colors.red,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Título de sección
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.confirmation_number,
                        size: 18,
                        color: Color(0xFF2D5F3F),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Tickets ${selectedFilter}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Lista de tickets
                Expanded(
                  child: currentData.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.info_outline,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No hay tickets ${selectedFilter.toLowerCase()}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadTickets,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: currentData.length,
                            itemBuilder: (context, index) {
                              final t = currentData[index];
                              return _buildTicketCard(
                                id: t.id.toString(),
                                date: t.date,
                                code: t.code,
                                value: t.value,
                                status: selectedFilter,
                                usado: t.usedAt,
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 1,
        username: widget.username,
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, Color color) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : Colors.grey[300]!),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildTicketCard({
    required String id,
    required String date,
    required String code,
    required String value,
    required String status,
    String? usado,
  }) {
    Color statusColor;
    String statusText;

    if (status == 'Activos') {
      statusColor = Colors.green;
      statusText = 'Activo';
    } else if (status == 'Usados') {
      statusColor = Colors.orange;
      statusText = 'Usado';
    } else {
      statusColor = Colors.red;
      statusText = 'Expirado';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icono de ticket
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: status == 'Expirados'
                  ? Colors.grey[400]
                  : const Color(0xFF2D5F3F),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.confirmation_number,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Información del ticket
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TICKET',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Vence: $date',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Código: $code',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                if (usado != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Usado: $usado',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Estado (sin botón)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              statusText,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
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
