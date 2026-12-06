import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Permisos Móviles',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F766E),
      ),
      home: const HomePage(),
    );
  }
}

/// Datos de cada permiso (basados en la matriz de permisos)
class PermisoItem {
  final Permission permiso;
  final String nombre;
  final IconData icono;
  final String justificacion;
  final String planRechazo;
  final String dialogoTitulo;
  final String dialogoTexto;

  PermisoItem({
    required this.permiso,
    required this.nombre,
    required this.icono,
    required this.justificacion,
    required this.planRechazo,
    required this.dialogoTitulo,
    required this.dialogoTexto,
  });
}

final List<PermisoItem> kPermisos = [
  PermisoItem(
    permiso: Permission.camera,
    nombre: 'Cámara',
    icono: Icons.photo_camera,
    justificacion: 'Escaneo de códigos QR',
    planRechazo: 'Ingreso manual de folio',
    dialogoTitulo: 'Acceso a Cámara Requerido',
    dialogoTexto: 'Necesitamos la cámara para escanear tu código QR.',
  ),
  PermisoItem(
    permiso: Permission.location,
    nombre: 'Ubicación',
    icono: Icons.location_on,
    justificacion: 'Geolocalización de reporte',
    planRechazo: 'Selección manual en mapa',
    dialogoTitulo: 'Acceso a Ubicación Requerido',
    dialogoTexto: 'Necesitamos tu ubicación para geolocalizar tu reporte.',
  ),
  PermisoItem(
    permiso: Permission.microphone,
    nombre: 'Micrófono',
    icono: Icons.mic,
    justificacion: 'Dictado de observaciones',
    planRechazo: 'Entrada por teclado',
    dialogoTitulo: 'Acceso a Micrófono Requerido',
    dialogoTexto: 'Necesitamos el micrófono para dictar tus observaciones.',
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final Map<Permission, PermissionStatus> _estados = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cargarEstados();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Al volver desde Ajustes, se refresca el estado de cada permiso
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _cargarEstados();
  }

  Future<void> _cargarEstados() async {
    for (final item in kPermisos) {
      _estados[item.permiso] = await item.permiso.status;
    }
    if (mounted) setState(() {});
  }

  // Paso 1 del ciclo: verificar estado
  Future<void> gestionarPermiso(PermisoItem item) async {
    final status = await item.permiso.status;
    if (!mounted) return;

    if (status.isGranted) {
      abrirResultado(item);
    } else if (status.isPermanentlyDenied) {
      await openAppSettings();
    } else {
      mostrarDialogoInformativo(item);
    }
  }

  // Paso 3 del ciclo: diálogo educativo
  void mostrarDialogoInformativo(PermisoItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(item.icono),
        title: Text(item.dialogoTitulo),
        content: Text(item.dialogoTexto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Ahora no'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              solicitarPermiso(item);
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  // Pasos 4 y 5 del ciclo: prompt del sistema y manejo de respuesta
  Future<void> solicitarPermiso(PermisoItem item) async {
    final resultado = await item.permiso.request();
    await _cargarEstados();
    if (!mounted) return;

    if (resultado.isGranted) {
      abrirResultado(item);
    } else if (resultado.isPermanentlyDenied) {
      gestionarRechazoPermiso(item);
    }
  }

  void gestionarRechazoPermiso(PermisoItem item) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Permiso bloqueado. Habilítalo en Ajustes.'),
        action: SnackBarAction(
          label: 'Ajustes',
          onPressed: () => openAppSettings(),
        ),
      ),
    );
  }

  void abrirResultado(PermisoItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResultadoPage(item: item)),
    );
  }

  (String, Color) _etiqueta(PermissionStatus? s) {
    if (s == null) return ('Verificando…', Colors.grey);
    if (s.isGranted) return ('Concedido', Colors.green);
    if (s.isPermanentlyDenied) return ('Bloqueado', Colors.red);
    if (s.isDenied) return ('No concedido', Colors.orange);
    return ('Limitado', Colors.blueGrey);
  }

  Widget _tarjeta(PermisoItem item) {
    final scheme = Theme.of(context).colorScheme;
    final (texto, color) = _etiqueta(_estados[item.permiso]);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(item.icono, color: scheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.nombre,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    texto,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Uso: ${item.justificacion}'),
            const SizedBox(height: 4),
            Text(
              'Si lo rechazas: ${item.planRechazo}',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: () => gestionarPermiso(item),
                child: const Text('Probar permiso'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Permisos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: scheme.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Principio de mínimo privilegio: solo pedimos lo '
                    'necesario, en el momento justo.',
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final item in kPermisos) ...[
            _tarjeta(item),
            const SizedBox(height: 12),
          ],
          ListTile(
            leading: const Icon(Icons.wifi),
            title: const Text('INTERNET · Permiso normal'),
            subtitle: const Text(
              'Se otorga al instalar. Sincronización con API Cloud.',
            ),
          ),
        ],
      ),
    );
  }
}

class ResultadoPage extends StatelessWidget {
  final PermisoItem item;
  const ResultadoPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(item.nombre)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 96, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              'Permiso de ${item.nombre.toLowerCase()} autorizado',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(item.justificacion),
          ],
        ),
      ),
    );
  }
}