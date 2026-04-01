import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../viewmodels/chat_list_viewmodel.dart';
import '../shared/app_button.dart';


class NewChatScreen extends ConsumerStatefulWidget {
  const NewChatScreen({super.key});

  @override
  ConsumerState<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends ConsumerState<NewChatScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allUsersAsync = ref.watch(allUsersStreamProvider);
    // final myUid = ref.watch(currentUidProvider) ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.newChat),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search contacts...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Users list
          Expanded(
            child: allUsersAsync.when(
              data: (users) {
                final filtered = _searchQuery.isEmpty
                    ? users
                    : users.where((u) =>
                        u.displayName.toLowerCase().contains(_searchQuery) ||
                        u.email.toLowerCase().contains(_searchQuery)).toList();

                return filtered.isEmpty
                    ? Center(
                        child: Text(AppStrings.noResults,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final user = filtered[i];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 4),
                            leading: UserAvatar(
                              imageUrl: user.photoUrl,
                              name: user.displayName,
                              radius: 24,
                              showOnline: user.isOnline,
                            ),
                            title: Text(user.displayName,
                                style: theme.textTheme.titleMedium),
                            subtitle: Text(user.status,
                                style: theme.textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            onTap: () async {
                              final chatId = await ref
                                  .read(chatListViewModelProvider.notifier)
                                  .startChat(user.uid);
                              if (context.mounted) {
                                context.go('${AppRoutes.chatPath(chatId)}?otherUid=${user.uid}');
                              }
                            },
                          );
                        },
                      );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
            ),
          ),
        ],
      ),
    );
  }
}
