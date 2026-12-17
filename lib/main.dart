import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ضع هنا App ID الخاص بحسابك في Agora
const String agoraAppId = '5c90daf6cf7d4a51aa5501fc89cdb148';

void main() {
  runApp(const SyriaApp());
}

enum AppThemeType { green, gold, dark }

class SyriaApp extends StatefulWidget {
  const SyriaApp({super.key});

  @override
  State<SyriaApp> createState() => _SyriaAppState();
}

class _SyriaAppState extends State<SyriaApp> {
  AppThemeType _theme = AppThemeType.gold;
  bool _hideOnline = false;
  bool _hideBlueTicks = false;
  bool _antiDelete = true;
  bool _autoReply = true;
  String _autoReplyText = 'أهلاً بك! أنا مشغول حالياً وسأرد عليك قريباً عبر سيريا أب.';
  List<String> _lockedChats = [];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _hideOnline = prefs.getBool('hideOnline') ?? false;
      _hideBlueTicks = prefs.getBool('hideBlueTicks') ?? false;
      _antiDelete = prefs.getBool('antiDelete') ?? true;
      _autoReply = prefs.getBool('autoReply') ?? true;
      _autoReplyText = prefs.getString('autoReplyText') ?? _autoReplyText;
      _lockedChats = prefs.getStringList('lockedChats') ?? [];
      final tIdx = prefs.getInt('theme') ?? 1;
      _theme = AppThemeType.values[tIdx];
    });
  }

  Future<void> _saveSetting(String key, dynamic val) async {
    final prefs = await SharedPreferences.getInstance();
    if (val is bool) await prefs.setBool(key, val);
    if (val is int) await prefs.setInt(key, val);
    if (val is String) await prefs.setString(key, val);
    if (val is List<String>) await prefs.setStringList(key, val);
  }

  ThemeData _getThemeData() {
    switch (_theme) {
      case AppThemeType.gold:
        return ThemeData(
          primaryColor: const Color(0xFF8A6D1C),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFD4AF37),
            primary: const Color(0xFF8A6D1C),
            secondary: const Color(0xFFD4AF37),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF8A6D1C),
            foregroundColor: Colors.white,
          ),
        );
      case AppThemeType.dark:
        return ThemeData.dark().copyWith(
          primaryColor: const Color(0xFF1F2C34),
          scaffoldBackgroundColor: const Color(0xFF0B141A),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1F2C34),
            foregroundColor: Colors.white,
          ),
        );
      case AppThemeType.green:
        return ThemeData(
          primaryColor: const Color(0xFF075E54),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF25D366),
            primary: const Color(0xFF075E54),
            secondary: const Color(0xFF25D366),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF075E54),
            foregroundColor: Colors.white,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سيريا أب الذهبي',
      debugShowCheckedModeBanner: false,
      theme: _getThemeData(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: GoldHomeScreen(
        theme: _theme,
        hideOnline: _hideOnline,
        hideBlueTicks: _hideBlueTicks,
        antiDelete: _antiDelete,
        autoReply: _autoReply,
        autoReplyText: _autoReplyText,
        lockedChats: _lockedChats,
        onThemeChanged: (t) {
          setState(() => _theme = t);
          _saveSetting('theme', t.index);
        },
        onSettingChanged: (key, val) {
          setState(() {
            if (key == 'hideOnline') _hideOnline = val;
            if (key == 'hideBlueTicks') _hideBlueTicks = val;
            if (key == 'antiDelete') _antiDelete = val;
            if (key == 'autoReply') _autoReply = val;
          });
          _saveSetting(key, val);
        },
        onToggleLock: (chatId) {
          setState(() {
            if (_lockedChats.contains(chatId)) {
              _lockedChats.remove(chatId);
            } else {
              _lockedChats.add(chatId);
            }
          });
          _saveSetting('lockedChats', _lockedChats);
        },
      ),
    );
  }
}

class GoldHomeScreen extends StatefulWidget {
  final AppThemeType theme;
  final bool hideOnline;
  final bool hideBlueTicks;
  final bool antiDelete;
  final bool autoReply;
  final String autoReplyText;
  final List<String> lockedChats;
  final ValueChanged<AppThemeType> onThemeChanged;
  final void Function(String key, bool val) onSettingChanged;
  final ValueChanged<String> onToggleLock;

  const GoldHomeScreen({
    super.key,
    required this.theme,
    required this.hideOnline,
    required this.hideBlueTicks,
    required this.antiDelete,
    required this.autoReply,
    required this.autoReplyText,
    required this.lockedChats,
    required this.onThemeChanged,
    required this.onSettingChanged,
    required this.onToggleLock,
  });

