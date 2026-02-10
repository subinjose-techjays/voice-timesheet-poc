import 'package:flutter_test/flutter_test.dart';
import 'package:cal_prop/services/openai_service.dart';

void main() {
  late OpenAIService openAIService;

  setUp(() {
    openAIService = OpenAIService();
  });

  group('OpenAIService', () {
    group('Fallback Parser (offline)', () {
      test('parseTranscription extracts hours correctly', () async {
        final result = await openAIService.parseTranscription(
          'replaced the faucet took about 2 hours',
        );

        expect(result.hours, 2.0);
      });

      test('parseTranscription extracts hours with word numbers', () async {
        final result = await openAIService.parseTranscription(
          'fixed the door took two hours',
        );

        expect(result.hours, 2.0);
      });

      test('parseTranscription removes filler words', () async {
        final result = await openAIService.parseTranscription(
          'uh replaced the um garbage disposal like it was broken',
        );

        expect(result.workDescription.contains('uh'), false);
        expect(result.workDescription.contains('um'), false);
      });

      test('parseTranscription extracts materials with vendor and cost', () async {
        final result = await openAIService.parseTranscription(
          'bought a new faucet at Home Depot for 45 dollars',
        );

        expect(result.materials.length, 1);
        expect(result.materials[0].cost, 45.0);
        expect(result.materials[0].vendor, 'Home Depot');
      });

      test('parseTranscription returns null hours when not mentioned', () async {
        final result = await openAIService.parseTranscription(
          'replaced the garbage disposal and cleaned the drain',
        );

        expect(result.hours, isNull);
      });

      test('parseTranscription returns empty materials when none mentioned', () async {
        final result = await openAIService.parseTranscription(
          'replaced the garbage disposal took 2 hours',
        );

        expect(result.materials, isEmpty);
      });

      test('parseTranscription expands abbreviations', () async {
        final result = await openAIService.parseTranscription(
          'replaced the gd and fixed the ac unit',
        );

        expect(
          result.workDescription.toLowerCase().contains('garbage disposal'),
          true,
        );
        expect(
          result.workDescription.toLowerCase().contains('air conditioning'),
          true,
        );
      });

      test('parseTranscription handles decimal hours', () async {
        final result = await openAIService.parseTranscription(
          'fixed the leak took 1.5 hours',
        );

        expect(result.hours, 1.5);
      });
    });

    group('API Configuration', () {
      test('isConfigured returns true with API key', () {
        expect(openAIService.isConfigured, true);
      });

      test('apiKey returns key', () {
        expect(openAIService.apiKey.isNotEmpty, true);
      });
    });

    group('Empty receipts list', () {
      test('parseTranscription returns empty receipts', () async {
        final result = await openAIService.parseTranscription(
          'replaced the garbage disposal took 2 hours',
        );

        expect(result.receipts, isEmpty);
      });
    });
  });
}
