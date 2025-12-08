import 'dart:async';
import 'package:flutter/material.dart';
import '../components/bottom_nav_bar.dart';
import '../models/ticket.dart';
import '../models/codigo_consumo_response.dart';
import '../services/ticket_service.dart';
import '../services/auth_service.dart';

class UseTicketPage extends StatefulWidget {
  final String username;
  final String? date;
  final String? code;
  final String? value;

  const UseTicketPage({
    super.key,
    required this.username,
    this.date,
    this.code,
    this.value,
  });

  @override
  State<UseTicketPage> createState() => _UseTicketPageState();
}

class _UseTicketPageState extends State<UseTicketPage> {
  final TicketService _ticketService = TicketService();
  final AuthService _authService = AuthService();

  // Para mostrar estado de carga y códigos generados
  bool _isLoading = false;
  String? _errorMessage;
  CodigoConsumoResponse? _codigoGenerado;

  // Data de tickets activos
  List<Ticket> activosData = [];
  int selectedTicketIndex = 0;
  bool isListExpanded = false;

  // Timer para polling
  Timer? _pollingTimer;
  int _ticketIdActivo = 0; // ID del ticket con código generado

  @override
  void initState() {
    super.initState();
    _cargarTickets();
  }

  @override
  void dispose() {
    _detenerPolling();
    super.dispose();
  }

