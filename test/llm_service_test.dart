import 'package:flutter_test/flutter_test.dart';
import 'package:cal_prop/services/llm_service.dart';

void main() {
  late LlmService llmService;

  setUp(() {
    llmService = LlmService();
  });

  group('LlmService', () {
    test('parseTranscription extracts hours correctly', () async {
      final result = await llmService.parseTranscription(
        'replaced the faucet took about 2 hours',
      );

      expect(result.hours, 2.0);
    });

    test('parseTranscription extracts hours with word numbers', () async {
      final result = await llmService.parseTranscription(
        'fixed the door took two hours',
      );

      expect(result.hours, 2.0);
    });

    test('parseTranscription removes filler words', () async {
      final result = await llmService.parseTranscription(
        'uh replaced the um garbage disposal like it was broken',
      );

      expect(result.workDescription.contains('uh'), false);
      expect(result.workDescription.contains('um'), false);
    });

    test(
      'parseTranscription extracts materials with vendor and cost',
      () async {
        final result = await llmService.parseTranscription(
          'bought a new faucet at Home Depot for 45 dollars',
        );

        expect(result.materials.length, 1);
        expect(result.materials[0].cost, 45.0);
        expect(result.materials[0].vendor, 'Home Depot');
      },
    );

    test('parseTranscription returns null hours when not mentioned', () async {
      final result = await llmService.parseTranscription(
        'replaced the garbage disposal and cleaned the drain',
      );

      expect(result.hours, isNull);
    });

    test(
      'parseTranscription returns empty materials when none mentioned',
      () async {
        final result = await llmService.parseTranscription(
          'replaced the garbage disposal took 2 hours',
        );

        expect(result.materials, isEmpty);
      },
    );

    test('getPrompt includes transcription', () {
      final prompt = llmService.getPrompt('test transcription');

      expect(prompt.contains('test transcription'), true);
      expect(prompt.contains('work_description'), true);
      expect(prompt.contains('hours'), true);
      expect(prompt.contains('materials'), true);
    });
  });
}
