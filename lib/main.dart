import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
  ]);
  runApp(const FlightSimulatorApp());
}

class FlightSimulatorApp extends StatelessWidget {
  const FlightSimulatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flight Simulator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090E1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00D4FF),
          secondary: Color(0xFF0077FF),
          surface: Color(0xFF0D1626),
        ),
      ),
      home: const AircraftViewerPage(),
    );
  }
}

class AircraftViewerPage extends StatefulWidget {
  const AircraftViewerPage({super.key});

  @override
  State<AircraftViewerPage> createState() => _AircraftViewerPageState();
}

class _AircraftViewerPageState extends State<AircraftViewerPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E1A),
      body: Stack(
        children: [
          _buildBackground(),
          Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: Row(
                  children: [
                    _buildLeftPanel(),
                    Expanded(child: _build3DViewer()),
                    _buildRightPanel(),
                  ],
                ),
              ),
              _buildBottomBar(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: [Color(0xFF0D1E3A), Color(0xFF090E1A)],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1626).withValues(alpha: 0.9),
        border: const Border(
          bottom: BorderSide(color: Color(0xFF00D4FF), width: 1),
        ),
      ),
      child: Row(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF00D4FF), width: 1),
                ),
                child: const Icon(Icons.flight, color: Color(0xFF00D4FF), size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FLIGHT SIMULATOR',
                    style: TextStyle(
                      color: Color(0xFF00D4FF),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                    ),
                  ),
                  Text(
                    'Aircraft Model Viewer',
                    style: TextStyle(
                      color: const Color(0xFF00D4FF).withValues(alpha: 0.6),
                      fontSize: 10,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          _buildStatusBadge('ENGINES', 'ACTIVE', Colors.greenAccent),
          const SizedBox(width: 16),
          _buildStatusBadge('NAV', 'ONLINE', const Color(0xFF00D4FF)),
          const SizedBox(width: 16),
          _buildStatusBadge('AUTOPILOT', 'ENGAGED', Colors.orangeAccent),
          const Spacer(),
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) => Opacity(
              opacity: _pulseAnimation.value,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Colors.redAccent, size: 8),
                    SizedBox(width: 6),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: color.withValues(alpha: 0.6), fontSize: 9, letterSpacing: 1.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1),
        ),
      ],
    );
  }

  Widget _buildLeftPanel() {
    return Container(
      width: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF0D1626).withValues(alpha: 0.85),
        border: const Border(right: BorderSide(color: Color(0xFF1A3050), width: 1)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildHUDGauge('ALT', '32000', 'ft'),
            const SizedBox(height: 20),
            _buildHUDGauge('SPD', '850', 'km/h'),
            const SizedBox(height: 20),
            _buildHUDGauge('HDG', '270°', ''),
            const SizedBox(height: 20),
            _buildVerticalBar('FUEL', 0.72, Colors.greenAccent),
            const SizedBox(height: 12),
            _buildVerticalBar('ENG', 0.85, const Color(0xFF00D4FF)),
          ],
        ),
      ),
    );
  }

  Widget _buildRightPanel() {
    return Container(
      width: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF0D1626).withValues(alpha: 0.85),
        border: const Border(left: BorderSide(color: Color(0xFF1A3050), width: 1)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildHUDGauge('LAT', '40.71°', 'N'),
            const SizedBox(height: 20),
            _buildHUDGauge('LON', '74.00°', 'W'),
            const SizedBox(height: 20),
            _buildHUDGauge('TEMP', '-56', '°C'),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF00D4FF).withValues(alpha: 0.2), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildControlHint(Icons.touch_app, 'Drag to rotate'),
                  const SizedBox(height: 6),
                  _buildControlHint(Icons.zoom_in, 'Pinch to zoom'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlHint(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00D4FF).withValues(alpha: 0.5), size: 12),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF00D4FF).withValues(alpha: 0.5),
              fontSize: 9,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHUDGauge(String label, String value, String unit) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF00D4FF).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF00D4FF).withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFF00D4FF).withValues(alpha: 0.6),
              fontSize: 9,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF00D4FF),
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
            ),
          ),
          if (unit.isNotEmpty)
            Text(
              unit,
              style: TextStyle(color: const Color(0xFF00D4FF).withValues(alpha: 0.5), fontSize: 9),
            ),
        ],
      ),
    );
  }

  Widget _buildVerticalBar(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: color.withValues(alpha: 0.6), fontSize: 9, letterSpacing: 1.5),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${(value * 100).toInt()}%',
          style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _build3DViewer() {
    return Stack(
      children: [
        ModelViewer(
          src: 'assets/axis_fighter_plane.glb',
          alt: 'Aircraft 3D Model',
          autoRotate: true,
          cameraControls: true,
          disableZoom: false,
          backgroundColor: Colors.blueAccent.shade100,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _CornerBracketPainter()),
          ),
        ),
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF090E1A).withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF00D4FF).withValues(alpha: 0.3), width: 1),
                ),
                child: const Text(
                  'AIRPLANE MODEL · INTERACTIVE 3D',
                  style: TextStyle(
                    color: Color(0xFF00D4FF),
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1626).withValues(alpha: 0.9),
        border: const Border(top: BorderSide(color: Color(0xFF00D4FF), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildBottomStat(Icons.flight_takeoff, 'DEPARTURE', 'JFK'),
          _buildBottomStat(Icons.flight_land, 'ARRIVAL', 'LAX'),
          _buildBottomStat(Icons.access_time, 'ETA', '05:42'),
          _buildBottomStat(Icons.route, 'DISTANCE', '4,500 km'),
          _buildBottomStat(Icons.wb_sunny_outlined, 'WEATHER', 'CLEAR'),
        ],
      ),
    );
  }

  Widget _buildBottomStat(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00D4FF).withValues(alpha: 0.5), size: 14),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.5),
                fontSize: 9,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFF00D4FF),
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00D4FF).withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    const length = 24.0, margin = 20.0;
    canvas.drawLine(Offset(margin, margin), Offset(margin + length, margin), paint);
    canvas.drawLine(Offset(margin, margin), Offset(margin, margin + length), paint);
    canvas.drawLine(Offset(size.width - margin, margin), Offset(size.width - margin - length, margin), paint);
    canvas.drawLine(Offset(size.width - margin, margin), Offset(size.width - margin, margin + length), paint);
    canvas.drawLine(Offset(margin, size.height - margin), Offset(margin + length, size.height - margin), paint);
    canvas.drawLine(Offset(margin, size.height - margin), Offset(margin, size.height - margin - length), paint);
    canvas.drawLine(Offset(size.width - margin, size.height - margin), Offset(size.width - margin - length, size.height - margin), paint);
    canvas.drawLine(Offset(size.width - margin, size.height - margin), Offset(size.width - margin, size.height - margin - length), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
