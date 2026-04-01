import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../viewmodels/chat_list_viewmodel.dart';
import '../../core/providers/service_providers.dart';
import '../shared/app_button.dart';


class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();
  String _query = '';
  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _recentSearches = prefs.getStringList('recent_searches') ?? [];
    });
  }

  Future<void> _addRecentSearch(String query) async {
    if (query.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('recent_searches') ?? [];
    list.remove(query);
    list.insert(0, query);
    if (list.length > 8) list.removeLast();
    await prefs.setStringList('recent_searches', list);
    setState(() => _recentSearches = list);
  }

  Future<void> _clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('recent_searches');
    setState(() => _recentSearches = []);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myUid = ref.watch(currentUidProvider) ?? '';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: (v) => _addRecentSearch(v),
          decoration: InputDecoration(
            hintText: AppStrings.search,
            border: InputBorder.none,
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
          style: theme.textTheme.bodyLarge,
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: AppStrings.conversations),
            Tab(text: AppStrings.contacts),
          ],
          labelColor: AppColors.brandBlue,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          unselectedLabelColor: null,
          indicatorColor: AppColors.brandBlue,
          indicatorWeight: 2.5,
          dividerColor: Colors.transparent,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ConversationsTab(query: _query, myUid: myUid,
              recentSearches: _recentSearches,
              onClear: _clearRecentSearches,
              onTapRecent: (s) {
                _searchCtrl.text = s;
                setState(() => _query = s);
              }),
          _ContactsTab(query: _query, myUid: myUid),
        ],
      ),
    );
  }
}

// ── Conversations Tab ──────────────────────────────────────────────────────

class _ConversationsTab extends ConsumerWidget {
  final String query;
  final String myUid;
  final List<String> recentSearches;
  final VoidCallback onClear;
  final void Function(String) onTapRecent;

  const _ConversationsTab(
      {required this.query, required this.myUid,
      required this.recentSearches, required this.onClear,
      required this.onTapRecent});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final chatListAsync = ref.watch(chatListStreamProvider);

    if (query.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('RECENT SEARCHES',
                    style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1,
                        color: theme.colorScheme.onSurfaceVariant)),
                TextButton(
                  onPressed: onClear,
                  child: const Text(AppStrings.clearAll,
                      style: TextStyle(color: AppColors.brandPink, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: recentSearches.map((s) => InputChip(
                  label: Text(s, style: const TextStyle(fontSize: 13)),
                  onPressed: () => onTapRecent(s),
                  deleteIcon: const Icon(Icons.close, size: 14),
                  onDeleted: () {})).toList(),
            ),
          ],
        ],
      );
    }

    return chatListAsync.when(
      data: (chats) {
        final q = query.toLowerCase();
        final filtered = chats.where((c) =>
            c.lastMessage.toLowerCase().contains(q)).toList();
        if (filtered.isEmpty) {
          return Center(
              child: Text(AppStrings.noResults,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)));
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: filtered.length,
          itemBuilder: (_, i) {
            final chat = filtered[i];
            // final otherUid = chat.getOtherUserId(myUid);
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.chat_rounded)),
              title: Text(_highlightText(chat.lastMessage, query),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
              onTap: () => context.push(AppRoutes.chatPath(chat.chatId)),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
    );
  }

  String _highlightText(String text, String query) => text;
}

// ── Contacts Tab ───────────────────────────────────────────────────────────

class _ContactsTab extends ConsumerWidget {
  final String query;
  final String myUid;

  const _ContactsTab({required this.query, required this.myUid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final allUsersAsync = ref.watch(allUsersStreamProvider);

    return allUsersAsync.when(
      data: (users) {
        final filtered = query.isEmpty
            ? users
            : users.where((u) =>
                u.displayName.toLowerCase().contains(query.toLowerCase()) ||
                u.email.toLowerCase().contains(query.toLowerCase())).toList();

        if (filtered.isEmpty) {
          return Center(
              child: Text(AppStrings.noResults,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)));
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: filtered.length,
          itemBuilder: (_, i) {
            final user = filtered[i];
            return ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              leading: UserAvatar(
                  imageUrl: user.photoUrl, name: user.displayName, radius: 22),
              title: Text(user.displayName, style: theme.textTheme.titleMedium),
              subtitle: Text(user.email,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              onTap: () => context.push(AppRoutes.contactPath(user.uid)),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
    );
  }
}
