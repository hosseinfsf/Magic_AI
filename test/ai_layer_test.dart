import 'package:flutter_test/flutter_test.dart';
import 'package:mana_ai_assistant/services/ai/ai_registry.dart';
import 'package:mana_ai_assistant/services/ai/ai_service.dart';
import 'package:mana_ai_assistant/services/ai/ai_settings.dart';
import 'package:mana_ai_assistant/services/ai/chat_message.dart';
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
