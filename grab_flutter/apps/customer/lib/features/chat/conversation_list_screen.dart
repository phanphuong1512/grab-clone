import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Conversation list screen
class ConversationListScreen extends ConsumerWidget {
  const ConversationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView.separated(
          itemCount: 10,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, index) {
            final hasUnread = index < 3;
            final names = ['Driver Nguyen', 'Pho Hung Restaurant', 'Support Team', 'Express Driver'];
            return ListTile(
              onTap: () => context.push('/chat/chat-$index'),
              leading: CircleAvatar(
                backgroundColor: AppColors.grey200,
                child: Icon(
                  index < 2 ? Icons.person : index < 3 ? Icons.support_agent : Icons.local_shipping,
                  color: AppColors.grey600,
                ),
              ),
              title: Text(
                names[index % names.length],
                style: TextStyle(fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal),
              ),
              subtitle: Text(
                index == 0
                    ? 'I\'m arriving in 2 minutes'
                    : index == 1
                        ? 'Your order is ready!'
                        : 'How can I help you?',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${index + 1}m ago',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: hasUnread ? AppColors.grabGreen : AppColors.grey500,
                        ),
                  ),
                  if (hasUnread)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.grabGreen,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: AppColors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
