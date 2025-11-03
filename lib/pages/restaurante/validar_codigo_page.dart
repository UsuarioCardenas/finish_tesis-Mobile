import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/restaurante/pre_validacion_response.dart';
import '../../models/restaurante/validacion_completa_response.dart';
import '../../services/restaurante/restaurante_service.dart';
import '../../components/restaurante/restaurante_bottom_nav_bar.dart';
import '../../services/auth_service.dart';

class ValidarCodigoPage extends StatefulWidget {
  final String nombreRestaurante;

  const ValidarCodigoPage({Key? key, this.nombreRestaurante = 'Restaurante'})
    : super(key: key);

  @override
  State<ValidarCodigoPage> createState() => _ValidarCodigoPageState();
}

class _ValidarCodigoPageState extends State<ValidarCodigoPage> {
  final RestauranteService _restauranteService = RestauranteService();
  final AuthService _authService = AuthService();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _dniController = TextEditingController();

  bool _isLoading = false;
  bool _showDniValidation = false;

  PreValidacionResponse? _preValidacion;
  String? _errorMessage;

  @override
  void dispose() {
    _codigoController.dispose();
    _dniController.dispose();
    super.dispose();
  }

  // Validar código (Paso 1)
  Future<void> _validarCodigo() async {
    if (_codigoController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Ingrese un código de consumo válido';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final preValidacion = await _restauranteService.preValidarCodigo(
        codigo: _codigoController.text,
      );

      setState(() {
        _preValidacion = preValidacion;
        _showDniValidation = preValidacion.requiereConfirmacion;
        _isLoading = false;
      });

      if (!preValidacion.requiereConfirmacion) {
        _mostrarResultadoExito(
          'Código validado',
          'El código ${preValidacion.ticket.codigo} por valor de S/ ${preValidacion.ticket.valor.toStringAsFixed(2)} ha sido validado correctamente.',
          null,
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  // Validar código con DNI (Paso 2)
  Future<void> _confirmarValidacion() async {
    if (_dniController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Ingrese el DNI del titular';
      });
      return;
    }

    if (_dniController.text.length != 8) {
      setState(() {
        _errorMessage = 'El DNI debe tener 8 dígitos';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final validacionCompleta = await _restauranteService.validarCodigoConDni(
        codigo: _codigoController.text,
        dni: _dniController.text,
      );

      setState(() {
        _isLoading = false;
      });

      _mostrarResultadoExito(
        'Transacción completada',
        'La transacción ha sido registrada exitosamente con el número de comprobante: ${validacionCompleta.transaccion.numeroComprobante}',
        validacionCompleta,
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  // Mostrar resultado exitoso
  void _mostrarResultadoExito(
    String titulo,
    String mensaje,
    ValidacionCompletaResponse? validacion,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(mensaje),
              const SizedBox(height: 16),
              if (validacion != null) ...[
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Información de la transacción:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _infoRow(
                  'Fecha:',
                  '${validacion.transaccion.fechaTransaccion.day}/${validacion.transaccion.fechaTransaccion.month}/${validacion.transaccion.fechaTransaccion.year}',
                ),
                _infoRow(
                  'Monto:',
                  'S/ ${validacion.transaccion.monto.toStringAsFixed(2)}',
                ),
                _infoRow('Código:', validacion.ticket.codigo),
                _infoRow('Estado ticket:', validacion.ticket.estado),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Información del titular:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _infoRow('Nombres:', validacion.policia.nombresCompletos),
                _infoRow('DNI:', validacion.policia.dni),
                _infoRow('Grado:', validacion.policia.grado),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _codigoController.clear();
                _dniController.clear();
                _preValidacion = null;
                _showDniValidation = false;
              });
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  // Widget para mostrar información en filas
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Validar Código de Consumo'),
        backgroundColor: const Color(0xFF1A47B8),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'cerrar_sesion') {
                _cerrarSesion();
              }
            },
            itemBuilder: (BuildContext context) => [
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ingrese el código de consumo:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _codigoController,
                      decoration: InputDecoration(
                        labelText: 'Código',
                        hintText: 'Ej: ABCD-1234',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.qr_code),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-Z0-9\-]'),
                        ),
                      ],
                      textCapitalization: TextCapitalization.characters,
                    ),
                    const SizedBox(height: 16),
                    if (_showDniValidation && _preValidacion != null) ...[
                      const Divider(),
                      const SizedBox(height: 16),
                      Text(
                        _preValidacion!.instrucciones,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Información del titular:',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      _infoRow(
                        'Nombres:',
                        _preValidacion!.duenoTicket.nombresCompletos,
                      ),
                      _infoRow(
                        'DNI:',
                        _preValidacion!.duenoTicket.dni.substring(0, 4) +
                            '****',
                      ),
                      _infoRow('Grado:', _preValidacion!.duenoTicket.grado),
                      const SizedBox(height: 16),
                      Text(
                        'Valor del ticket:',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'S/ ${_preValidacion!.ticket.valor.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Color(
                                0xFF1D9F4E,
                              ), // Color verde para resaltar el valor
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _dniController,
                        decoration: const InputDecoration(
                          labelText: 'DNI del titular',
                          hintText: 'Ingrese el DNI completo',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.badge),
                        ),
                        keyboardType: TextInputType.number,
                        maxLength: 8,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _confirmarValidacion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFF1D9F4E,
                            ), // Verde para botones de acción
                            foregroundColor: Colors.white,
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator()
                              : const Text('Confirmar validación'),
                        ),
                      ),
                    ] else ...[
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _validarCodigo,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFF1D9F4E,
                            ), // Verde para botones de acción
                            foregroundColor: Colors.white,
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator()
                              : const Text('Validar código'),
                        ),
                      ),
                    ],
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(_errorMessage!, style: TextStyle(color: Colors.red)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Instrucciones',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Ingrese el código de consumo proporcionado por el cliente.\n'
                      '2. Si el código es válido, verifique la identidad del titular.\n'
                      '3. Solicite el DNI del titular y verifique que coincida.\n'
                      '4. Complete la validación para registrar la transacción.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: RestauranteBottomNavBar(
        currentIndex: 2,
        nombreRestaurante: widget.nombreRestaurante,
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
