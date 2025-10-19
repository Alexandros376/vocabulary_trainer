import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatRoomPage extends StatefulWidget {
  final int leagueId;
  final String username;

  const ChatRoomPage({Key? key, required this.leagueId, required this.username})
      : super(key: key);

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> messages = [];
  bool isLoading = true;
  late Object ligaName;
  int? messagesRead;
  late final RealtimeChannel channel;

  void initState() {
    super.initState();
    _loadMessages();
    _saveReadMessages();

    channel = Supabase.instance.client
        .channel('public:messages')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'league',
            value: widget.leagueId.toString(), // value MUSS String sein
          ),
          callback: (payload) {
            _loadMessages();
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    Supabase.instance.client.removeChannel(channel);
    super.dispose();
  }

  void _saveReadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    int? readMessages;
    final a = await Supabase.instance.client
        .from('messages')
        .select('username');

    setState(() {
      readMessages = List<Map<String, dynamic>>.from(a).length;
      prefs.setInt('readMessages', readMessages!);
    });
    print('test: $readMessages');
  }

  Future<void> _loadMessages() async {
    final response = await Supabase.instance.client
        .from('messages')
        .select()
        .eq('league', widget.leagueId) // nur Nachrichten dieser Liga
        .order('created_at', ascending: true);
    setState(() {
      messages = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> _sendMessage() async {
    final messageText = _controller.text.trim();
    if (messageText.isEmpty) return;

    print("-_-_- $messageText");

    final now = DateTime.now().toIso8601String();

    await Supabase.instance.client.from('messages').insert({
      'message': messageText,
      'username': widget.username,
      'league': widget.leagueId,
      'created_at': now,
    });

    _controller.clear();
    _loadMessages(); // neu laden
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Liga Chat',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: isLoading
                    ? Center(child: CircularProgressIndicator())
                    : Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ListView.builder(
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final msg = messages[index];
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Align(
                                alignment: msg['username'] == widget.username
                                    ? Alignment.centerRight
                                    : Alignment
                                        .centerLeft, // Eigene Nachrichten rechts, andere links
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0, vertical: 10.0),
                                  decoration: BoxDecoration(
                                    color: msg['username'] == widget.username
                                        ? Colors.blue
                                        : Colors.grey[
                                            300], // Eigene Nachrichten blau, fremde grau
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(16.0),
                                      topRight: Radius.circular(16.0),
                                      bottomLeft: msg['username'] ==
                                              widget.username
                                          ? Radius.circular(16.0)
                                          : Radius
                                              .zero, // Eigene Nachrichten haben abgerundete Ecken unten rechts
                                      bottomRight: msg['username'] ==
                                              widget.username
                                          ? Radius.zero
                                          : Radius.circular(
                                              16.0), // Fremde Nachrichten haben abgerundete Ecken unten links
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4.0,
                                        offset: Offset(2, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: msg['username'] ==
                                            widget.username
                                        ? CrossAxisAlignment.end
                                        : CrossAxisAlignment
                                            .start, // Textausrichtung je nach Sender
                                    children: [
                                      Text(
                                        msg['message'],
                                        style: TextStyle(
                                            fontSize: 17,
                                            color: msg['username'] ==
                                                    widget.username
                                                ? Colors.white
                                                : Colors
                                                    .black), // Eigene Nachrichten in weiß, fremde in schwarz
                                      ),
                                      SizedBox(height: 5),
                                      Text.rich(
                                        style: TextStyle(fontSize: 12),
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text:
                                                  "@${msg['username']}", // Sendername
                                              style: TextStyle(
                                                fontWeight: FontWeight
                                                    .bold, // Sender fett
                                                color: msg['username'] ==
                                                        widget.username
                                                    ? Colors.white70
                                                    : Colors.black54,
                                              ),
                                            ),
                                            TextSpan(
                                              text:
                                                  " · ${DateFormat('dd.MM. HH:mm').format(DateTime.parse(msg['created_at']))}", // Datum
                                              style: TextStyle(
                                                fontWeight: FontWeight
                                                    .normal, // Datum normal
                                                color: msg['username'] ==
                                                        widget.username
                                                    ? Colors.white70
                                                    : Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
              SizedBox(height: 70),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 0,
            left: 0,
            child: Container(
              padding: EdgeInsets.all(8),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      style: TextStyle(
                        color: Colors.black, // Textfarbe
                      ),
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'type_message'.tr(),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _sendMessage,
                    child: Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
                    style: ButtonStyle(
                      minimumSize: WidgetStateProperty.all(Size(50, 50)),
                      backgroundColor:
                          WidgetStateProperty.all(Colors.blueAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
