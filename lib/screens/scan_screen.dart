import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../services/ocr_service.dart';
import '../services/receipt_parser.dart';
import '../data/scan_result_store.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  // Camera
  CameraController? _cameraCtrl;
  List<CameraDescription> _cameras = [];
  bool _cameraReady = false;
  bool _isCameraMode = true;

  // Processing
  bool _isProcessing = false;
  String _statusText = '';

  // Scan beam animation
  late final AnimationController _beamCtrl;

  @override
  void initState() {
    super.initState();
    _beamCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;

      _cameraCtrl = CameraController(
        _cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _cameraCtrl!.initialize();
      if (mounted) setState(() => _cameraReady = true);
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  @override
  void dispose() {
    _beamCtrl.dispose();
    _cameraCtrl?.dispose();
    super.dispose();
  }

  // ─── SCAN FROM CAMERA ──────────────────────────────────────
  Future<void> _scanFromCamera() async {
    if (_cameraCtrl == null || !_cameraCtrl!.value.isInitialized) return;
    if (_isProcessing) return;

    try {
      setState(() {
        _isProcessing = true;
        _statusText = 'Capturare imagine...';
      });

      final photo = await _cameraCtrl!.takePicture();
      await _processImageFile(photo.path);
    } catch (e) {
      _showError('Eroare cameră: $e');
    }
  }

  // ─── SCAN FROM GALLERY ─────────────────────────────────────
  Future<void> _scanFromGallery() async {
    if (_isProcessing) return;

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (image == null) return;

      setState(() {
        _isProcessing = true;
        _statusText = 'Procesare imagine...';
      });

      await _processImageFile(image.path);
    } catch (e) {
      _showError('Eroare: $e');
    }
  }

  // ─── CORE PIPELINE ─────────────────────────────────────────
  Future<void> _processImageFile(String imagePath) async {
    try {
      // Step 1: OCR
      setState(() => _statusText = 'Citire text (OCR)...');
      final rawText = await OcrService.extractText(imagePath);

      if (rawText.trim().isEmpty) {
        _showError('Nu am putut citi textul.\nAsigură-te că checul e bine iluminat.');
        return;
      }

      // Step 2: Parse
      setState(() => _statusText = 'Analizare produse...');
      final parsed = ReceiptParser.parse(rawText);

      if (parsed.products.isEmpty) {
        _showError('Nu am găsit produse pe check.\nÎncearcă o fotografie mai clară.');
        return;
      }

      // Step 3: Save result & navigate
      setState(() => _statusText = 'Finalizare...');
      ScanResultStore.lastResult = parsed;

      if (mounted) {
        setState(() => _isProcessing = false);
        context.go('/receipt/scanned');
      }
    } catch (e) {
      _showError('Eroare procesare: $e');
    }
  }

  void _showError(String message) {
    setState(() => _isProcessing = false);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: Text(
          'SCANARE EȘUATĂ',
          style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 3, color: AppColors.dark),
        ),
        content: Text(message, style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.ink)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: GoogleFonts.bebasNeue(fontSize: 18, color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            DarkGridBackground(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SCAN RECEIPT',
                      style: GoogleFonts.bebasNeue(fontSize: 28, letterSpacing: 3, color: Colors.white)),
                    Text('// POINTEAZĂ CAMERA LA CHECK //',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9, color: Colors.white.withOpacity(0.3), letterSpacing: 1.5)),
                  ],
                ),
              ),
            ),

            // Mode tabs
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(child: _ModeTab(
                    label: '📷 Camera',
                    isActive: _isCameraMode,
                    onTap: () => setState(() => _isCameraMode = true),
                  )),
                  const Gap(8),
                  Expanded(child: _ModeTab(
                    label: '🖼 Upload',
                    isActive: !_isCameraMode,
                    onTap: () => setState(() => _isCameraMode = false),
                  )),
                ],
              ),
            ),

            // Viewfinder
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    color: AppColors.dark,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Camera preview OR placeholder
                        if (_isCameraMode && _cameraReady && _cameraCtrl != null)
                          CameraPreview(_cameraCtrl!)
                        else
                          _ViewfinderPlaceholder(),

                        // Corner brackets
                        ..._buildCorners(),

                        // Animated beam (only when not processing)
                        if (!_isProcessing)
                          _BeamWidget(controller: _beamCtrl),

                        // Processing overlay
                        if (_isProcessing)
                          _ProcessingOverlay(statusText: _statusText),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const Gap(14),

            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  PrimaryButton(
                    label: _isCameraMode ? '📷 FOTOGRAFIAZĂ' : '⚡ PROCESEAZĂ',
                    onTap: _isCameraMode ? _scanFromCamera : _scanFromGallery,
                    isLoading: _isProcessing,
                  ),
                  const Gap(10),
                  GestureDetector(
                    onTap: _isProcessing ? null : _scanFromGallery,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        border: Border.all(color: AppColors.line, width: 1.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Text('📁 ALEGE DIN GALERIE',
                          style: GoogleFonts.dmSans(
                            fontSize: 14, fontWeight: FontWeight.w700,
                            letterSpacing: 0.5, color: AppColors.ink)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Gap(14),

            InfoStrip(lines: const [
              '🔍 AI CITEȘTE AUTOMAT PRODUSELE & PREȚURILE',
              '🌿 CLASIFICĂ FIECARE PRODUS (COMMON/RARE/TRASH)',
              '⚡ CALCULEAZĂ XP-UL TĂU',
              '🍳 SUGEREAZĂ REȚETE DIN PRODUSELE CUMPĂRATE',
            ]),

            const Gap(16),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCorners() {
    const size = 28.0;
    const w = 3.0;
    const pad = 14.0;
    return [
      Positioned(top: pad, left: pad, child: _Corner(size: size, strokeWidth: w, type: _CornerType.tl)),
      Positioned(top: pad, right: pad, child: _Corner(size: size, strokeWidth: w, type: _CornerType.tr)),
      Positioned(bottom: pad, left: pad, child: _Corner(size: size, strokeWidth: w, type: _CornerType.bl)),
      Positioned(bottom: pad, right: pad, child: _Corner(size: size, strokeWidth: w, type: _CornerType.br)),
    ];
  }
}

// ─── VIEWFINDER PLACEHOLDER ──────────────────────────────────
class _ViewfinderPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.dark,
      child: CustomPaint(
        painter: _HatchPainter(),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('📄', style: TextStyle(fontSize: 56)),
              const Gap(10),
              Text(
                'POINTEAZĂ CAMERA\nLA CHECK',
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceMono(
                  fontSize: 10, color: Colors.white.withOpacity(0.15), letterSpacing: 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── PROCESSING OVERLAY ───────────────────────────────────────
class _ProcessingOverlay extends StatelessWidget {
  final String statusText;
  const _ProcessingOverlay({required this.statusText});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.75),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.accent, strokeWidth: 3),
          const Gap(20),
          Text(
            'PROCESARE...',
            style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 4, color: Colors.white),
          ),
          const Gap(8),
          Text(
            statusText,
            style: GoogleFonts.spaceMono(
              fontSize: 10, color: Colors.white.withOpacity(0.5), letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}

// ─── SCAN BEAM ────────────────────────────────────────────────
class _BeamWidget extends StatelessWidget {
  final AnimationController controller;
  const _BeamWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        // Ease in-out bounce
        final pos = t < 0.5 ? 2 * t * t : -1 + (4 - 2 * t) * t;
        return Positioned(
          top: pos * (MediaQuery.of(context).size.height * 0.5),
          left: 0, right: 0,
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.transparent,
                AppColors.accent.withOpacity(0.8),
                AppColors.accent,
                AppColors.accent.withOpacity(0.8),
                Colors.transparent,
              ]),
              boxShadow: [
                BoxShadow(color: AppColors.accent.withOpacity(0.5), blurRadius: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── CORNER BRACKETS ─────────────────────────────────────────
enum _CornerType { tl, tr, bl, br }

class _Corner extends StatelessWidget {
  final double size, strokeWidth;
  final _CornerType type;
  const _Corner({required this.size, required this.strokeWidth, required this.type});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size), painter: _CornerPainter(strokeWidth, type));
}

class _CornerPainter extends CustomPainter {
  final double sw;
  final _CornerType type;
  _CornerPainter(this.sw, this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.accent..strokeWidth = sw..style = PaintingStyle.stroke;
    final w = size.width;
    final h = size.height;
    final path = Path();
    switch (type) {
      case _CornerType.tl: path.moveTo(0, h); path.lineTo(0, 0); path.lineTo(w, 0);
      case _CornerType.tr: path.moveTo(0, 0); path.lineTo(w, 0); path.lineTo(w, h);
      case _CornerType.bl: path.moveTo(0, 0); path.lineTo(0, h); path.lineTo(w, h);
      case _CornerType.br: path.moveTo(0, h); path.lineTo(w, h); path.lineTo(w, 0);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => false;
}

class _HatchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF111008)..strokeWidth = 0;
    for (double i = 0; i <= size.width + size.height; i += 20) {
      canvas.drawLine(Offset(i, 0), Offset(0, i), paint);
    }
  }
  @override
  bool shouldRepaint(_HatchPainter old) => false;
}

// ─── MODE TAB ────────────────────────────────────────────────
class _ModeTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _ModeTab({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: isActive ? AppColors.dark : AppColors.white,
          border: Border.all(color: isActive ? AppColors.dark : AppColors.line, width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(label,
            style: GoogleFonts.dmSans(
              fontSize: 12, fontWeight: FontWeight.w700,
              letterSpacing: 0.6, color: isActive ? Colors.white : AppColors.muted)),
        ),
      ),
    );
  }
}
