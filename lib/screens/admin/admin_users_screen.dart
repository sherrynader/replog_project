import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/admin_filters.dart';
import '../../notifiers/admin_users_notifier.dart';
import '../../widgets/admin/admin_header.dart';
import '../../widgets/admin/admin_pill_row.dart';
import '../../widgets/admin/admin_search_field.dart';
import '../../widgets/admin/admin_user_card.dart';
import '../../widgets/form_dropdown.dart';
import '../../widgets/state_views.dart';

/// The Users tab: every user, with search, filters and sorting.
class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  String _search = '';
  UserFilter _filter = UserFilter.all;
  UserSort _sort = UserSort.newest;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminUsersProvider);
    final users = filterUsers(
      state.items,
      search: _search,
      filter: _filter,
      sort: _sort,
    );
    final total = state.items.length;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: ref.read(adminUsersProvider.notifier).load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: AdminHeader(
                title: 'Users',
                subtitle: '$total registered ${total == 1 ? 'user' : 'users'}',
                child: AdminSearchField(
                  hint: 'Search by name or email',
                  onChanged: (text) => setState(() => _search = text),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildFilters()),
            if (users.isEmpty)
              SliverToBoxAdapter(
                child: _buildMessage(state.isLoading, state.error, total == 0),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList.separated(
                  itemCount: users.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) => AdminUserCard(
                    user: users[index],
                    onTap: () =>
                        context.push('/admin/user', extra: users[index].id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          AdminPillRow<UserFilter>(
            choices: const {
              UserFilter.all: 'All',
              UserFilter.active: 'Active',
              UserFilter.inactive: 'Inactive',
              UserFilter.recent: 'New this week',
            },
            selected: _filter,
            onSelect: (value) => setState(() => _filter = value),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FormDropdown<UserSort>(
              label: 'Sort by',
              value: _sort,
              items: const {
                UserSort.newest: 'Newest first',
                UserSort.name: 'Name, A to Z',
                UserSort.workouts: 'Most workouts',
              },
              onChanged: (value) => setState(() => _sort = value),
            ),
          ),
        ],
      ),
    );
  }

  /// Chooses between the states: loading, error and empty.
  Widget _buildMessage(bool isLoading, String? error, bool hasNoUsers) {
    if (hasNoUsers && isLoading) return const LoadingView();
    if (hasNoUsers && error != null) {
      return ErrorView(
        message: error,
        onRetry: ref.read(adminUsersProvider.notifier).load,
      );
    }
    return EmptyView(
      icon: Icons.group_off_rounded,
      title: hasNoUsers ? 'No users yet' : 'No users found',
      message: hasNoUsers
          ? 'People who register will appear here.'
          : 'Try another name, email or filter.',
    );
  }
}
