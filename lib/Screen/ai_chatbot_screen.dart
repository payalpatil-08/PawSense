
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AIChatbotScreen extends StatefulWidget {
  final String searchQuery;

  const AIChatbotScreen({
    super.key,
    this.searchQuery = '',
  });

  @override
  State<AIChatbotScreen> createState() => _AIChatbotScreenState();
}

class _AIChatbotScreenState extends State<AIChatbotScreen> {
  final TextEditingController _messageController =
  TextEditingController();

  final ScrollController _scrollController =
  ScrollController();

  final List<_ChatMessage> _messages = [];

  static const Color brown = Color(0xFF4B362C);
  static const Color green = Color(0xFF709A68);
  static const Color background = Color(0xFFF7F0E6);

  final List<String> _suggestions = [
    'How can I keep my dog healthy?',
    'What does heart rate (BPM) mean?',
    'What does SpO₂ mean?',
    'What does activity monitoring show?',
    'Explain my collar alerts',
  ];

  List<_ChatMessage> get _filteredMessages {
    final query = widget.searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _messages;
    }

    return _messages.where((message) {
      return message.text.toLowerCase().contains(query);
    }).toList();
  }

  void _sendMessage([String? suggestedMessage]) {
    final message =
        suggestedMessage ?? _messageController.text.trim();

    if (message.isEmpty) return;

    setState(() {
      _messages.add(
        _ChatMessage(text: message, isUser: true),
      );

      // Topic-based demo guidance until the AI backend is connected.
      // These are explanations only; no live collar readings are available.
      _messages.add(
        _ChatMessage(
          text: _getDemoReply(message),
          isUser: false,
        ),
      );

      _messageController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getDemoReply(String question) {
    final q = question.toLowerCase();

    if (q.contains('heart rate') ||
        q.contains('bpm') ||
        q.contains('heartbeat')) {
      return 'Heart rate (BPM) means how many times your dog’s heart '
          'beats in one minute. It can change with activity, excitement, '
          'stress, age and body size. Compare readings when your dog is '
          'calm and resting, and look for unusual changes over time. '
          'PawSense is not currently connected to live sensor readings, '
          'so I cannot display your dog’s actual BPM. If your dog seems '
          'unwell or you are concerned about a reading, contact a veterinarian.';
    }

    if (q.contains('spo2') ||
        q.contains('oxygen') ||
        q.contains('blood oxygen')) {
      return 'SpO₂ is an estimate of the oxygen saturation in the blood. '
          'A collar sensor reading can be affected by movement, fit and '
          'sensor contact, so one reading should not be used to diagnose '
          'a problem. PawSense is not currently connected to live sensor '
          'readings, so I cannot show your dog’s actual SpO₂ value. If your '
          'dog has breathing difficulty, weakness or other concerning '
          'symptoms, seek veterinary care promptly.';
    }

    if (q.contains('activity') ||
        q.contains('movement') ||
        q.contains('exercise') ||
        q.contains('steps')) {
      return 'Activity monitoring can help you understand your dog’s '
          'movement and rest patterns throughout the day. Changes in '
          'usual activity may be worth observing alongside appetite, '
          'energy and behaviour. The collar’s live activity data is not '
          'connected to this chatbot yet, so I cannot report actual '
          'movement values. Choose exercise according to your dog’s age, '
          'breed, fitness and veterinary advice.';
    }

    if (q.contains('alert') ||
        q.contains('attention') ||
        q.contains('normal')) {
      return 'PawSense status labels are intended as guidance: Normal '
          'means no issue is currently flagged by the available system '
          'data; Attention Required means a change may need checking; '
          'Alert means you should review the situation promptly. These '
          'labels are not a veterinary diagnosis. This chatbot is not '
          'receiving live collar alerts yet. If your dog appears distressed '
          'or seriously unwell, contact a veterinarian.';
    }

    if (q.contains('healthy') ||
        q.contains('care') ||
        q.contains('feeding') ||
        q.contains('groom')) {
      return 'Support your dog’s wellbeing with fresh water, a balanced '
          'age-appropriate diet, regular grooming, dental care, safe daily '
          'exercise, vaccinations and routine veterinary check-ups. '
          'Introduce food or activity changes gradually, and ask your '
          'veterinarian about needs specific to your dog.';
    }

    return 'I can help explain heart rate (BPM), SpO₂, activity and '
        'PawSense alert statuses, as well as basic feeding, grooming and '
        'exercise guidance. These are demo responses for now. Live collar '
        'readings and the AI service have not been connected yet, so I '
        'cannot provide your dog’s current measurements.';
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredMessages = _filteredMessages;
    final hasSearch = widget.searchQuery.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: background,
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty && !hasSearch
                ? _buildWelcome()
                : filteredMessages.isEmpty
                ? _buildNoSearchResults()
                : _buildChatMessages(filteredMessages),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildNoSearchResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 42,
              color: Color(0xFF9A8E83),
            ),
            const SizedBox(height: 12),
            Text(
              'No matching messages',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try searching with another keyword.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xFF81766D),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 35),
          const Center(
            child: CircleAvatar(
              radius: 38,
              backgroundColor: Color(0xFFE8F1E4),
              child: Icon(
                Icons.auto_awesome,
                color: green,
                size: 35,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              'Hello, Pet Parent!',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Center(
            child: Text(
              'I am PawSense AI. Ask me about pet care, '
                  'health readings or your PawSense collar.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                height: 1.6,
                color: const Color(0xFF81766D),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'SUGGESTED QUESTIONS',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              color: const Color(0xFF9A8E83),
            ),
          ),
          const SizedBox(height: 13),
          ..._suggestions.map(
                (question) => _buildSuggestion(question),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestion(String question) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _sendMessage(question),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFE8DCCB),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline,
                color: green,
                size: 19,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  question,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: brown,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 13,
                color: Color(0xFF9A8E83),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatMessages(List<_ChatMessage> messages) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];

        return Align(
          alignment: message.isUser
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            margin: const EdgeInsets.only(bottom: 13),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: message.isUser
                  ? const Color(0xFFE8F1E4)
                  : const Color(0xFFFFFCF8),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              message.text,
              style: GoogleFonts.inter(
                fontSize: 13,
                height: 1.5,
                color: brown,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFCF8),
        border: Border(
          top: BorderSide(
            color: Color(0xFFE8DCCB),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 4,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Ask PawSense AI...',
                hintStyle: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.grey,
                ),
                filled: true,
                fillColor: background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          CircleAvatar(
            backgroundColor: green,
            child: IconButton(
              onPressed: () => _sendMessage(),
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({
    required this.text,
    required this.isUser,
  });
}
