import 'package:flutter/material.dart';

import '../../application/profile_controller.dart';
import '../../domain/entities/user_profile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({required this.controller, super.key});

  final ProfileController controller;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.loadProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Refresh profile',
            onPressed: widget.controller.isLoading
                ? null
                : widget.controller.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, child) {
          return _buildContent(context, widget.controller);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProfileController controller) {
    if (controller.isLoading && !controller.hasProfile) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null && !controller.hasProfile) {
      return _buildError(context, controller.errorMessage!);
    }

    final profile = controller.profile;

    if (profile == null) {
      return const Center(child: Text('Hakuna taarifa za profile.'));
    }

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildProfileHeader(context, profile),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Taarifa binafsi'),
          const SizedBox(height: 12),
          _buildInfoCard(
            context,
            children: [
              _buildInfoRow(
                icon: Icons.person_outline,
                label: 'Jina kamili',
                value: profile.fullName,
              ),
              _buildInfoRow(
                icon: Icons.alternate_email,
                label: 'Username',
                value: profile.username ?? 'Haijawekwa',
              ),
              _buildInfoRow(
                icon: Icons.phone_outlined,
                label: 'Namba ya simu',
                value: profile.phoneNumber ?? 'Haijawekwa',
              ),
              _buildInfoRow(
                icon: Icons.email_outlined,
                label: 'Barua pepe',
                value: profile.email ?? 'Haijawekwa',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Taarifa za akaunti'),
          const SizedBox(height: 12),
          _buildInfoCard(
            context,
            children: [
              _buildInfoRow(
                icon: Icons.badge_outlined,
                label: 'Nafasi',
                value: profile.role.code,
              ),
              _buildInfoRow(
                icon: Icons.verified_user_outlined,
                label: 'Hali ya akaunti',
                value: profile.isActive ? 'ACTIVE' : 'INACTIVE',
              ),
              _buildInfoRow(
                icon: Icons.login,
                label: 'Login ya mwisho',
                value: _formatDateTime(profile.lastLoginAt),
              ),
              _buildInfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Akaunti ilifunguliwa',
                value: _formatDateTime(profile.createdAt),
              ),
              _buildInfoRow(
                icon: Icons.update,
                label: 'Ilisasishwa',
                value: _formatDateTime(profile.updatedAt),
              ),
            ],
          ),
          if (controller.errorMessage != null) ...[
            const SizedBox(height: 16),
            Text(
              controller.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserProfile profile) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 38,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                _initials(profile.fullName),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              profile.fullName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              profile.role.code,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Chip(
              avatar: Icon(
                profile.isActive ? Icons.check_circle : Icons.block,
                size: 18,
              ),
              label: Text(
                profile.isActive ? 'Active account' : 'Inactive account',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Card(child: Column(children: children));
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: widget.controller.refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Jaribu tena'),
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first.substring(0, 1)}'
            '${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  String _formatDateTime(DateTime? value) {
    if (value == null) return 'Haipatikani';

    final local = value.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/$year $hour:$minute';
  }
}