  @override
  State<GoldHomeScreen> createState() => _GoldHomeScreenState();
}

class _GoldHomeScreenState extends State<GoldHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _dndMode = false;
  bool _fabExpanded = false;

  final List<Map<String, String>> _chats = [
    {'id': 'room_ahmad', 'name': 'أحمد الشامي', 'last': 'أهلاً بك في سيريا أب الذهبي', 'time': '10:30 ص'},
    {'id': 'room_sara', 'name': 'سارة', 'last': 'لنجرب مكالمة الفيديو عبر Agora', 'time': '09:15 ص'},
  ];

  final List<Map<String, String>> _groups = [
    {'id': 'grp_family', 'name': 'مجموعة العائلة ❤️', 'last': 'أحمد: جمعة مباركة', 'time': '11:00 ص'},
    {'id': 'grp_friends', 'name': 'شباب سوريا', 'last': 'محمود: جاهزين للاتصال؟', 'time': 'أمس'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  void _openChat(String id, String name) {
    if (widget.lockedChats.contains(id)) {
      final pinCtrl = TextEditingController();
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('محادثة مقفلة 🔒'),
          content: TextField(
            controller: pinCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'أدخل الرمز السري (1234)'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (pinCtrl.text == '1234') {
                  Navigator.pop(context);
                  _navigateToChat(id, name);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الرمز السري غير صحيح')),
                  );
                }
              },
              child: const Text('فتح'),
            ),
          ],
        ),
      );
    } else {
      _navigateToChat(id, name);
    }
  }

  void _navigateToChat(String id, String name) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: id,
          chatName: name,
          hideOnline: widget.hideOnline,
          hideBlueTicks: widget.hideBlueTicks,
          autoReply: widget.autoReply,
          autoReplyText: widget.autoReplyText,
          isLocked: widget.lockedChats.contains(id),
          onToggleLock: () => widget.onToggleLock(id),
        ),
      ),
    );
  }

  void _openAgoraCallDialog({bool isVideo = true}) {
    final channelCtrl = TextEditingController(text: 'syria_room_1');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isVideo ? 'بدء مكالمة فيديو (Agora)' : 'بدء مكالمة صوتية (Agora)'),
        content: TextField(
          controller: channelCtrl,
          decoration: const InputDecoration(
            labelText: 'اسم غرفة الاتصال (نفس الاسم للطرفين)',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final channel = channelCtrl.text.trim();
              Navigator.pop(context);
              if (channel.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AgoraCallScreen(channelName: channel, isVideo: isVideo),
                  ),
                );
              }
            },
            child: const Text('اتصال الآن'),
          ),
        ],
      ),
    );
  }

  void _messageUnsavedNumber() {
    final numCtrl = TextEditingController(text: '+963');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('مراسلة رقم غير محفوظ'),
        content: TextField(
          controller: numCtrl,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final num = numCtrl.text.trim();
              Navigator.pop(context);
              if (num.isNotEmpty) _navigateToChat('direct_$num', num);
            },
            child: const Text('فتح المحادثة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سيريا أب الذهبي', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(_dndMode ? Icons.airplanemode_active : Icons.wifi),
            tooltip: 'وضع الطيران (DND)',
            onPressed: () {
              setState(() => _dndMode = !_dndMode);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_dndMode ? 'تم تفعيل وضع الطيران للتطبيق' : 'تم إيقاف وضع الطيران')),
              );
            },
          ),
          IconButton(
            icon: Icon(widget.theme == AppThemeType.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              widget.onThemeChanged(
                widget.theme == AppThemeType.dark ? AppThemeType.gold : AppThemeType.dark,
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'plus') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlusSettingsPage(
                      theme: widget.theme,
                      hideOnline: widget.hideOnline,
                      hideBlueTicks: widget.hideBlueTicks,
                      antiDelete: widget.antiDelete,
                      autoReply: widget.autoReply,
                      onThemeChanged: widget.onThemeChanged,
                      onSettingChanged: widget.onSettingChanged,
                    ),
                  ),
                );
              } else if (v == 'unsaved') {
                _messageUnsavedNumber();
              } else if (v == 'call') {
                _openAgoraCallDialog(isVideo: true);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'plus', child: Text('إضافات عمر / الذهبي')),
              PopupMenuItem(value: 'unsaved', child: Text('مراسلة رقم غير محفوظ')),
              PopupMenuItem(value: 'call', child: Text('غرفة اتصال Agora')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'الدردشات'),
            Tab(text: 'المجموعات'),
            Tab(text: 'الحالات'),
            Tab(text: 'المكالمات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(_chats, false),
          _buildList(_groups, true),
          ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ListTile(
                leading: const CircleAvatar(child: Text('أ')),
                title: const Text('أحمد الشامي'),
                subtitle: const Text('صباح الخير من دمشق ☀️'),
                trailing: IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حفظ الحالة بنجاح!')),
                    );
                  },
                ),
              ),
            ],
          ),
          ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.video_call)),
                title: const Text('إجراء مكالمة فيديو جماعية / فردية'),
                subtitle: const Text('عبر Agora مجاناً'),
                trailing: IconButton(
                  icon: const Icon(Icons.videocam, color: Colors.green),
                  onPressed: () => _openAgoraCallDialog(isVideo: true),
                ),
              ),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.call)),
                title: const Text('إجراء مكالمة صوتية'),
                subtitle: const Text('عبر Agora مجاناً'),
                trailing: IconButton(
                  icon: const Icon(Icons.call, color: Colors.green),
                  onPressed: () => _openAgoraCallDialog(isVideo: false),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_fabExpanded) ...[
            FloatingActionButton.small(
              heroTag: 'hide',
              onPressed: () => widget.onSettingChanged('hideOnline', !widget.hideOnline),
              child: Icon(widget.hideOnline ? Icons.visibility_off : Icons.visibility),
            ),
            const SizedBox(height: 8),
            FloatingActionButton.small(
              heroTag: 'unsaved',
              onPressed: _messageUnsavedNumber,
              child: const Icon(Icons.dialpad),
            ),
            const SizedBox(height: 8),
            FloatingActionButton.small(
              heroTag: 'video',
              onPressed: () => _openAgoraCallDialog(isVideo: true),
              child: const Icon(Icons.video_call),
            ),
            const SizedBox(height: 8),
          ],
          FloatingActionButton(
            heroTag: 'main_fab',
            onPressed: () => setState(() => _fabExpanded = !_fabExpanded),
            child: Icon(_fabExpanded ? Icons.close : Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Map<String, String>> items, bool isGroup) {
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final item = items[i];
        final locked = widget.lockedChats.contains(item['id']);
        return ListTile(
          leading: CircleAvatar(child: Icon(isGroup ? Icons.group : Icons.person)),
          title: Row(
            children: [
              Text(item['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              if (locked) const Icon(Icons.lock, size: 16, color: Colors.amber),
            ],
          ),
          subtitle: Text(locked ? 'محادثة مقفلة' : item['last']!),
          trailing: Text(item['time']!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          onTap: () => _openChat(item['id']!, item['name']!),
        );
      },
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String chatName;
  final bool hideOnline;
  final bool hideBlueTicks;
  final bool autoReply;
  final String autoReplyText;
  final bool isLocked;
  final VoidCallback onToggleLock;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.chatName,
    required this.hideOnline,
    required this.hideBlueTicks,
    required this.autoReply,
    required this.autoReplyText,
    required this.isLocked,
    required this.onToggleLock,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {'me': false, 'text': 'مرحباً بك في سيريا أب الذهبي!'},
  ];

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    setState(() => _messages.add({'me': true, 'text': text}));

    if (widget.autoReply) {
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) {
          setState(() => _messages.add({'me': false, 'text': widget.autoReplyText}));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.chatName, style: const TextStyle(fontSize: 17)),
            Text(widget.hideOnline ? 'الظهور مخفي' : 'متصل الآن', style: const TextStyle(fontSize: 11)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AgoraCallScreen(channelName: widget.chatId, isVideo: false),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AgoraCallScreen(channelName: widget.chatId, isVideo: true),
              ),
            ),
          ),
          IconButton(
            icon: Icon(widget.isLocked ? Icons.lock : Icons.lock_open),
            onPressed: () {
              widget.onToggleLock();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isMe = m['me'] as bool;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isMe
                          ? Theme.of(context).colorScheme.secondary.withOpacity(0.25)
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(m['text'])),
                        if (isMe) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.done_all,
                            size: 14,
                            color: widget.hideBlueTicks ? Colors.grey : Colors.blue,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالة...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _send,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PlusSettingsPage extends StatelessWidget {
  final AppThemeType theme;
  final bool hideOnline;
  final bool hideBlueTicks;
  final bool antiDelete;
  final bool autoReply;
  final ValueChanged<AppThemeType> onThemeChanged;
  final void Function(String key, bool val) onSettingChanged;

  const PlusSettingsPage({
    super.key,
    required this.theme,
    required this.hideOnline,
    required this.hideBlueTicks,
    required this.antiDelete,
    required this.autoReply,
    required this.onThemeChanged,
    required this.onSettingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافات سيريا أب الذهبي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('إخفاء حالة متصل الآن'),
            value: hideOnline,
            onChanged: (v) => onSettingChanged('hideOnline', v),
          ),
          SwitchListTile(
            title: const Text('إخفاء صحين القراءة الزرقاء'),
            value: hideBlueTicks,
            onChanged: (v) => onSettingChanged('hideBlueTicks', v),
          ),
          SwitchListTile(
            title: const Text('منع حذف الرسائل'),
            value: antiDelete,
            onChanged: (v) => onSettingChanged('antiDelete', v),
          ),
          SwitchListTile(
            title: const Text('تفعيل الرد التلقائي'),
            value: autoReply,
            onChanged: (v) => onSettingChanged('autoReply', v),
          ),
          const Divider(),
          const Text('الثيمات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: [
              ElevatedButton(
                onPressed: () => onThemeChanged(AppThemeType.green),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF075E54)),
                child: const Text('الأخضر', style: TextStyle(color: Colors.white)),
              ),
              ElevatedButton(
                onPressed: () => onThemeChanged(AppThemeType.gold),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
                child: const Text('الذهبي', style: TextStyle(color: Colors.white)),
              ),
              ElevatedButton(
                onPressed: () => onThemeChanged(AppThemeType.dark),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black87),
                child: const Text('الليلي', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AgoraCallScreen extends StatefulWidget {
  final String channelName;
  final bool isVideo;

  const AgoraCallScreen({super.key, required this.channelName, required this.isVideo});

  @override
  State<AgoraCallScreen> createState() => _AgoraCallScreenState();
}

class _AgoraCallScreenState extends State<AgoraCallScreen> {
  RtcEngine? _engine;
  int? _remoteUid;
  bool _localUserJoined = false;
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _initAgora();
  }

  Future<void> _initAgora() async {
    if (agoraAppId == 'YOUR_AGORA_APP_ID') return;

    await [Permission.microphone, Permission.camera].request();

    final engine = createAgoraRtcEngine();
    await engine.initialize(
      const RtcEngineContext(
        appId: agoraAppId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );

    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          setState(() => _localUserJoined = true);
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          setState(() => _remoteUid = remoteUid);
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          setState(() => _remoteUid = null);
        },
      ),
    );

    if (widget.isVideo) {
      await engine.enableVideo();
      await engine.startPreview();
    } else {
      await engine.enableAudio();
    }

    await engine.joinChannel(
      token: '',
      channelId: widget.channelName,
      uid: 0,
      options: const ChannelMediaOptions(),
    );

    setState(() => _engine = engine);
  }

  @override
  void dispose() {
    _engine?.leaveChannel();
    _engine?.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (agoraAppId == 'YOUR_AGORA_APP_ID') {
      return Scaffold(
        appBar: AppBar(title: const Text('تنبيه Agora')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'يرجى وضع Agora App ID داخل ملف lib/main.dart قبل بناء الـ APK.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: widget.isVideo && _remoteUid != null && _engine != null
                ? AgoraVideoView(
                    controller: VideoViewController.remote(
                      rtcEngine: _engine!,
                      canvas: VideoCanvas(uid: _remoteUid),
                      connection: RtcConnection(channelId: widget.channelName),
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.account_circle, size: 110, color: Colors.white54),
                      const SizedBox(height: 12),
                      Text(
                        _remoteUid != null
                            ? 'متصل الآن في ${widget.channelName}'
                            : 'بانتظار انضمام الطرف الآخر إلى ${widget.channelName}...',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
          ),
          if (widget.isVideo && _localUserJoined && _engine != null)
            Positioned(
              top: 45,
              left: 16,
              width: 110,
              height: 150,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: _engine!,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 35,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  heroTag: 'mute_btn',
                  backgroundColor: Colors.white24,
                  onPressed: () {
                    setState(() => _muted = !_muted);
                    _engine?.muteLocalAudioStream(_muted);
                  },
                  child: Icon(_muted ? Icons.mic_off : Icons.mic, color: Colors.white),
                ),
                FloatingActionButton(
                  heroTag: 'end_btn',
                  backgroundColor: Colors.red,
                  onPressed: () => Navigator.pop(context),
                  child: const Icon(Icons.call_end, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
