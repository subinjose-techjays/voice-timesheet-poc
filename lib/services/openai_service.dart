import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/parsed_timesheet.dart';
import '../models/material_item.dart';

class OpenAIService {
  static const String _baseUrl = 'https://api.openai.com/v1';
  static const String _apiKey = 'paste your api key here';

  static const String _parsePrompt = '''
You are a property maintenance assistant. Parse this technician's
spoken job description into structured JSON.

Extract:
1. work_description: What was done (professional sentences)
2. hours: Time spent (number, e.g., 2 or 1.5)
3. materials: List with item name, cost, vendor

Rules:
- Remove filler words (uh, um, like)
- Expand abbreviations (GD=garbage disposal, WH=water heater, AC=air conditioning, GFCI=GFCI outlet)
- If hours not mentioned, return null
- If no materials, return empty array
- For materials: if cost not mentioned, use null; if vendor not mentioned, use null

Return JSON only, no explanation:
{
  "work_description": "string",
  "hours": number or null,
  "materials": [
    {"item": "string", "cost": number or null, "vendor": "string or null"}
  ]
}

Transcription:
''';

  String get apiKey => _apiKey;

  bool get isConfigured => _apiKey.isNotEmpty;

  /// Transcribe audio file using OpenAI Whisper API
  Future<String> transcribeAudio(String filePath) async {
    if (!isConfigured) {
      throw Exception('OpenAI API not configured');
    }

    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Audio file not found');
      }

      // Create multipart request for Whisper API
      final uri = Uri.parse('$_baseUrl/audio/transcriptions');
      final request = http.MultipartRequest('POST', uri);
      
      request.headers['Authorization'] = 'Bearer $_apiKey';
      request.fields['model'] = 'whisper-1';
      request.fields['language'] = 'en'; // Force English transcription
      
      // Add audio file
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      debugPrint('OpenAI: Sending audio to Whisper API...');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        debugPrint('OpenAI API error: ${response.statusCode} - ${response.body}');
        throw Exception('OpenAI API error: ${response.statusCode}');
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final transcription = data['text'] as String?;
      
      if (transcription == null || transcription.isEmpty) {
        throw Exception('Empty transcription from OpenAI');
      }

      debugPrint('OpenAI: Transcription completed');
      return transcription.trim();
    } catch (e) {
      debugPrint('Error transcribing audio: $e');
      rethrow;
    }
  }

  /// Parse transcription using GPT-3.5 Turbo
  Future<ParsedTimesheet> parseTranscription(String transcription) async {
    if (!isConfigured) {
      return _fallbackParser(transcription);
    }

    try {
      final response = await _callGPT('$_parsePrompt"$transcription"');
      final jsonStr = _extractJson(response);
      final parsed = json.decode(jsonStr) as Map<String, dynamic>;
      return ParsedTimesheet.fromJson(parsed);
    } catch (e) {
      debugPrint('Error parsing with GPT, using fallback: $e');
      // Fallback to local parser if API fails
      return _fallbackParser(transcription);
    }
  }

  /// Call GPT-3.5 Turbo API
  Future<String> _callGPT(String prompt) async {
    final url = Uri.parse('$_baseUrl/chat/completions');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'model': 'gpt-3.5-turbo',
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
        'temperature': 0.1,
        'max_tokens': 1024,
      }),
    );

    if (response.statusCode != 200) {
      debugPrint('GPT API error: ${response.statusCode} - ${response.body}');
      throw Exception('GPT API error: ${response.statusCode}');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List?;
    if (choices == null || choices.isEmpty) {
      throw Exception('No response from GPT');
    }

    final message = choices[0]['message'] as Map<String, dynamic>?;
    final content = message?['content'] as String?;
    
    if (content == null || content.isEmpty) {
      throw Exception('Empty response from GPT');
    }

    return content;
  }

  /// Extract JSON from GPT response
  String _extractJson(String response) {
    // Try to extract JSON from the response
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(response);
    if (jsonMatch != null) {
      return jsonMatch.group(0)!;
    }
    throw Exception('No JSON found in response');
  }

  /// Fallback parser for offline or API failure scenarios
  ParsedTimesheet _fallbackParser(String text) {
    // Remove filler words
    String cleaned = text.toLowerCase();
    final fillerWords = ['uh', 'um', 'like', 'you know', 'basically', 'actually'];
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
    final materials = <MaterialItem>[];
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
          materials.add(MaterialItem(
            item: _capitalizeWords(match.group(1)!.trim()),
            vendor: _capitalizeWords(match.group(2)!.trim()),
            cost: double.tryParse(match.group(3)!),
          ));
        } else if (match.groupCount >= 2) {
          materials.add(MaterialItem(
            item: _capitalizeWords(match.group(1)!.trim()),
            cost: double.tryParse(match.group(2)!),
          ));
        }
      }
      if (materials.isNotEmpty) break;
    }

    // Clean up and format description
    String description = cleaned;
    for (final pattern in materialPatterns) {
      description = description.replaceAll(pattern, '');
    }
    for (final pattern in hoursPatterns) {
      description = description.replaceAll(pattern, '');
    }
    description = description
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^\s*,\s*'), '')
        .replaceAll(RegExp(r'\s*,\s*$'), '')
        .trim();

    description = _expandAbbreviations(description);
    description = _formatAsSentences(description);

    return ParsedTimesheet(
      workDescription: description.isEmpty ? text : description,
      hours: hours,
      materials: materials,
    );
  }

  /// Parse number from string or word
  double? _parseNumber(String str) {
    final directParse = double.tryParse(str);
    if (directParse != null) return directParse;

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

  /// Expand common abbreviations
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

  /// Capitalize words in a string
  String _capitalizeWords(String text) {
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1);
        })
        .join(' ');
  }

  /// Format text as proper sentences
  String _formatAsSentences(String text) {
    if (text.isEmpty) return text;

    final parts = text
        .split(RegExp(r'[,;]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return parts.map((part) {
      if (part.isEmpty) return part;
      String sentence = part[0].toUpperCase() + part.substring(1);
      if (!sentence.endsWith('.') &&
          !sentence.endsWith('!') &&
          !sentence.endsWith('?')) {
        sentence += '.';
      }
      return sentence;
    }).join(' ');
  }

  /// Parse receipt image using GPT-4 Vision
  Future<ReceiptParseResult> parseReceiptImage(String imagePath) async {
    if (!isConfigured) {
      throw Exception('OpenAI API not configured');
    }

    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        throw Exception('Image file not found');
      }

      // Read and encode image as base64
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Determine image type
      final extension = imagePath.split('.').last.toLowerCase();
      final mimeType = extension == 'png' ? 'image/png' : 'image/jpeg';

      final url = Uri.parse('$_baseUrl/chat/completions');

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text': '''Analyze this receipt image and extract the following information as JSON:

