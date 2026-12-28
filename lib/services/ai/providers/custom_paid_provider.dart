import 'dart:convert';
import 'package:http/http.dart' as http;
import '../ai_provider.dart';
import '../chat_message.dart';

/// پرووایدر «سفارشی / پولی» — اینجا محلیه که نسخه‌ی پولی مانا وصل میشه.
/// هر endpoint سازگار با فرمت OpenAI chat/completions (که اکثر سرویس‌های
/// پولی هم همینو پشتیبانی می‌کنن، مثل OpenAI خودش یا یک بک‌اند اختصاصی)
/// از همینجا با وارد کردن baseUrl + کلید + اسم مدل قابل استفاده‌ست.
class ManaCustomPaidProvider implements ManaAiProvider {
  @override
  String get id => 'custom_paid';
  @override
  String get label => 'مانا پرو / سفارشی (پولی)';
  @override
  bool get isFree => false;
  @override
  bool get requiresApiKey => true;
  @override
  String get description =>
      'برای نسخه‌ی پولی مانا: آدرس API، کلید و اسم مدل رو اینجا وارد کن (سازگار با فرمت OpenAI).';
  @override
  String get apiKeyUrl => 'https://platform.openai.com/api-keys';
  @override
  String get defaultModel => 'gpt-4o-mini';

  static const defaultBaseUrl = 'https://api.openai.com/v1/chat/completions';

  /// اعتبارسنجی آدرس سرویس سفارشی قبل از ارسال کلید API.
  /// کلید نباید روی HTTP ساده (متن باز) فرستاده شود؛ فقط HTTPS مجاز است،
  /// به‌جز localhost برای توسعه‌ی محلی.
  static Uri validateBaseUrl(String? baseUrl) {
    final raw = (baseUrl == null || baseUrl.trim().isEmpty)
        ? defaultBaseUrl
        : baseUrl.trim();
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.host.isEmpty) {
      throw AiProviderException('آدرس سرویس سفارشی معتبر نیست.');
    }
    final isLocalhost =
        uri.host == 'localhost' || uri.host == '127.0.0.1' || uri.host == '::1';
    if (uri.scheme != 'https' && !(uri.scheme == 'http' && isLocalhost)) {
      throw AiProviderException(
          'آدرس سرویس سفارشی باید HTTPS باشد تا کلید API روی شبکه‌ی باز فرستاده نشود.');
    }
    if (uri.userInfo.isNotEmpty) {
      throw AiProviderException('آدرس سرویس سفارشی نباید نام کاربری/رمز داشته باشد.');
    }
    return uri;
  }

  @override
  Future<String> send({
    required List<AiChatMessage> messages,
    required String apiKey,
    String? model,
    String? baseUrl,
  }) async {
    final uri = validateBaseUrl(baseUrl);
    final res = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
          },
          body: jsonEncode({
            'model': model ?? defaultModel,
            'messages': messages.map((m) => {'role': m.role, 'content': m.content}).toList(),
          }),
        )
        .timeout(const Duration(seconds: 40));

    if (res.statusCode != 200) {
      throw AiProviderException('سرویس پولی خطا داد (${res.statusCode}).');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes));
    try {
      return data['choices'][0]['message']['content'] as String;
    } catch (_) {
      throw AiProviderException('پاسخ سرویس پولی قابل‌خوندن نبود.');
    }
  }
}
