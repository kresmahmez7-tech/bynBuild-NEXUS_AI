import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const _blue = Color(0xFF36B9FF);
const _purple = Color(0xFF9B72FF);
const _bg = Color(0xFF070A12);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(NexusApp(prefs: prefs));
}

class NexusApp extends StatefulWidget {
  const NexusApp({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<NexusApp> createState() => _NexusAppState();
}

class _NexusAppState extends State<NexusApp> {
  int themeIndex = 0;
  bool sound = true;
  @override
  void initState() {
    super.initState();
    themeIndex = widget.prefs.getInt('theme') ?? 0;
    sound = widget.prefs.getBool('sound') ?? true;
  }

  Color get accent => [ _blue, _purple, const Color(0xFF36D6B0), const Color(0xFFFFB454) ][themeIndex.clamp(0, 3).toInt()];

  void feedback() {
    HapticFeedback.selectionClick();
    if (sound) SystemSound.play(SystemSoundType.click);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXUS AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _bg,
        colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: WelcomePage(
        prefs: widget.prefs,
        accent: accent,
        sound: sound,
        onFeedback: feedback,
        onTheme: (v) async { setState(() => themeIndex = v); await widget.prefs.setInt('theme', v); },
        onSound: (v) async { setState(() => sound = v); await widget.prefs.setBool('sound', v); },
      ),
    );
  }
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, required this.prefs, required this.accent, required this.sound, required this.onFeedback, required this.onTheme, required this.onSound});
  final SharedPreferences prefs;
  final Color accent;
  final bool sound;
  final VoidCallback onFeedback;
  final ValueChanged<int> onTheme;
  final ValueChanged<bool> onSound;
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool entered = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(-.7, -.8), radius: 1.3, colors: [Color(0xFF17254B), _bg, _bg])),
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: entered
                ? HomePage(prefs: widget.prefs, accent: widget.accent, onFeedback: widget.onFeedback, onTheme: widget.onTheme, sound: widget.sound, onSound: widget.onSound, key: const ValueKey('home'))
                : _welcome(),
          ),
        ),
      ),
    );
  }

  Widget _welcome() => Center(
    key: const ValueKey('welcome'),
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 112, height: 112, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: widget.accent.withOpacity(.8), width: 1.5), boxShadow: [BoxShadow(color: widget.accent.withOpacity(.25), blurRadius: 38)]), child: Icon(Icons.auto_awesome, size: 55, color: widget.accent)),
        const SizedBox(height: 30),
        const Text('N E X U S', style: TextStyle(fontSize: 31, fontWeight: FontWeight.w800, letterSpacing: 5)),
        Text('ARTIFICIAL INTELLIGENCE', style: TextStyle(color: widget.accent, letterSpacing: 3, fontSize: 10)),
        const SizedBox(height: 18),
        const Text('مرحباً بك في المستقبل', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Text('مساحة ذكية لأفكارك وإبداعك', style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 42),
        SizedBox(width: double.infinity, height: 54, child: FilledButton.icon(onPressed: () { widget.onFeedback(); setState(() => entered = true); }, icon: const Icon(Icons.arrow_forward), label: const Text('ابدأ الرحلة', style: TextStyle(fontWeight: FontWeight.bold)))),
        const SizedBox(height: 24),
        const Text('DESIGNED BEYOND THE FUTURE', style: TextStyle(color: Colors.white30, fontSize: 9, letterSpacing: 2)),
      ]),
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.prefs, required this.accent, required this.onFeedback, required this.onTheme, required this.sound, required this.onSound});
  final SharedPreferences prefs;
  final Color accent;
  final VoidCallback onFeedback;
  final ValueChanged<int> onTheme;
  final bool sound;
  final ValueChanged<bool> onSound;

  @override
  Widget build(BuildContext context) {
    final tools = [
      ('محادثة ذكية', 'اسأل واستكشف الأفكار', Icons.forum_outlined, 'chat'),
      ('الكتابة الإبداعية', 'اكتب نصوصًا وأفكارًا', Icons.edit_note, 'اكتب'),
      ('التلخيص', 'اختصر النصوص الطويلة', Icons.summarize_outlined, 'لخّص'),
      ('الترجمة', 'ترجم بين اللغات', Icons.translate, 'ترجم'),
      ('مساعد البرمجة', 'افهم الأكواد وحسّنها', Icons.code, 'برمج'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('NEXUS AI', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
        actions: [IconButton(onPressed: () { onFeedback(); Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsPage(prefs: prefs, accent: accent, onTheme: onTheme, sound: sound, onSound: onSound))); }, icon: const Icon(Icons.tune_rounded))],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: LinearGradient(colors: [accent.withOpacity(.25), const Color(0xFF17132C)]), border: Border.all(color: accent.withOpacity(.35))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('مرحباً بك مجدداً 👋', style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('عقلك يفكر… وNEXUS يساعدك.', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('ابدأ محادثة أو اختر أداة ذكية من الأسفل.', style: TextStyle(color: Colors.white60)),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: () { onFeedback(); _openChat(context, ''); }, icon: const Icon(Icons.bolt), label: const Text('ابدأ محادثة')),
        ])),
        const SizedBox(height: 25),
        const Text('مساحة أدواتك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...tools.map((t) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(color: const Color(0xFF101625), borderRadius: BorderRadius.circular(17), child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: () { onFeedback(); _openChat(context, t.$4 == 'chat' ? '' : 'أريد مساعدتك في ${t.$1}. '); },
            child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(color: accent.withOpacity(.13), borderRadius: BorderRadius.circular(14)), child: Icon(t.$3, color: accent)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.$1, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(t.$2, style: const TextStyle(color: Colors.white54, fontSize: 12))])),
              const Icon(Icons.arrow_forward_ios, size: 15, color: Colors.white38),
            ])),
          )),
        )),
        const SizedBox(height: 14),
        TextButton.icon(onPressed: () { onFeedback(); Navigator.push(context, MaterialPageRoute(builder: (_) => AboutPage(accent: accent))); }, icon: const Icon(Icons.info_outline), label: const Text('عن NEXUS AI والتراخيص')),
        const SizedBox(height: 18),
        const Center(child: Text('SPECIAL THANKS TO', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2))),
        const SizedBox(height: 7),
        Center(child: Text('𝑲𝑨𝑹𝑰𝑴 𝑨𝑯𝑴𝑬𝑫', style: TextStyle(color: accent, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1))),
        const Center(child: Text('FOUNDER & DEVELOPER', style: TextStyle(color: Colors.white30, fontSize: 9, letterSpacing: 2))),
      ]),
    );
  }

  void _openChat(BuildContext context, String initial) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(prefs: prefs, accent: accent, initial: initial)));
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.prefs, required this.accent, this.initial = ''});
  final SharedPreferences prefs;
  final Color accent;
  final String initial;
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();
  final scroll = ScrollController();
  final messages = <Map<String, String>>[];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    controller.text = widget.initial;
  }

  @override
  void dispose() {
    controller.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final prompt = controller.text.trim();
    if (prompt.isEmpty || loading) return;
    final key = widget.prefs.getString('api_key') ?? '';
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أضف مفتاح API من الإعدادات أولاً.')));
      return;
    }
    final endpoint = widget.prefs.getString('api_url') ?? 'https://api.openai.com/v1/chat/completions';
    final model = widget.prefs.getString('api_model') ?? 'gpt-4o-mini';
    setState(() { messages.add({'role': 'user', 'content': prompt}); loading = true; });
    controller.clear();
    try {
      final uri = Uri.parse(endpoint);
      if (uri.scheme != 'https') throw Exception('يجب استخدام رابط HTTPS آمن.');
      final response = await http.post(uri,
        headers: {'Authorization': 'Bearer $key', 'Content-Type': 'application/json'},
        body: jsonEncode({'model': model, 'messages': [
          {'role': 'system', 'content': 'أنت مساعد NEXUS AI. أجب باللغة العربية بوضوح وبدقة، وراعِ سلامة المستخدم.'},
          ...messages.map((m) => {'role': m['role'], 'content': m['content']})
        ]}),
      ).timeout(const Duration(seconds: 45));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('الخادم أعاد حالة ${response.statusCode}: ${response.body.length > 180 ? response.body.substring(0, 180) : response.body}');
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final answer = data['choices']?[0]?['message']?['content']?.toString();
      if (answer == null || answer.isEmpty) throw Exception('لم يصل رد مفهوم من المزوّد.');
      if (mounted) setState(() => messages.add({'role': 'assistant', 'content': answer}));
    } catch (e) {
      if (mounted) setState(() => messages.add({'role': 'assistant', 'content': 'تعذّر إكمال الطلب: $e\\nتحقق من الإنترنت والرابط واسم النموذج ومفتاح API.'}));
    } finally {
      if (mounted) { setState(() => loading = false); WidgetsBinding.instance.addPostFrameCallback((_) { if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut); }); }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('المحادثة الذكية'), actions: [IconButton(onPressed: () => setState(messages.clear), icon: const Icon(Icons.delete_outline), tooltip: 'مسح المحادثة')]),
    body: Column(children: [
      Expanded(child: messages.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.auto_awesome, size: 48, color: widget.accent), const SizedBox(height: 14), const Text('ابدأ بسؤال يخطر ببالك', style: TextStyle(color: Colors.white70)), const SizedBox(height: 6), const Text('تحتاج إلى ضبط مفتاح API أولاً', style: TextStyle(color: Colors.white38, fontSize: 12))])) : ListView.builder(controller: scroll, padding: const EdgeInsets.all(14), itemCount: messages.length + (loading ? 1 : 0), itemBuilder: (_, i) {
        if (i == messages.length) return const Align(alignment: Alignment.centerRight, child: Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))));
        final m = messages[i]; final user = m['role'] == 'user';
        return Align(alignment: user ? Alignment.centerLeft : Alignment.centerRight, child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .84), decoration: BoxDecoration(color: user ? const Color(0xFF17233B) : const Color(0xFF211A38), borderRadius: BorderRadius.circular(17), border: Border.all(color: (user ? widget.accent : const Color(0xFF9B72FF)).withOpacity(.25))), child: SelectableText(m['content'] ?? '', textDirection: TextDirection.rtl, style: const TextStyle(height: 1.5))));
      })),
      SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), child: Row(children: [
        Expanded(child: TextField(controller: controller, minLines: 1, maxLines: 5, textDirection: TextDirection.rtl, onSubmitted: (_) => send(), decoration: InputDecoration(hintText: 'اكتب رسالتك هنا...', filled: true, fillColor: const Color(0xFF121827), border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13)))),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: loading ? null : send, icon: const Icon(Icons.send_rounded), style: IconButton.styleFrom(backgroundColor: widget.accent, foregroundColor: Colors.black)),
      ]))),
    ]),
  );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.prefs, required this.accent, required this.onTheme, required this.sound, required this.onSound});
  final SharedPreferences prefs;
  final Color accent;
  final ValueChanged<int> onTheme;
  final bool sound;
  final ValueChanged<bool> onSound;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final url = TextEditingController();
  final model = TextEditingController();
  final key = TextEditingController();
  bool obscure = true;
  int theme = 0;
  @override
  void initState() {
    super.initState();
    url.text = widget.prefs.getString('api_url') ?? 'https://api.openai.com/v1/chat/completions';
    model.text = widget.prefs.getString('api_model') ?? 'gpt-4o-mini';
    key.text = widget.prefs.getString('api_key') ?? '';
    theme = widget.prefs.getInt('theme') ?? 0;
  }
  @override
  void dispose() { url.dispose(); model.dispose(); key.dispose(); super.dispose(); }

  Future<void> save() async {
    final parsed = Uri.tryParse(url.text.trim());
    if (parsed == null || parsed.scheme != 'https' || parsed.host.isEmpty || model.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تحقق من رابط HTTPS واسم النموذج.'))); return;
    }
    await widget.prefs.setString('api_url', url.text.trim());
    await widget.prefs.setString('api_model', model.text.trim());
    await widget.prefs.setString('api_key', key.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الإعدادات على هذا الجهاز.')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الإعدادات')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('المظهر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      const SizedBox(height: 12),
      Wrap(spacing: 12, children: [
        _color(0, _blue), _color(1, _purple), _color(2, const Color(0xFF36D6B0)), _color(3, const Color(0xFFFFB454)),
      ]),
      const SizedBox(height: 18),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('أصوات ولمسات الأزرار'), subtitle: const Text('مؤثرات خفيفة غير مزعجة'), value: widget.sound, onChanged: widget.onSound),
      const Divider(height: 30),
      const Text('إعدادات الذكاء الاصطناعي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      const SizedBox(height: 6),
      const Text('أدخل بيانات مزوّد API متوافقًا مع OpenAI Chat Completions.', style: TextStyle(color: Colors.white54, fontSize: 12)),
      const SizedBox(height: 14),
      _field(url, 'رابط API', hint: 'https://.../v1/chat/completions'),
      const SizedBox(height: 10),
      _field(model, 'اسم النموذج', hint: 'اسم النموذج لدى مزوّدك'),
      const SizedBox(height: 10),
      TextField(controller: key, obscureText: obscure, decoration: InputDecoration(labelText: 'مفتاح API', filled: true, fillColor: const Color(0xFF121827), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility : Icons.visibility_off)))),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: save, icon: const Icon(Icons.save_outlined), label: const Text('حفظ الإعدادات')),
      const SizedBox(height: 8),
      const Text('تنبيه: المفتاح محفوظ محليًا على الجهاز. لا تشاركه مع الآخرين.', style: TextStyle(color: Colors.orangeAccent, fontSize: 11)),
      const SizedBox(height: 22),
      ListTile(leading: const Icon(Icons.description_outlined), title: const Text('التراخيص والاستخدام'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AboutPage(accent: widget.accent)))),
    ]),
  );

  Widget _color(int i, Color c) => GestureDetector(onTap: () { setState(() => theme = i); widget.onTheme(i); }, child: Container(width: 48, height: 48, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: theme == i ? Colors.white : Colors.transparent, width: 3), boxShadow: [BoxShadow(color: c.withOpacity(.35), blurRadius: 12)]), child: theme == i ? const Icon(Icons.check, color: Colors.black) : null));
  Widget _field(TextEditingController c, String label, {String? hint}) => TextField(controller: c, decoration: InputDecoration(labelText: label, hintText: hint, filled: true, fillColor: const Color(0xFF121827), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))));
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.accent});
  final Color accent;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('عن التطبيق والتراخيص')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Icon(Icons.verified_user_outlined, color: accent, size: 48),
      const SizedBox(height: 14),
      const Text('ترخيص الاستخدام', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      const SizedBox(height: 8),
      const Text('يُسمح باستخدام NEXUS AI للاستخدام الشخصي. التطبيق واجهة اتصال بمزوّد ذكاء اصطناعي خارجي؛ وتخضع الخدمة ومخرجاتها لشروط ذلك المزوّد. أنت مسؤول عن حماية مفتاح API وعن مراجعة المخرجات قبل الاعتماد عليها.', style: TextStyle(color: Colors.white70, height: 1.6)),
      const SizedBox(height: 20),
      const Text('الخصوصية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 8),
      const Text('لا ينشئ التطبيق حسابًا خاصًا ولا يملك خادمًا وسيطًا. تُرسل رسائلك مباشرة إلى عنوان API الذي تحدده. راجع سياسة مزوّدك قبل إرسال أي بيانات شخصية أو حساسة.', style: TextStyle(color: Colors.white70, height: 1.6)),
      const SizedBox(height: 20),
      const Text('إخلاء المسؤولية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 8),
      const Text('قد تكون إجابات الذكاء الاصطناعي غير دقيقة أو غير مكتملة. لا تعتمد عليها وحدها في القرارات الطبية أو القانونية أو المالية أو الطارئة.', style: TextStyle(color: Colors.white70, height: 1.6)),
      const SizedBox(height: 30),
      Center(child: Text('SPECIAL THANKS TO', style: TextStyle(color: accent, letterSpacing: 2, fontSize: 10))),
      const SizedBox(height: 8),
      const Center(child: Text('𝑲𝑨𝑹𝑰𝑴 𝑨𝑯𝑴𝑬𝑫', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 1))),
      const Center(child: Text('FOUNDER & DEVELOPER', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2))),
      const SizedBox(height: 24),
      const Center(child: Text('NEXUS AI • Version 1.0.0', style: TextStyle(color: Colors.white30, fontSize: 11))),
    ]),
  );
}
