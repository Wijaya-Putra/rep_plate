import 'package:flutter/widgets.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'food_form_screen.dart';
import 'label_prompt_screen.dart';
import 'scan_review_screen.dart';
import 'ui.dart';

/// Take or pick a photo of a nutrition label; the phone reads it (no network). Pops with the new Food.
/// If the camera or the reading fails, the user can use the AI Prompt instead.
class ScanLabelScreen extends StatefulWidget {
  const ScanLabelScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<ScanLabelScreen> createState() => _ScanLabelScreenState();
}

class _ScanLabelScreenState extends State<ScanLabelScreen> {
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recover();
  }

  /// Android can end this activity while the camera app is open; the photo then waits in the picker.
  Future<void> _recover() async {
    try {
      final lost = await ImagePicker().retrieveLostData();
      final file = lost.isEmpty ? null : (lost.files?.firstOrNull ?? lost.file);
      if (file != null && mounted) await _read(file.path);
    } catch (_) {
      // Not Android, or nothing to recover.
    }
  }

  Future<void> _scan(ImageSource source) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final photo = await ImagePicker().pickImage(source: source);
      if (photo == null) return setState(() => _busy = false);
      await _read(photo.path);
    } catch (_) {
      _fail();
    }
  }

  void _fail() {
    if (mounted) {
      setState(() {
        _busy = false;
        _error = 'The camera or the text reading did not work.';
      });
    }
  }

  Future<void> _read(String path) async {
    if (mounted) setState(() => _busy = true);
    final recognizer = TextRecognizer();
    try {
      final text = (await recognizer.processImage(InputImage.fromFilePath(path))).text;
      if (!mounted) return;
      setState(() => _busy = false);
      final food = await pushScreen<Food>(
          context, ScanReviewScreen(app: widget.app, scan: parseLabelText(text), hasText: text.trim().isNotEmpty));
      if (food != null && mounted) Navigator.of(context).pop(food);
    } catch (_) {
      _fail();
    } finally {
      await recognizer.close();
    }
  }

  Widget _round(IconData icon, String label, VoidCallback? onTap) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(color: Color(0x24FFFFFF), shape: BoxShape.circle),
            child: Icon(icon, color: const Color(0xFFFFFFFF), size: 24),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    return Container(
      color: const Color(0xFF0B1220),
      child: SafeArea(
        child: Column(children: [
          SizedBox(
            height: 56,
            child: Row(children: [
              AppIconButton(
                  icon: LucideIcons.x, tooltip: 'Close camera', color: white, onPressed: () => Navigator.of(context).pop()),
              const Expanded(
                  child: Text('Scan nutrition label',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: white))),
              const SizedBox(width: 44),
            ]),
          ),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              // The system camera app takes the photo, so this frame is a guide only.
              Container(
                width: 280,
                height: 380,
                decoration: BoxDecoration(
                    color: const Color(0x0AFFFFFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: white, width: 2)),
              ),
              const SizedBox(height: 20),
              Text(
                _busy ? 'Reading the label...' : 'Fit the nutrition table inside the frame.\nHold steady, avoid glare.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, height: 22 / 15, color: Color(0xFFE2E8F0)),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Color(0xFFFCA5A5))),
                AppButton('Use the AI Prompt instead',
                    kind: AppButtonKind.text,
                    expand: false,
                    onPressed: () async {
                      final food = await pushScreen<Food>(context, LabelPromptScreen(app: widget.app));
                      if (food != null && context.mounted) Navigator.of(context).pop(food);
                    }),
              ],
            ]),
          ),
          SizedBox(
            height: 140,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _round(LucideIcons.image, 'Pick a photo from the gallery', _busy ? null : () => _scan(ImageSource.gallery)),
              Semantics(
                button: true,
                label: 'Take photo',
                child: GestureDetector(
                  onTap: _busy ? null : () => _scan(ImageSource.camera),
                  child: Container(
                    width: 76,
                    height: 76,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: white, width: 4)),
                    child: const DecoratedBox(decoration: BoxDecoration(color: white, shape: BoxShape.circle)),
                  ),
                ),
              ),
              _round(LucideIcons.pencil, 'Type the label in by hand', () async {
                final food = await pushScreen<Food>(context, FoodFormScreen(app: widget.app));
                if (food != null && context.mounted) Navigator.of(context).pop(food);
              }),
            ]),
          ),
        ]),
      ),
    );
  }
}
