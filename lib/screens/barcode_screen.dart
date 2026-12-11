import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app_layer.dart';
import 'food_form_screen.dart';
import 'label_prompt_screen.dart';

/// Scans a barcode and pops with the Food. If the product is unknown, offers the label-photo AI Prompt or manual entry.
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
      final label = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(failed ? 'Lookup failed' : 'Product not found'),
          content: Text('${failed ? 'Open Food Facts could not be reached. Scan again later, or add' : 'Add'} '
              'it from a label photo with an AI Prompt, or enter the values by hand.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Enter by hand')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Label photo')),
          ],
        ),
      );
      if (label != null && mounted) {
        food = await Navigator.of(context).push<Food>(MaterialPageRoute(
            builder: (_) => label ? LabelPromptScreen(app: widget.app) : FoodFormScreen(app: widget.app)));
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Scan barcode')),
        body: MobileScanner(
          onDetect: (capture) {
            final code = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
            if (code != null) _onCode(code);
          },
        ),
      );
}