  // Iniciar polling para verificar si el ticket fue usado
  void _iniciarPolling(int ticketId) {
    _detenerPolling(); // Detener cualquier polling anterior
    _ticketIdActivo = ticketId;

    print(
      '🔄 Iniciando polling para ticket ID: $ticketId (verificación cada 10 segundos)',
    );

    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      print('🔍 Verificando estado del ticket $ticketId...');
      await _verificarEstadoTicket();
    });
  }

  // Detener polling
  void _detenerPolling() {
    if (_pollingTimer != null) {
      print('⏹️ Deteniendo polling');
      _pollingTimer?.cancel();
      _pollingTimer = null;
      _ticketIdActivo = 0;
    }
  }

  // Verificar si el ticket fue usado
  Future<void> _verificarEstadoTicket() async {
    if (_ticketIdActivo == 0) return;

    try {
      final ticketsResponse = await _ticketService.fetchMisTickets();

      // Buscar el ticket en la lista de usados
      final ticketUsado = ticketsResponse.usados.any(
        (t) => t.id == _ticketIdActivo,
      );

      if (ticketUsado) {
        print('✅ ¡Ticket $_ticketIdActivo fue usado! Recargando lista...');

        // Detener polling
        _detenerPolling();

        // Recargar lista de tickets
        await _cargarTickets();

        // Limpiar código generado
        if (mounted) {
          setState(() {
            _codigoGenerado = null;

            // Ajustar índice si es necesario
            if (activosData.isEmpty) {
              selectedTicketIndex = 0;
            } else if (selectedTicketIndex >= activosData.length) {
              selectedTicketIndex = 0;
            }
          });
        }

        // Mostrar notificación
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Ticket usado exitosamente'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error al verificar estado del ticket: $e');
    }
  }

  Future<void> _cargarTickets() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Cargar tickets activos desde el servicio
      final tickets = await _ticketService.getActiveTickets();

      setState(() {
        activosData = tickets;
        _isLoading = false;

        // Si viene con un código específico, buscar ese ticket
        if (widget.code != null && tickets.isNotEmpty) {
          for (int i = 0; i < tickets.length; i++) {
            if (tickets[i].code == widget.code) {
              selectedTicketIndex = i;
              break;
            }
          }
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar tickets: ${e.toString()}';
        _isLoading = false;
        // Sin datos de respaldo - mostrar error
        activosData = [];

        // Si viene con un código específico, buscar ese ticket
        if (widget.code != null && activosData.isNotEmpty) {
          for (int i = 0; i < activosData.length; i++) {
            if (activosData[i].code == widget.code) {
              selectedTicketIndex = i;
              break;
            }
          }
        }
      });
    }
  }

  // Método para generar código de consumo
  Future<void> _generarCodigoConsumo() async {
    if (activosData.isEmpty) return;

    final ticketId = activosData[selectedTicketIndex].id;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _codigoGenerado = null;
    });

    try {
      final respuesta = await _ticketService.generarCodigoConsumo(
        ticketId.toString(),
      );
      setState(() {
        _codigoGenerado = respuesta;
        _isLoading = false;
      });

      // Si el código se generó exitosamente, iniciar polling
      if (respuesta.success) {
        print(
          '✅ Código generado exitosamente. Iniciando verificación automática...',
        );
        _iniciarPolling(ticketId);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al generar código: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  // El otro initState fue eliminado y se usará el que incluimos más arriba

  @override
  Widget build(BuildContext context) {
    // Manejar el caso cuando no hay tickets
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF2D5F3F),
          title: const Text(
            'Usar Ticket',
            style: TextStyle(color: Colors.white),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (activosData.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF2D5F3F),
          title: const Text(
            'Usar Ticket',
            style: TextStyle(color: Colors.white),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                _errorMessage ?? 'No hay tickets activos disponibles',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _cargarTickets,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final selectedTicket = activosData[selectedTicketIndex];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D5F3F),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Usar Ticket',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'actualizar') {
                _cargarTickets();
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
      body: RefreshIndicator(
        onRefresh: _cargarTickets,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header - Lista de tickets
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isListExpanded = !isListExpanded;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.receipt,
                              size: 20,
                              color: Colors.grey[700],
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Seleccionar Ticket',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          isListExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: Colors.grey[700],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Lista de tickets activos para seleccionar (desplegable)
                if (isListExpanded)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: activosData.length,
                      itemBuilder: (context, index) {
                        final ticket = activosData[index];
                        final isSelected = index == selectedTicketIndex;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedTicketIndex = index;
                              isListExpanded = false;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF2D5F3F)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF2D5F3F)
                                    : Colors.grey[300]!,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.confirmation_number,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey[700],
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ticket.code,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                      Text(
                                        'Vence: ${ticket.date}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isSelected
                                              ? Colors.white70
                                              : Colors.grey[600],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  ticket.value,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.check_circle,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                if (isListExpanded) const SizedBox(height: 24),

                // Mostrar código generado si existe
                if (_codigoGenerado != null && _codigoGenerado!.success) ...[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green, width: 2),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 56,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'CÓDIGO DE CONSUMO',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green.shade300),
                          ),
                          child: Text(
                            _codigoGenerado!.codigo ?? '-',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4,
                              color: Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_codigoGenerado!.data?.instrucciones != null) ...[
                          Text(
                            _codigoGenerado!.data!.instrucciones,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.timer,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Válido por ${_codigoGenerado!.data?.minutosValidez ?? 5} minutos',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        if (_codigoGenerado!.data?.esCodigoReusado == true) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 16,
                                  color: Colors.orange[800],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Código reutilizado',
                                  style: TextStyle(
                                    color: Colors.orange[800],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ] else if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // Ticket Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D5F3F),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      // Icono
                      const Icon(
                        Icons.restaurant,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(height: 16),

                      // TICKET
                      const Text(
                        'TICKET',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Valor
                      Text(
                        selectedTicket.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Divider
                      Container(
                        height: 1,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),

                      // Usuario
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'PARA:',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            'DNI:',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${widget.username} C. Pérez',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Text(
                            '12345678',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Código
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'CODIGO:',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            selectedTicket.code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Botón para generar código
                ElevatedButton.icon(
                  onPressed: _codigoGenerado != null
                      ? null
                      : _generarCodigoConsumo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D5F3F),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code, color: Colors.white),
                  label: Text(
                    _codigoGenerado != null
                        ? 'CÓDIGO GENERADO'
                        : 'GENERAR CÓDIGO DE CONSUMO',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        username: widget.username,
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
