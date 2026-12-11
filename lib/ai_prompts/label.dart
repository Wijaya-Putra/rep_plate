import 'dart:convert';

import '../nutrition/nutrients.dart';

const labelSchema = 'repplate.label.v1';

/// The fixed AI Prompt the user pastes, with a photo of a nutrition label, into their own AI chat.
final labelPrompt = '''
Read the nutrition label in the photo. Reply with ONE JSON block and nothing else.
Use exactly this format:
{
  "schema": "$labelSchema",
  "name": "<product name as printed>",
  "serving_size_g": <grams per serving, a number>,
  "per_serving": {
${[for (final n in Nutrient.values) '    "${n.column}": <number or null>'].join(',\n')}
  }
}
Rules:
- Values are per serving, in the units of the key (kcal, g, mg, µg).
- If the label does not print a value, write null. Never write 0 for a missing value.
- Do not add other keys.''';

/// A checked label reply, already converted to per 100 g.
typedef LabelFood = ({String name, Nutrients per100g});

/// Either [food] or a non-empty [errors] list that names each bad field.
class LabelParse {
  const LabelParse.ok(LabelFood this.food) : errors = const [];
  const LabelParse.failed(this.errors) : food = null;
  final LabelFood? food;
  final List<String> errors;
}

/// Checks a pasted AI reply against `repplate.label.v1`. Never saves anything.
LabelParse parseLabelReply(String reply) {
  final text = reply.trim().replaceAll(RegExp(r'^```(?:json)?\s*|\s*```$'), '');
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return const LabelParse.failed(['reply: not valid JSON']);
  }
  if (decoded is! Map<String, dynamic>) return const LabelParse.failed(['reply: not a JSON object']);
  final json = decoded;

  final errors = <String>[];
  const top = {'schema', 'name', 'serving_size_g', 'per_serving'};
  for (final k in json.keys.where((k) => !top.contains(k))) {
    errors.add('$k: unknown key');
  }
  for (final k in top.where((k) => !json.containsKey(k))) {
    errors.add('$k: missing');
  }
  if (json.containsKey('schema') && json['schema'] != labelSchema) {
    errors.add('schema: must be exactly "$labelSchema"');
  }
  final name = json['name'];
  if (json.containsKey('name') && (name is! String || name.trim().isEmpty)) {
    errors.add('name: must be a non-empty text');
  }
  final size = json['serving_size_g'];
  if (json.containsKey('serving_size_g') && (size is! num || size <= 0)) {
    errors.add('serving_size_g: must be a number above 0');
  }

  final perServing = json['per_serving'];
  final values = <Nutrient, double>{};
  if (json.containsKey('per_serving')) {
    if (perServing is! Map<String, dynamic>) {
      errors.add('per_serving: must be an object');
    } else {
      final byColumn = {for (final n in Nutrient.values) n.column: n};
      for (final k in perServing.keys.where((k) => !byColumn.containsKey(k))) {
        errors.add('per_serving.$k: unknown key');
      }
      for (final MapEntry(key: column, value: n) in byColumn.entries) {
        if (!perServing.containsKey(column)) {
          if (n.core) errors.add('per_serving.$column: missing (use null if not printed)');
          continue;
        }
        final v = perServing[column];
        if (v == null) continue; // null is N/A
        if (v is! num || v < 0) {
          errors.add('per_serving.$column: must be a number of 0 or more, or null');
        } else if (size is num && size > 0) {
          values[n] = v * 100 / size;
        }
      }
    }
  }
  if (errors.isNotEmpty) return LabelParse.failed(errors);
  return LabelParse.ok((name: (name as String).trim(), per100g: values));
}
