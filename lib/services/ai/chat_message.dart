/// یک پیام ساده در مکالمه — برای همه‌ی پرووایدرهای AI مشترکه
class AiChatMessage {
  final String role; // 'system' | 'user' | 'assistant'
  final String content;
  const AiChatMessage({required this.role, required this.content});

  factory AiChatMessage.system(String content) => AiChatMessage(role: 'system', content: content);
  factory AiChatMessage.user(String content) => AiChatMessage(role: 'user', content: content);
  factory AiChatMessage.assistant(String content) => AiChatMessage(role: 'assistant', content: content);
}
