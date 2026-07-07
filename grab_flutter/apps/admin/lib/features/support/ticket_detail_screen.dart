import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

class _TicketDetail {
  final String id;
  final String subject;
  final String customer;
  final String service;
  final String status;
  final String priority;
  final DateTime createdAt;
  final String? assignee;
  final String description;
  final List<_MessageEntry> messages;

  const _TicketDetail({
    required this.id,
    required this.subject,
    required this.customer,
    required this.service,
    required this.status,
    required this.priority,
    required this.createdAt,
    this.assignee,
    required this.description,
    required this.messages,
  });
}

class _MessageEntry {
  final String sender;
  final String message;
  final DateTime timestamp;
  final bool isStaff;

  const _MessageEntry({
    required this.sender,
    required this.message,
    required this.timestamp,
    required this.isStaff,
  });
}

final _ticketDetailProvider = Provider.family<_TicketDetail, String>((ref, id) {
  final now = DateTime.now();
  return _TicketDetail(
    id: id,
    subject: 'Missing items in food order',
    customer: 'Alice Johnson',
    service: 'Food',
    status: 'open',
    priority: 'high',
    createdAt: now.subtract(const Duration(hours: 2)),
    assignee: null,
    description: 'I ordered 2x Nasi Lemak Special and 1x Satay, but only received 1x Nasi Lemak Special. Order #FO-2847.',
    messages: [
      _MessageEntry(sender: 'Alice Johnson', message: 'I ordered 2x Nasi Lemak Special and 1x Satay, but only received 1x Nasi Lemak Special. Order #FO-2847.', timestamp: now.subtract(const Duration(hours: 2)), isStaff: false),
      _MessageEntry(sender: 'System', message: 'Ticket created and categorized as "Missing Items"', timestamp: now.subtract(const Duration(hours: 2)), isStaff: true),
      _MessageEntry(sender: 'Alice Johnson', message: 'I have a photo of what was delivered. Only one container with rice.', timestamp: now.subtract(const Duration(hours: 1, minutes: 30)), isStaff: false),
      _MessageEntry(sender: 'Alice Johnson', message: 'Can I get a refund for the missing items?', timestamp: now.subtract(const Duration(hours: 1)), isStaff: false),
    ],
  );
});

final _replyControllerProvider = StateProvider<String>((ref) => '');

class TicketDetailScreen extends ConsumerStatefulWidget {
  const TicketDetailScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final _replyController = TextEditingController();

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ticket = ref.watch(_ticketDetailProvider(widget.ticketId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Ticket ${ticket.id}'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Action: $action')));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'assign', child: Text('Assign to Agent')),
              const PopupMenuItem(value: 'resolve', child: Text('Mark Resolved')),
              const PopupMenuItem(value: 'escalate', child: Text('Escalate')),
              const PopupMenuItem(value: 'close', child: Text('Close Ticket')),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Conversation thread
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: ticket.messages.length,
                    itemBuilder: (context, index) {
                      final msg = ticket.messages[index];
                      return _MessageBubble(message: msg);
                    },
                  ),
                ),
                // Reply input
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Colors.grey[200]!)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _replyController,
                          decoration: const InputDecoration(
                            hintText: 'Type your reply...',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          maxLines: 3,
                          minLines: 1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              _replyController.clear();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Reply sent')),
                              );
                            },
                            child: const Text('Send'),
                          ),
                          const SizedBox(height: 4),
                          TextButton(
                            onPressed: () {},
                            child: const Text('Resolve', style: TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Ticket details sidebar
          Container(
            width: 320,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(left: BorderSide(color: Colors.grey[200]!)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ticket Details', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  _DetailField(label: 'Subject', value: ticket.subject),
                  _DetailField(label: 'Customer', value: ticket.customer),
                  _DetailField(label: 'Service', value: ticket.service),
                  _DetailField(label: 'Status', value: ticket.status),
                  _DetailField(label: 'Priority', value: ticket.priority),
                  _DetailField(label: 'Assignee', value: ticket.assignee ?? 'Unassigned'),
                  _DetailField(label: 'Created', value: _formatDateTime(ticket.createdAt)),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text('Quick Actions', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.person_add, size: 16),
                      label: const Text('Assign Agent'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Resolve'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.arrow_upward, size: 16),
                      label: const Text('Escalate'),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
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

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final _MessageEntry message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: message.isStaff ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isStaff) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue,
              child: Text(message.sender[0], style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: message.isStaff ? Colors.blue[50] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message.sender,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: message.isStaff ? Colors.blue[800] : _adminPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatTime(message.timestamp),
                        style: TextStyle(color: Colors.grey[400], fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(message.message, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
          if (message.isStaff) ...[
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 16,
              backgroundColor: _adminAccent,
              child: const Icon(Icons.support_agent, size: 16, color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }
}

String _formatDateTime(DateTime date) {
  return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
}

String _formatTime(DateTime date) {
  return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
}
