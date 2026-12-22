import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'food_form_screen.dart';
import 'label_prompt_screen.dart';
import 'scan_review_screen.dart';
import 'ui.dart';

/// Take or pick a photo of a nutrition label; the phone reads it (no network). Pops with the new Food.
/// The system camera opens at once. Without the camera permission, an explanation comes first.
/// A failed scan shows the shared sheet with tips and other ways to add the Food.
class ScanLabelScreen extends StatefulWidget {
  const ScanLabelScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<ScanLabelScreen> createState() => _ScanLabelScreenState();
}


class _ScanLabelScreenState extends State<ScanLabelScreen> {
  bool _busy = false;

  /// Camera permission; null until the phone answers.
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    _checkPermission();
    _recover();
  }

  Future<void> _checkPermission() async {
    final allowed = await const OptionalMethodChannel('rep_plate/screen').invokeMethod<bool>('cameraAllowed');
    // No answer (not Android): go to the camera.
    if (!mounted) return;
    setState(() => _allowed ??= allowed ?? true);
    if (_allowed == true && !_busy) _scan(ImageSource.camera);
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
    });
    try {
      final photo = await ImagePicker().pickImage(source: source);
      if (photo == null) return mounted ? Navigator.of(context).pop() : null;
      await _read(photo.path);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (e is PlatformException && e.code == 'camera_access_denied') _allowed = false;
      });
      if (_allowed != false) await _showFailure();
    }
  }

  Future<void> _read(String path) async {
    if (mounted) setState(() => _busy = true);
    final recognizer = TextRecognizer();
    try {
      final text = (await recognizer.processImage(InputImage.fromFilePath(path))).text;
      if (!mounted) return;
      final scan = parseLabelText(text);
      final nothing = scan.toPer100g().isEmpty;
      setState(() => _busy = false);
      if (nothing) return await _showFailure();
      // Retake comes back with 'retake'; the back arrow comes back with null and leaves the flow.
      final result = await pushScreen<Object>(context, ScanReviewScreen(app: widget.app, scan: scan));
      if (!mounted) return;
      if (result == 'retake') return await _scan(ImageSource.camera);
      Navigator.of(context).pop(result is Food ? result : null);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        await _showFailure();
      }
    } finally {
      await recognizer.close();
    }
  }

  /// The shared sheet over the camera screen. Closing it without a choice leaves the scan.
  Future<void> _showFailure() async {
    final choice = await showAppSheet<String>(context, (sheet) => _failureSheet(sheet));
    if (!mounted) return;
    switch (choice) {
      case 'again':
        return _scan(ImageSource.camera);
      case 'type' || 'prompt':
        await _open(choice == 'type' ? FoodFormScreen(app: widget.app) : LabelPromptScreen(app: widget.app));
        // Backed out without a Food: the sheet comes back.
        if (mounted) await _showFailure();
      default:
        Navigator.of(context).pop();
    }
  }

  /// Opens a screen that adds the Food; its result closes this screen too.
  Future<void> _open(Widget screen) async {
    final food = await pushScreen<Food>(context, screen);
    if (food != null && mounted) Navigator.of(context).pop(food);
  }

  void _typeIn() => _open(FoodFormScreen(app: widget.app));

  /// The corner marks around the label. A guide only: the system camera app takes the photo.
  Widget _frame(double width, double height, Color color) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width, maxHeight: height),
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.nightPanel, borderRadius: BorderRadius.circular(16)),
          child: Stack(fit: StackFit.expand, children: [
            for (final corner in [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight])
              Align(
                alignment: corner,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(corner == Alignment.topLeft ? 16 : 0),
                      topRight: Radius.circular(corner == Alignment.topRight ? 16 : 0),
                      bottomLeft: Radius.circular(corner == Alignment.bottomLeft ? 16 : 0),
                      bottomRight: Radius.circular(corner == Alignment.bottomRight ? 16 : 0),
                    ),
                    border: Border(
                      top: corner.y < 0 ? BorderSide(color: color, width: 4) : BorderSide.none,
                      bottom: corner.y > 0 ? BorderSide(color: color, width: 4) : BorderSide.none,
                      left: corner.x < 0 ? BorderSide(color: color, width: 4) : BorderSide.none,
                      right: corner.x > 0 ? BorderSide(color: color, width: 4) : BorderSide.none,
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );

  Widget _explanation() => ColoredBox(
        color: AppColors.card,
        child: SafeArea(
          child: Column(children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AppIconButton(icon: LucideIcons.x, tooltip: 'Close', onPressed: () => Navigator.of(context).pop()),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const AppIconChip(LucideIcons.scanText, size: 72),
                    const SizedBox(height: 22),
                    Text('Allow the camera to scan labels', style: AppText.pageTitle),
                    const SizedBox(height: 14),
                    Text("Rep & Plate reads the nutrition table from the photo on this phone. Photos aren't saved or sent anywhere.",
                        style: AppText.body.copyWith(height: 1.5, color: AppColors.inkMuted)),
                  ]),
                ),
              ),
            ),
            AppBottomBar(
              child: Column(children: [
                AppButton('Allow camera', onPressed: () {
                  setState(() => _allowed = true);
                  _scan(ImageSource.camera); // Android asks for the permission first.
                }),
                const SizedBox(height: 8),
                AppButton('Type it in instead', kind: AppButtonKind.text, onPressed: _typeIn),
              ]),
            ),
          ]),
        ),
      );

  Widget _failureSheet(BuildContext sheet) => Semantics(
        liveRegion: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(LucideIcons.triangleAlert, size: 22, color: AppColors.destructive),
            const SizedBox(width: 10),
            Expanded(child: Text("Couldn't read the label", style: AppText.barTitle)),
          ]),
          const SizedBox(height: 10),
          for (final tip in [
            'Get the whole nutrition table in the frame',
            'Move away from glare or shadows',
            'Hold still until it focuses',
          ])
            Text('•  $tip', style: AppText.bodySmall.copyWith(height: 1.6, color: AppColors.inkMuted)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: AppButton('Try again', onPressed: () => Navigator.of(sheet).pop('again'))),
            const SizedBox(width: 10),
            Expanded(child: AppButton('Type it in', kind: AppButtonKind.tint, onPressed: () => Navigator.of(sheet).pop('type'))),
          ]),
          AppButton('Use the AI Prompt instead', kind: AppButtonKind.text, onPressed: () => Navigator.of(sheet).pop('prompt')),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    if (_allowed == false) return _explanation();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightStatusIcons,
      child: ColoredBox(color: AppColors.night, child: _allowed == null ? const SizedBox.expand() : _camera()),
    );
  }

  Widget _camera() => SafeArea(
        child: Column(children: [
          SizedBox(
            height: 56,
            child: Row(children: [
              AppIconButton(
                  icon: LucideIcons.x, tooltip: 'Close camera', color: AppColors.white, onPressed: () => Navigator.of(context).pop()),
              const Expanded(
                  child: Text('Scan nutrition label',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.white))),
              const SizedBox(width: 44),
            ]),
          ),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(child: _frame(280, 380, AppColors.white)),
              const SizedBox(height: 20),
              Text(
                _busy ? 'Reading the label...' : 'Fit the nutrition table inside the frame.\nHold steady, avoid glare.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, height: 22 / 15, color: AppColors.border),
              ),
            ]),
          ),
        ]),
      );
}
