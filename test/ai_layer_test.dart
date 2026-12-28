import 'package:flutter_test/flutter_test.dart';
import 'package:mana_ai_assistant/services/ai/ai_registry.dart';
import 'package:mana_ai_assistant/services/ai/ai_service.dart';
import 'package:mana_ai_assistant/services/ai/ai_settings.dart';
import 'package:mana_ai_assistant/services/ai/ai_provider.dart';
import 'package:mana_ai_assistant/services/ai/chat_message.dart';
import 'package:mana_ai_assistant/services/ai/providers/custom_paid_provider.dart';
import 'package:mana_ai_assistant/utils/jalali.dart';

void main() {
  group('JalaliDate (منتقل‌شده از MY_Mana)', () {
    test('نوروز ۱۴۰۵', () {
      final j = JalaliDate.fromDateTime(DateTime(2026, 3, 21));
      expect((j.year, j.month, j.day), (1405, 1, 1));
    });
    test('۲۴ دسامبر ۲۰۲۶ = ۳ دی ۱۴۰۵', () {
      final j = JalaliDate.fromDateTime(DateTime(2026, 12, 24));
      expect((j.year, j.month, j.day), (1405, 10, 3));
      expect(j.monthName, 'دی');
    });
    test('سال کبیسه میلادی', () {
      final j = JalaliDate.fromDateTime(DateTime(2024, 2, 29));
      expect((j.year, j.month, j.day), (1402, 12, 10));
    });
  });

  group('AiRegistry', () {
    test('پنج ارائه‌دهنده با آفلاین در انتهای زنجیره', () {
      expect(AiRegistry.all.map((p) => p.id),
          ['gemini', 'groq', 'openrouter', 'custom_paid', 'offline']);
      expect(AiRegistry.byId('offline').requiresApiKey, isFalse);
      expect(AiRegistry.byId('ناموجود').id, 'offline');
    });
  });

  group('AiSettings.sanitizePriority', () {
    test('شناسه ناشناخته/تکراری حذف و پرووایدر گمشده اضافه می‌شود', () {
      expect(
        AiSettings.sanitizePriority(['groq', 'ناموجود', 'groq', 'gemini']),
        ['groq', 'gemini', 'openrouter', 'custom_paid', 'offline'],
      );
      expect(AiSettings.sanitizePriority(null), AiRegistry.defaultPriority);
      expect(AiSettings.sanitizePriority([]), AiRegistry.defaultPriority);
    });
  });

  group('ManaCustomPaidProvider.validateBaseUrl', () {
    test('HTTPS و localhost پذیرفته، HTTP عمومی رد می‌شود', () {
      expect(
          ManaCustomPaidProvider.validateBaseUrl(
                  'https://api.example.com/v1/chat/completions')
              .host,
          'api.example.com');
      expect(
          ManaCustomPaidProvider.validateBaseUrl('http://localhost:11434/v1')
              .host,
          'localhost');
      expect(ManaCustomPaidProvider.validateBaseUrl('').scheme, 'https');
      expect(
          () => ManaCustomPaidProvider.validateBaseUrl(
              'http://api.example.com/v1'),
          throwsA(isA<AiProviderException>()));
      expect(() => ManaCustomPaidProvider.validateBaseUrl('not a url'),
          throwsA(isA<AiProviderException>()));
      expect(
          () => ManaCustomPaidProvider.validateBaseUrl(
              'https://user:pass@api.example.com/v1'),
          throwsA(isA<AiProviderException>()));
    });
  });

  group('AiService fallback', () {
    test('بدون هیچ کلیدی، پاسخ آفلاین برمی‌گردد', () async {
      final settings = AiSettings();
      final result =
          await AiService(settings).chat([AiChatMessage.user('سلام')]);
      expect(result.usedProviderId, 'offline');
      expect(result.text.trim(), isNotEmpty);
    });
  });
}
