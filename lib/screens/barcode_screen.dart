import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'food_form_screen.dart';
import 'scan_label_screen.dart';
import 'sheets.dart';
import '../design.dart';
import 'ui.dart';

/// Scans a barcode and pops with the Food. If the product is unknown, offers a label scan or manual entry.
class BarcodeScreen extends StatefulWidget {
  const BarcodeScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<BarcodeScreen> createState() => _BarcodeScreenState();
}

class _BarcodeScreenState extends State<BarcodeScreen> {
  bool _busy = false;

  Future<void> _onCode(String code) async {
    if (_busy) return;
    _busy = true;
    Food? food;
    var failed = false;
    try {
      food = await widget.app.barcodes.scan(code);
    } on LookupFailed {
      failed = true;
    }
    if (food == null && mounted) {
      final label = await showActionSheet<bool>(context,
          icon: (LucideIcons.scanBarcode, AppColors.primaryTint, AppColors.primary),
          title: failed ? 'Lookup failed' : 'Product not found',
          body: '${failed ? 'Open Food Facts could not be reached. Scan again later, or add' : 'Add'} '
              'it from a label scan, or enter the values by hand.',
          actions: const [
            (true, 'Scan label', AppButtonKind.primary),
            (false, 'Enter by hand', AppButtonKind.outline),
          ]);
      if (label != null && mounted) {
        food = await pushScreen<Food>(
            context, label ? ScanLabelScreen(app: widget.app) : FoodFormScreen(app: widget.app));
        if (food != null) await widget.app.barcodes.attach(food, code);
      }
    }
    if (!mounted) return;
    if (food != null) {
      Navigator.of(context).pop(food);
    } else {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Scan barcode',
        body: MobileScanner(
          onDetect: (capture) {
            final code = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
            if (code != null) _onCode(code);
          },
        ),
      );
}
