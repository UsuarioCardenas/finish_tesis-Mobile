import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import '../models/ticket.dart';
import '../services/history_service.dart';
import '../components/bottom_nav_bar.dart';
import '../services/auth_service.dart';

class HistoryPage extends StatefulWidget {
  final String username;

  const HistoryPage({super.key, required this.username});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String selectedPeriod = 'Esta Semana';
  int visibleItems = 4;

  // State loaded from HistoryService
  final HistoryService _historyService = HistoryService();
  final AuthService _authService = AuthService();
  List<HistoryEntry> _history = [];
  bool _loading = true;
  String? _errorMessage;

  // Datos para calcular estadísticas
  HistorialResponse? _historialCompleto;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    // Verificar si el widget sigue montado
    if (!mounted) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      // Primero intentar cargar el historial completo
      _historialCompleto = await _historyService.fetchHistorialCompleto();
      final list =
          _historialCompleto?.getEntriesForPeriod(selectedPeriod) ?? [];

      // Verificar si el widget sigue montado después de la operación asíncrona
      if (!mounted) return;

      setState(() {
        _history = list;
        _loading = false;
      });
    } catch (e) {
      print('Error principal al cargar historial: $e');
      // Si hay error, intentar cargar con el método de compatibilidad
      try {
        final list = await _historyService.fetchHistory(period: selectedPeriod);

        // Verificar si el widget sigue montado después de la operación asíncrona
        if (!mounted) return;

        setState(() {
          _history = list;
          _loading = false;
        });
      } catch (e) {
        print('Error secundario al cargar historial: $e');
        // Verificar si el widget sigue montado después de la operación asíncrona
        if (!mounted) return;

        setState(() {
          _errorMessage = 'Error al cargar historial: ${e.toString()}';
          _loading = false;
        });
      }
    }
  }

  List<HistoryEntry> get currentHistoryData {
    return _history;
  }

  Map<String, dynamic> get currentStats {
    // Si tenemos datos reales, calcular estadísticas
    if (_historialCompleto != null) {
      final entries = _historialCompleto!.getEntriesForPeriod(selectedPeriod);

      int totalTickets = 0;
      double totalAhorro = 0.0;

      // Calcular total de tickets y ahorro
      for (var entry in entries) {
        totalTickets += entry.tickets.length;
        for (var ticket in entry.tickets) {
          totalAhorro += double.tryParse(ticket.valor) ?? 0;
        }
      }

      return {
        'tickets': '$totalTickets',
        'ahorro': 'S/ ${totalAhorro.toStringAsFixed(0)}',
      };
    } else {
      // Usar datos estáticos si no hay datos reales
      if (selectedPeriod == 'Esta Semana') {
        return {'tickets': '5', 'ahorro': 'S/ 60'};
      } else if (selectedPeriod == 'Este Mes') {
        return {'tickets': '28', 'ahorro': 'S/ 336'};
      } else if (selectedPeriod == 'Trimestre') {
        return {'tickets': '28', 'ahorro': 'S/ 336'};
      } else {
        return {'tickets': '0', 'ahorro': 'S/ 0'};
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = currentStats;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D5F3F),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Historial',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'actualizar') {
                _loadHistory();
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
      body: _loading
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
                    onPressed: _loadHistory,
                    child: const Text('Intentar nuevamente'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tarjetas superiores
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            stats['tickets']!,
                            'Tickets Usados',
                            selectedPeriod,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            stats['ahorro']!,
                            'Ahorro Total',
                            selectedPeriod,
                            Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Filtrar Periodo
                    Row(
                      children: [
                        const Icon(
                          Icons.filter_list,
                          size: 20,
                          color: Color(0xFF2D5F3F),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Filtrar Periodo',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Botones de filtro
                    Row(
                      children: [
                        Expanded(
                          child: _buildFilterButton(
                            'Esta Semana',
                            selectedPeriod == 'Esta Semana',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildFilterButton(
                            'Este Mes',
                            selectedPeriod == 'Este Mes',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFilterButton(
                            'Trimestre',
                            selectedPeriod == 'Trimestre',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildFilterButton(
                            'Personalizado',
                            selectedPeriod == 'Personalizado',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Actividad Reciente
                    Row(
                      children: [
                        const Icon(
                          Icons.history,
                          size: 20,
                          color: Color(0xFF2D5F3F),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Actividad Reciente',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Lista de historial
                    _buildHistoryList(),

                    const SizedBox(height: 16),

                    // Botón cargar más
                    if (visibleItems < _getTotalTickets())
                      Center(
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              visibleItems += 4;
                            });
                          },
                          icon: const Icon(Icons.expand_more),
                          label: const Text('Cargar Más Historial'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF2D5F3F),
                            backgroundColor: Colors.grey[200],
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 3,
        username: widget.username,
      ),
    );
  }

  Widget _buildStatCard(
    String value,
    String label,
    String sublabel,
    Color color,
  ) {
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
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            sublabel,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, bool isSelected) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          selectedPeriod = label;
          visibleItems = 4; // Reset visible items al cambiar filtro
        });
        _loadHistory();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? const Color(0xFF2D5F3F) : Colors.white,
        foregroundColor: isSelected ? Colors.white : Colors.black,
        elevation: isSelected ? 2 : 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(label),
    );
  }

  Widget _buildHistoryList() {
    final entries = currentHistoryData;
    final items = <Widget>[];

    int count = 0;
    for (final day in entries) {
      for (final ticket in day.tickets) {
        if (count >= visibleItems) break;
        items.add(_buildTicketTile(ticket));
        items.add(const Divider());
        count++;
      }
      if (count >= visibleItems) break;
    }

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 8),
              const Text('No hay actividad para este periodo.'),
            ],
          ),
        ),
      );
    }

    return Column(children: items);
  }

  int _getTotalTickets() {
    return currentHistoryData.fold(0, (prev, e) => prev + e.tickets.length);
  }

  Widget _buildTicketTile(Ticket ticket) {
    return ListTile(
      leading: const Icon(Icons.confirmation_number),
      title: Text(ticket.code),
      subtitle: Text('${ticket.date} • ${ticket.establecimientoNombre ?? ''}'),
      trailing: Text(ticket.fechaUso?.split(' ').lastOrNull ?? ''),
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
