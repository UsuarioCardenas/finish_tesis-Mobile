import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../components/restaurante/restaurante_bottom_nav_bar.dart';
import '../../models/restaurante/estadisticas_restaurante.dart';
import '../../services/restaurante/restaurante_service.dart';
import '../../services/auth_service.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class EstadisticasPage extends StatefulWidget {
  final String nombreRestaurante;

  const EstadisticasPage({Key? key, required this.nombreRestaurante})
    : super(key: key);

  @override
  State<EstadisticasPage> createState() => _EstadisticasPageState();
}

class _EstadisticasPageState extends State<EstadisticasPage> {
  final RestauranteService _restauranteService = RestauranteService();
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  String? _errorMessage;
  EstadisticasRestaurante? _estadisticas;

  // Para selección de fechas
  DateTime _fechaInicio = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  ); // Primer día del mes

  // Calcular fecha fin: el menor entre último día del mes y hoy
  late DateTime _fechaFin = () {
    final ultimoDiaMes = DateTime(
      DateTime.now().year,
      DateTime.now().month + 1,
      0,
    ); // Último día del mes
    final hoy = DateTime.now();

    // Retornar el que sea menor (no puede ser fecha futura)
    return ultimoDiaMes.isAfter(hoy) ? hoy : ultimoDiaMes;
  }();

  final currencyFormatter = NumberFormat.currency(
    locale: 'es_PE',
    symbol: 'S/',
    decimalDigits: 2,
  );

  final dateFormatter = DateFormat('dd/MM/yyyy');

  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _loadEstadisticas();
  }

  Future<void> _loadEstadisticas() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final estadisticas = await _restauranteService.getEstadisticas(
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
      );

      if (!mounted) return;

      setState(() {
        _estadisticas = estadisticas;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error al cargar estadísticas: ${e.toString()}';
        _isLoading = false;
      });
      print('Error cargando estadísticas: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: _fechaInicio, end: _fechaFin),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF1A47B8)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fechaInicio = picked.start;
        _fechaFin = picked.end;
      });
      _loadEstadisticas();
    }
  }

  Future<void> _generarReportePDF(String tipo) async {
    if (_isGeneratingPdf) return;

    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Generando reporte PDF...')));

      final pdfBytes = await _restauranteService.generarReportePdf(tipo: tipo);

      if (!mounted) return;

      final output = await getTemporaryDirectory();
      final file = File('${output.path}/reporte_$tipo.pdf');
      await file.writeAsBytes(pdfBytes);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reporte generado con éxito')),
      );

      await OpenFile.open(file.path);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al generar reporte: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingPdf = false;
        });
      }
    }
  }

  void _cerrarSesion() {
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
          'Estadísticas',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'actualizar') {
                _loadEstadisticas();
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
              onRefresh: _loadEstadisticas,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selector de rango de fecha
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        onTap: () => _selectDateRange(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.date_range,
                                color: Color(0xFF1A47B8),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Rango de Fechas',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${dateFormatter.format(_fechaInicio)} - ${dateFormatter.format(_fechaFin)}',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Generar Reporte (botones en UI)
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 8.0,
                              ),
                              child: Text(
                                'Generar Reporte',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF1A47B8,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.today,
                                  color: Color(0xFF1A47B8),
                                ),
                              ),
                              title: const Text('Reporte Diario'),
                              subtitle: const Text('Ventas del día actual'),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: _isGeneratingPdf
                                  ? null
                                  : () => _generarReportePDF('diario'),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.calendar_view_week,
                                  color: Colors.green,
                                ),
                              ),
                              title: const Text('Reporte Semanal'),
                              subtitle: const Text('Últimos 7 días'),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: _isGeneratingPdf
                                  ? null
                                  : () => _generarReportePDF('semanal'),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFF15A24,
                                  ).withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.calendar_month,
                                  color: Color(0xFFF15A24),
                                ),
                              ),
                              title: const Text('Reporte Mensual'),
                              subtitle: const Text('Mes completo'),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: _isGeneratingPdf
                                  ? null
                                  : () => _generarReportePDF('mensual'),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Resumen
                    const Text(
                      'Resumen del Periodo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Tarjetas de estadísticas
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Total',
                            _estadisticas?.resumen.totalTransacciones
                                    .toString() ??
                                '0',
                            'Transacciones',
                            const Color(0xFF1A47B8),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            'Promedio',
                            _estadisticas?.resumen.promedioTransaccionesDiarias
                                    .toStringAsFixed(1) ??
                                '0.0',
                            'Diario',
                            Colors.indigo,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    _buildStatCard(
                      'Monto Total',
                      currencyFormatter.format(
                        _estadisticas?.resumen.montoTotal ?? 0,
                      ),
                      'Periodo',
                      const Color(0xFFF15A24), // Color naranja personalizado
                      fullWidth: true,
                    ),

                    const SizedBox(height: 24),

                    // Detalle por tipo de transacción
                    const Text(
                      'Por Tipo de Transacción',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_estadisticas != null &&
                        _estadisticas!.porTipo.isNotEmpty)
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _estadisticas!.porTipo.length,
                        itemBuilder: (context, index) {
                          final tipo = _estadisticas!.porTipo[index];
                          return Card(
                            elevation: 1,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(
                                  0xFF2D5F3F,
                                ).withOpacity(0.1),
                                child: const Icon(
                                  Icons.receipt,
                                  color: Color(0xFF1A47B8),
                                ),
                              ),
                              title: Text(tipo.tipo),
                              subtitle: Text('${tipo.cantidad} transacciones'),
                              trailing: Text(
                                currencyFormatter.format(tipo.monto),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF1A47B8),
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    else
                      const Card(
                        elevation: 1,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: Text('No hay datos disponibles'),
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Transacciones por día
                    const Text(
                      'Transacciones por Día',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_estadisticas != null &&
                        _estadisticas!.transaccionesPorDia.isNotEmpty)
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _estadisticas!.transaccionesPorDia.length,
                        itemBuilder: (context, index) {
                          final dia = _estadisticas!.transaccionesPorDia[index];
                          // Convertir fecha de YYYY-MM-DD a un objeto DateTime
                          final fecha = DateTime.parse(dia.fecha);
                          return Card(
                            elevation: 1,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.indigo.withOpacity(0.1),
                                child: Text(
                                  fecha.day.toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo,
                                  ),
                                ),
                              ),
                              title: Text(dateFormatter.format(fecha)),
                              subtitle: Text('${dia.cantidad} transacciones'),
                              trailing: Text(
                                currencyFormatter.format(dia.monto),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF3F7AAF),
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    else
                      const Card(
                        elevation: 1,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: Text('No hay datos disponibles'),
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
        currentIndex: 3,
        nombreRestaurante: widget.nombreRestaurante,
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    String subtitle,
    Color color, {
    bool fullWidth = false,
  }) {
    final card = Card(
      color: color,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: card) : card;
  }
}