{
  "vendor": "Store name",
  "address": "Store address if visible",
  "date": "Date on receipt if visible (format: YYYY-MM-DD)",
  "receipt_number": "Receipt/transaction number if visible",
  "items": [
    {"name": "Item name", "quantity": 1, "price": 0.00}
  ],
  "subtotal": 0.00,
  "tax": 0.00,
  "total": 0.00
}

Rules:
- Extract all line items with their prices
- If quantity is not shown, assume 1
- Return only valid JSON, no explanation
- If something is not visible, use null'''
                },
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:$mimeType;base64,$base64Image',
                    'detail': 'high'
                  }
                }
              ]
            }
          ],
          'max_tokens': 2048,
        }),
      );

      if (response.statusCode != 200) {
        debugPrint('GPT Vision API error: ${response.statusCode} - ${response.body}');
        throw Exception('GPT Vision API error: ${response.statusCode}');
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final choices = data['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        throw Exception('No response from GPT Vision');
      }

      final message = choices[0]['message'] as Map<String, dynamic>?;
      final content = message?['content'] as String?;

      if (content == null || content.isEmpty) {
        throw Exception('Empty response from GPT Vision');
      }

      // Extract JSON from response
      final jsonStr = _extractJson(content);
      final parsed = json.decode(jsonStr) as Map<String, dynamic>;

      return ReceiptParseResult.fromJson(parsed);
    } catch (e) {
      debugPrint('Error parsing receipt: $e');
      rethrow;
    }
  }
}

/// Result of parsing a receipt image
class ReceiptParseResult {
  final String? vendor;
  final String? address;
  final String? date;
  final String? receiptNumber;
  final List<ReceiptLineItem> items;
  final double? subtotal;
  final double? tax;
  final double? total;

  ReceiptParseResult({
    this.vendor,
    this.address,
    this.date,
    this.receiptNumber,
    this.items = const [],
    this.subtotal,
    this.tax,
    this.total,
  });

  factory ReceiptParseResult.fromJson(Map<String, dynamic> json) {
    return ReceiptParseResult(
      vendor: json['vendor'] as String?,
      address: json['address'] as String?,
      date: json['date'] as String?,
      receiptNumber: json['receipt_number'] as String?,
      items: (json['items'] as List?)
              ?.map((item) => ReceiptLineItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      tax: (json['tax'] as num?)?.toDouble(),
      total: (json['total'] as num?)?.toDouble(),
    );
  }
}

class ReceiptLineItem {
  final String name;
  final int quantity;
  final double price;

  ReceiptLineItem({
    required this.name,
    this.quantity = 1,
    required this.price,
  });

  factory ReceiptLineItem.fromJson(Map<String, dynamic> json) {
    return ReceiptLineItem(
      name: json['name'] as String? ?? 'Unknown Item',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
