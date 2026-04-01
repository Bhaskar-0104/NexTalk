import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/providers/service_providers.dart';
import '../../models/chat_model.dart';
import '../../models/user_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/chat_list_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../profile/profile_screen.dart';
import '../shared/app_button.dart';


class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    final tabTitles = ['Chats', 'Groups', 'Calls', 'Profile'];

    return Scaffold(
      appBar: AppBar(
        title: Text(tabTitles[_selectedIndex],
            style: theme.textTheme.displaySmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        actions: _selectedIndex == 3
            ? [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push(AppRoutes.editProfile),
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () => context.push(AppRoutes.search),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: () =>
                      _confirmSignOut(context, ref, currentUser?.uid ?? ''),
                ),
              ],
      ),
      body: _selectedIndex == 0
          ? _ChatsTab()
          : _selectedIndex == 3
              ? const ProfileScreen()
              : const Center(child: Text('Coming soon')),
      bottomNavigationBar: _BottomNav(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () => context.push(AppRoutes.newChat),
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
    );
  }

  void _confirmSignOut(BuildContext ctx, WidgetRef ref, String uid) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authViewModelProvider.notifier).signOut(uid);
            },
            child: const Text('Sign Out',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ── Chats Tab ─────────────────────────────────────────────────────────────

class _ChatsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onlineUsersAsync = ref.watch(onlineUsersStreamProvider);
    final chatListAsync = ref.watch(chatListStreamProvider);
    final currentUid = ref.watch(currentUidProvider) ?? '';

    return CustomScrollView(
      slivers: [
        // ── Online Now ───────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.onlineNow,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    onlineUsersAsync.when(
                      data: (users) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.brandPink.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${users.length}',
                            style: const TextStyle(
                                color: AppColors.brandPink,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 88,
                child: onlineUsersAsync.when(
                  data: (users) => users.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text('No one online right now',
                              style: Theme.of(context).textTheme.bodySmall),
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: users.length,
                          itemBuilder: (_, i) =>
                              _OnlineUserAvatar(user: users[i]),
                        ),
                  loading: () => const Center(
                      child: CircularProgressIndicator()),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 8),
              Divider(thickness: 0.5,
                  color: Theme.of(context).colorScheme.outline),
            ],
          ),
        ),

        // ── Recent Header ────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Text(AppStrings.recent,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ),

        // ── Chat List ────────────────────────────────────────────────────
        chatListAsync.when(
          data: (chats) {
            if (chats.isEmpty) {
              return SliverFillRemaining(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline_rounded,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.4)),
                    const SizedBox(height: 16),
                    Text(AppStrings.noChatsYet,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(AppStrings.startConversation,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall),
                  ],
                ),
              );
            }
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => _ChatListTile(
                    chat: chats[i], currentUid: currentUid),
                childCount: chats.length,
              ),
            );
          },
          loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator())),
          error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Error: $e'))),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

// ── Online User Avatar ─────────────────────────────────────────────────────

class _OnlineUserAvatar extends StatelessWidget {
  final UserModel user;
  const _OnlineUserAvatar({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          UserAvatar(
            imageUrl: user.photoUrl,
            name: user.displayName,
            radius: 28,
            showOnline: true,
          ),
          const SizedBox(height: 6),
          Text(
            user.displayName.split(' ').first,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Chat List Tile ─────────────────────────────────────────────────────────

class _ChatListTile extends ConsumerWidget {
  final ChatModel chat;
  final String currentUid;

  const _ChatListTile({required this.chat, required this.currentUid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otherUid = chat.getOtherUserId(currentUid);
    final otherUserAsync = ref.watch(otherUserProvider(otherUid));
    final unread = chat.getUnreadCount(currentUid);
    final theme = Theme.of(context);

    return otherUserAsync.when(
      data: (user) {
        if (user == null) return const SizedBox.shrink();
        return ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          leading: UserAvatar(
            imageUrl: user.photoUrl,
            name: user.displayName,
            radius: 28,
            showOnline: user.isOnline,
          ),
          title: Text(
            user.displayName,
            style: theme.textTheme.titleMedium?.copyWith(
                fontWeight:
                    unread > 0 ? FontWeight.w700 : FontWeight.w600),
          ),
          subtitle: Text(
            chat.lastMessage.isEmpty ? 'Say hi 👋' : chat.lastMessage,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: unread > 0 ? FontWeight.w600 : null,
              color: unread > 0
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.8)
                  : theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatChatTime(chat.lastMessageTime),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: unread > 0
                      ? AppColors.brandPink
                      : theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              if (unread > 0)
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: AppColors.brandPink,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      unread > 9 ? '9+' : '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
          onTap: () => context.push(
            '${AppRoutes.chatPath(chat.chatId)}?otherUid=$otherUid',
          ),
        );
      },
      loading: () => const SizedBox(height: 72),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

// ── Chat Time Formatter ────────────────────────────────────────────────────

String _formatChatTime(DateTime time) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final msgDay = DateTime(time.year, time.month, time.day);

  if (msgDay == today) {
    // Today → show time only (e.g. "3:45 PM")
    return DateFormat('h:mm a').format(time);
  } else if (msgDay == yesterday) {
    return 'Yesterday';
  } else if (today.difference(msgDay).inDays < 7) {
    // Within this week → show day name (e.g. "Monday")
    return DateFormat('EEEE').format(time);
  } else {
    // Older → show date (e.g. "28/03/25")
    return DateFormat('dd/MM/yy').format(time);
  }
}


// ── Bottom Nav ─────────────────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onTap;

  const _BottomNav({required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.bottomNavigationBarTheme.backgroundColor,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            activeIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group_outlined),
            activeIcon: Icon(Icons.group_rounded),
            label: 'Groups',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.call_outlined),
            activeIcon: Icon(Icons.call_rounded),
            label: 'Calls',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
