import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ListaDepositos());
}

class ListaDepositos extends StatelessWidget {
  const ListaDepositos({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, 
      title: 'Control de Depósitos',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F4C81), 
          primary: const Color(0xFF0F4C81),
          surface: const Color(0xFFF3F4F6), 
        ),
      ),
      home: const Cuerpo(),
    );
  }
}

class Cuerpo extends StatelessWidget {
  const Cuerpo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6), 
      appBar: AppBar(
        title: const Text(
          "Historial de Depósitos",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0F4C81),
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: 0.2), 
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4.0, bottom: 12.0),
              child: Text(
                "Depósitos Registrados",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            Flexible(child: listaDepositos())
          ],
        ),
      ),
    );
  }
}


Future<List> leer(String url) async {
  final respuesta = await http.get(Uri.parse(url));
  return json.decode(respuesta.body);
}


Widget imgPicture1() {
  return Image.asset("assets/image/banco.jpg");
}


Widget listaDepositos() {
  String url = 'https://jritsqmet.github.io/web-api/depositos.json';

  return FutureBuilder(
    future: leer(url),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      if (snapshot.hasData) {
        final data = snapshot.data!;

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              elevation: 1.5,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item['detalles']['imagen_comprobante'],
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 50,
                      height: 50,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, color: Colors.grey),
                    ),
                  ),
                ),
                title: Text(
                  "${item['banco']}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1F2937),
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    "Cuenta Destino: ${item['destino']['número_cuenta']}",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ),
                onTap: () => verMas(context, item),
                trailing: IconButton(
                  onPressed: () => alertaEstado(context, item['detalles']['estado']),
                  icon: const Icon(Icons.info_outline_rounded, color: Color(0xFF0F4C81)),
                ),
              ),
            );
          },
        );
      } else {
        return const Center(child: Text("No se pudieron cargar los datos."));
      }
    },
  );
}


void verMas(BuildContext context, depositos) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.receipt_long_rounded, color: Color(0xFF0F4C81)),
          const SizedBox(width: 10),
          Text(
            "ID: ${depositos['id']}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min, 
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                depositos['detalles']['imagen_comprobante'],
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            _construirFilaInfo(Icons.credit_card, "Cuenta Origen", depositos['destino']['número_cuenta']),
            _construirFilaInfo(Icons.account_balance_wallet, "Tipo de Cuenta", depositos['destino']['tipo_cuenta']),
            _construirFilaInfo(Icons.payment_rounded, "Método de Pago", depositos['detalles']['método_pago']),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cerrar", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        )
      ],
    ),
  );
}

Widget _construirFilaInfo(IconData icono, String etiqueta, String valor) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6.0),
    child: Row(
      children: [
        Icon(icono, size: 20, color: const Color(0xFF0F4C81)),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(color: Color(0xFF374151), fontSize: 14),
              children: [
                TextSpan(text: "$etiqueta: ", style: const TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: valor),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}


void alertaEstado(BuildContext context, String estado) {
  Color colorEstado = Colors.amber;
  IconData iconoEstado = Icons.pending_actions_rounded;

  if (estado.toLowerCase() == 'aprobado' || estado.toLowerCase() == 'completado') {
    colorEstado = Colors.green;
    iconoEstado = Icons.check_circle_rounded;
  } else if (estado.toLowerCase() == 'rechazado') {
    colorEstado = Colors.red;
    iconoEstado = Icons.cancel_rounded;
  }

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.shield_outlined, color: Color(0xFF0F4C81)),
          SizedBox(width: 10),
          Text("Estado del Depósito", style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      content: Row(
        children: [
          Icon(iconoEstado, color: colorEstado, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "El estado actual es:\n$estado",
              style: const TextStyle(fontSize: 16, color: Color(0xFF374151)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Entendido", style: TextStyle(fontWeight: FontWeight.bold)),
        )
      ],
    ),
  );
}