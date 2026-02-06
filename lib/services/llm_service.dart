import '../models/parsed_timesheet.dart';

class LlmService {
  static const String _promptTemplate = '''
You are a property maintenance assistant. Parse this technician's
spoken job description into structured fields.

Extract:
1. work_description: What was done (clean, professional sentences)
2. hours: Time spent (number only, e.g., 2 or 1.5)
3. materials: List of parts/materials with costs if mentioned

Rules:
- Remove filler words (uh, um, like, you know)
- Expand common abbreviations:
  - GD = garbage disposal
  - P-trap = P-trap (keep as-is, it's correct)
  - WH = water heater
  - AC = air conditioning
  - GFCI = GFCI outlet
- Structure description into clear, professional sentences
- If hours not mentioned, return null
- If no materials mentioned, return empty array
- If cost not mentioned for a material, return null for cost

Return JSON only, no explanation:
{
  "work_description": "string",
  "hours": number or null,
  "materials": [
    {"item": "string", "cost": number or null, "vendor": "string or null"}
  ]
}

Transcription:
"{raw_text}"
''';

  String getPrompt(String transcription) {
    return _promptTemplate.replaceAll('{raw_text}', transcription);
  }

  Future<ParsedTimesheet> parseTranscription(String transcription) async {
    // In production, this would call an LLM API (e.g., Claude, OpenAI)
    // For POC, we'll use a simple rule-based parser as a demonstration
    return _simpleParser(transcription);
  }

  ParsedTimesheet _simpleParser(String text) {
    // Remove filler words
    String cleaned = text.toLowerCase();
    final fillerWords = [
      'uh',
      'um',
      'like',
      'you know',
      'basically',
      'actually',
    ];
    for (final filler in fillerWords) {
      cleaned = cleaned.replaceAll(RegExp('\\b$filler\\b'), '');
    }
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

    // Extract hours
    double? hours;
    final hoursPatterns = [
      RegExp(r'(\d+(?:\.\d+)?)\s*hours?'),
      RegExp(r'about\s+(\d+(?:\.\d+)?)\s*hours?'),
      RegExp(r'took\s+(?:about\s+)?(\d+(?:\.\d+)?)\s*hours?'),
      RegExp(r'took\s+(?:about\s+)?(\w+)\s*hours?'),
    ];

    for (final pattern in hoursPatterns) {
      final match = pattern.firstMatch(cleaned);
      if (match != null) {
        final hourStr = match.group(1)!;
        hours = _parseNumber(hourStr);
        if (hours != null) break;
      }
    }

    // Extract materials with costs
    final materials = <Map<String, dynamic>>[];
    final materialPatterns = [
      RegExp(
        r'bought\s+(?:a\s+)?(?:new\s+)?(.+?)\s+at\s+(.+?)\s+for\s+(\d+)\s*dollars?',
        caseSensitive: false,
      ),
      RegExp(
        r'bought\s+(?:a\s+)?(?:new\s+)?(.+?)\s+for\s+(\d+)\s*dollars?',
        caseSensitive: false,
      ),
      RegExp(
        r'purchased\s+(?:a\s+)?(?:new\s+)?(.+?)\s+at\s+(.+?)\s+for\s+(\d+)\s*dollars?',
        caseSensitive: false,
      ),
    ];

    for (final pattern in materialPatterns) {
      final matches = pattern.allMatches(cleaned);
      for (final match in matches) {
        if (match.groupCount >= 3) {
          materials.add({
            'item': _capitalizeWords(match.group(1)!.trim()),
            'vendor': _capitalizeWords(match.group(2)!.trim()),
            'cost': double.tryParse(match.group(3)!),
          });
        } else if (match.groupCount >= 2) {
          materials.add({
            'item': _capitalizeWords(match.group(1)!.trim()),
            'cost': double.tryParse(match.group(2)!),
            'vendor': null,
          });
        }
      }
      if (materials.isNotEmpty) break;
    }

    // Clean up and capitalize description
    String description = cleaned;
    // Remove extracted material phrases
    for (final pattern in materialPatterns) {
      description = description.replaceAll(pattern, '');
    }
    // Remove hour phrases
    for (final pattern in hoursPatterns) {
      description = description.replaceAll(pattern, '');
    }
    // Clean up common phrases
    description = description
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^\s*,\s*'), '')
        .replaceAll(RegExp(r'\s*,\s*$'), '')
        .trim();

    // Expand abbreviations and capitalize
    description = _expandAbbreviations(description);
    description = _formatAsSentences(description);

    return ParsedTimesheet.fromJson({
      'work_description': description.isEmpty ? text : description,
      'hours': hours,
      'materials': materials,
    });
  }

  double? _parseNumber(String str) {
    final directParse = double.tryParse(str);
    if (directParse != null) return directParse;

    // Handle word numbers
    const wordNumbers = {
      'one': 1.0,
      'two': 2.0,
      'three': 3.0,
      'four': 4.0,
      'five': 5.0,
      'six': 6.0,
      'seven': 7.0,
      'eight': 8.0,
      'nine': 9.0,
      'ten': 10.0,
      'half': 0.5,
    };
    return wordNumbers[str.toLowerCase()];
  }

  String _expandAbbreviations(String text) {
    final abbreviations = {
      'gd': 'garbage disposal',
      'wh': 'water heater',
      'ac': 'air conditioning',
      'gfci': 'GFCI outlet',
    };

    String result = text;
    abbreviations.forEach((abbr, expanded) {
      result = result.replaceAll(
        RegExp('\\b$abbr\\b', caseSensitive: false),
        expanded,
      );
    });
    return result;
  }

  String _capitalizeWords(String text) {
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1);
        })
        .join(' ');
  }

  String _formatAsSentences(String text) {
    if (text.isEmpty) return text;

    // Split by common separators and rejoin as sentences
    final parts = text
        .split(RegExp(r'[,;]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return parts
        .map((part) {
          if (part.isEmpty) return part;
          // Capitalize first letter
          String sentence = part[0].toUpperCase() + part.substring(1);
          // Add period if not ending with punctuation
          if (!sentence.endsWith('.') &&
              !sentence.endsWith('!') &&
              !sentence.endsWith('?')) {
            sentence += '.';
          }
          return sentence;
        })
        .join(' ');
  }
}
