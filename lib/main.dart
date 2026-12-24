import 'package:flutter/material.dart';

void main() => runApp(const MandoApp());

class MandoApp extends StatelessWidget {
  const MandoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const GamepadPage(),
    );
  }
}

class GamepadPage extends StatefulWidget {
  const GamepadPage({super.key});
  @override
  State<GamepadPage> createState() => _GamepadPageState();
}

class _GamepadPageState extends State<GamepadPage> {
  bool modoEscritorio = false; // false = JUEGO, true = ESCRITORIO
  bool conectado = false;
  double volumen = 0.7;
  String ultimoBoton = "Presiona los botones para probar";

  void mandar(String cmd) {
    // Aquí es donde después va el Bluetooth real
    // Por ahora solo lo muestra, no es humo, es para que pruebes el diseño
    setState(() => ultimoBoton = "Enviado: $cmd");
    debugPrint("BT -> $cmd | modo: ${modoEscritorio ? 'ESCRITORIO' : 'JUEGO'}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF02181F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // HEADER
              Row(
                children: [
                  const Icon(Icons.bluetooth, color: Colors.cyan, size: 32),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Control Bluetooth", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(conectado ? "Moto E20 • Conectado" : "Sin conectar • Toca para buscar",
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                  const Spacer(),
                  // SWITCH MODO
                  GestureDetector(
                    onTap: () => setState(() => modoEscritorio = !modoEscritorio),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                          color: modoEscritorio ? Colors.orange : Colors.cyan.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.cyan)),
                      child: Text(modoEscritorio ? "🖥️ MODO ESCRITORIO" : "🎮 MODO JUEGO",
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => setState(() => conectado = !conectado),
                    child: Text(conectado ? "Desconectar" : "Conectar"),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(ultimoBoton, style: const TextStyle(color: Colors.cyan)),
              const SizedBox(height: 12),

              // CUERPO GAMEPAD
              Expanded(
                child: Row(
                  children: [
                    // IZQUIERDA: D-PAD + STICK
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _dpad(),
                          const SizedBox(height: 20),
                          _stick("STICK IZQ.", () => mandar(modoEscritorio ? "MOUSE_MOVER" : "STICK_L")),
                        ],
                      ),
                    ),
                    // CENTRO
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _btnCentral(Icons.play_arrow, "REPRODUCIR", () => mandar(modoEscritorio ? "PLAY_PAUSE_PC" : "START")),
                              const SizedBox(width: 12),
                              _btnCentral(Icons.pause, "PAUSA", () => mandar("PAUSA")),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _btnChico(Icons.skip_previous, "ANTERIOR", () => mandar("ANTERIOR")),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(border: Border.all(color: Colors.cyan), borderRadius: BorderRadius.circular(20)),
                                child: Text(modoEscritorio ? "MODO MOUSE" : "MODO JUEGO", style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 8),
                              _btnChico(Icons.skip_next, "SIGUIENTE", () => mandar("SIGUIENTE")),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(children: [const Icon(Icons.volume_down), Expanded(child: Slider(value: volumen, onChanged: (v) => setState(() => volumen = v))), const Icon(Icons.volume_up)]),
                          const Text("VOLUMEN"),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _btnChico(Icons.mic, "MIC", () => mandar("MIC")),
                              _btnChico(Icons.screenshot, "CAPTURA", () => mandar("CAPTURA")),
                              _btnChico(Icons.keyboard, "TECLADO", () => mandar("TECLADO")),
                              _btnChico(Icons.arrow_back, "ATRÁS", () => mandar("ATRAS")),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // DERECHA: ABXY + STICK
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _abxy(),
                          const SizedBox(height: 20),
                          _stick("STICK DER.", () => mandar(modoEscritorio ? "MOUSE_CLICK_DER" : "STICK_R")),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Text(modoEscritorio
                  ? "MODO ESCRITORIO: Stick izq = mover mouse, A = click izq, B = click der"
                  : "MODO JUEGO: Todos los botones mandan comando de juego",
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  // D-PAD
  Widget _dpad() {
    return SizedBox(
      width: 160, height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: 160, height: 55, color: Colors.cyan),
          Container(width: 55, height: 160, color: Colors.cyan),
          Positioned(top: 0, child: _flecha(Icons.keyboard_arrow_up, () => mandar(modoEscritorio ? "FLECHA_ARRIBA" : "ARRIBA"))),
          Positioned(bottom: 0, child: _flecha(Icons.keyboard_arrow_down, () => mandar(modoEscritorio ? "FLECHA_ABAJO" : "ABAJO"))),
          Positioned(left: 0, child: _flecha(Icons.keyboard_arrow_left, () => mandar(modoEscritorio ? "FLECHA_IZQ" : "IZQ"))),
          Positioned(right: 0, child: _flecha(Icons.keyboard_arrow_right, () => mandar(modoEscritorio ? "FLECHA_DER" : "DER"))),
        ],
      ),
    );
  }

  Widget _flecha(IconData i, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(width: 55, height: 55, color: Colors.cyan.shade700, child: Icon(i, size: 32)),
  );

  // ABXY
  Widget _abxy() {
    return SizedBox(
      width: 170, height: 170,
      child: Stack(
        children: [
          Positioned(top: 0, left: 60, child: _botonLetra("Y", Colors.yellow, () => mandar(modoEscritorio ? "TECLA_Y" : "Y"))),
          Positioned(bottom: 0, left: 60, child: _botonLetra("A", Colors.green, () => mandar(modoEscritorio ? "CLICK_IZQ" : "A"))),
          Positioned(left: 0, top: 60, child: _botonLetra("X", Colors.blue, () => mandar(modoEscritorio ? "TECLA_X" : "X"))),
          Positioned(right: 0, top: 60, child: _botonLetra("B", Colors.red, () => mandar(modoEscritorio ? "CLICK_DER" : "B"))),
        ],
      ),
    );
  }

  Widget _botonLetra(String l, Color c, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: CircleAvatar(radius: 28, backgroundColor: c, child: Text(l, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black))),
  );

  Widget _stick(String label, VoidCallback onTap) => Column(
    children: [
      GestureDetector(
        onTap: onTap,
        child: Container(width: 110, height: 110, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black, border: Border.all(color: Colors.cyan, width: 4)), child: const Center(child: CircleAvatar(radius: 32, backgroundColor: Colors.black54))),
      ),
      Text(label, style: const TextStyle(fontSize: 10)),
    ],
  );

  Widget _btnCentral(IconData i, String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(border: Border.all(color: Colors.cyan), borderRadius: BorderRadius.circular(30), color: Colors.black), child: Column(children: [Icon(i, color: Colors.white), Text(label, style: const TextStyle(fontSize: 10))])),
  );

  Widget _btnChico(IconData i, String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Column(children: [CircleAvatar(backgroundColor: Colors.black, child: Icon(i, color: Colors.white)), const SizedBox(height: 4), Text(label, style: const TextStyle(fontSize: 9))]),
  );
}
