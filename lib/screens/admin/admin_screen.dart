import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/about_form.dart';
import 'package:ikram_portpolio/screens/admin/widgets/certificates_form.dart';
import 'package:ikram_portpolio/screens/admin/widgets/contact_info_form.dart';
import 'package:ikram_portpolio/screens/admin/widgets/inbox_panel.dart';
import 'package:ikram_portpolio/screens/admin/widgets/projects_form.dart';
import 'package:ikram_portpolio/screens/admin/widgets/skills_form.dart';
import 'package:ikram_portpolio/screens/admin/widgets/training_form.dart';
import 'package:ikram_portpolio/services/portfolio_store.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  AdminScreenState createState() => AdminScreenState();
}

class _AdminNavItem {
  final String label;
  final IconData icon;
  const _AdminNavItem(this.label, this.icon);
}

const List<_AdminNavItem> _navItems = [
  _AdminNavItem('Overview', Icons.dashboard_outlined),
  _AdminNavItem('About', Icons.person_outline),
  _AdminNavItem('Skills', Icons.code),
  _AdminNavItem('Projects', Icons.folder_open_outlined),
  _AdminNavItem('Experience', Icons.school_outlined),
  _AdminNavItem('Certificates', Icons.verified_outlined),
  _AdminNavItem('Contact & Links', Icons.link),
  _AdminNavItem('Inbox', Icons.inbox_outlined),
];

class AdminScreenState extends State<AdminScreen> {
  int _selectedSection = 0;
  PortfolioData? _editableData;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final store = context.read<PortfolioStore>();
      store.load();
      store.loadMessages();
    });
  }

  bool _hasUnsavedChanges(PortfolioStore store) {
    if (_editableData == null) return false;
    return jsonEncode(_editableData!.toJson()) !=
        jsonEncode(store.portfolioData.toJson());
  }

  Future<void> _savePortfolioData() async {
    if (_editableData == null) return;
    try {
      await context.read<PortfolioStore>().save(_editableData!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Portfolio changes saved to Firestore.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _signOut(PortfolioStore store) async {
    if (_hasUnsavedChanges(store)) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Unsaved Changes'),
          content: const Text(
            'You have unsaved edits. Sign out and discard unsaved changes?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Discard & Sign Out'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        if (_editableData == null && !store.isLoading) {
          _editableData = store.portfolioData.copyWith();
        }

        if (store.isLoading && _editableData == null) {
          return const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 56, radius: 12),
                  SizedBox(height: 20),
                  Expanded(
                    child: Row(
                      children: [
                        SizedBox(
                          width: 220,
                          child: SkeletonBox(height: double.infinity, radius: 12),
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: SkeletonBox(height: double.infinity, radius: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final data = _editableData!;
        final dirty = _hasUnsavedChanges(store);
        final unreadCount = store.messages.where((m) => !m.isRead).length;
        final wide = MediaQuery.sizeOf(context).width > 860;

        return Scaffold(
          body: Column(
            children: [
              _AdminTopBar(
                dirty: dirty,
                isSaving: store.isSaving,
                onViewSite: () =>
                    Navigator.of(context).pushReplacementNamed('/'),
                onSave: dirty && !store.isSaving ? _savePortfolioData : null,
                onSignOut: () => _signOut(store),
              ),
              if (store.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: ErrorBanner(
                    message: store.errorMessage!,
                    onRetry: () async {
                      await store.load(force: true);
                      if (mounted) {
                        setState(() {
                          _editableData = store.portfolioData.copyWith();
                        });
                      }
                    },
                    onDismiss: store.clearError,
                  ),
                ),
              Expanded(
                child: wide
                    ? Row(
                        children: [
                          _AdminSidebar(
                            selectedIndex: _selectedSection,
                            unreadCount: unreadCount,
                            onSelect: (i) =>
                                setState(() => _selectedSection = i),
                          ),
                          Expanded(
                            child: _buildBody(data, store, unreadCount),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _AdminMobileNav(
                            selectedIndex: _selectedSection,
                            unreadCount: unreadCount,
                            onSelect: (i) =>
                                setState(() => _selectedSection = i),
                          ),
                          Expanded(
                            child: _buildBody(data, store, unreadCount),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(
    PortfolioData data,
    PortfolioStore store,
    int unreadCount,
  ) {
    return switch (_selectedSection) {
      0 => _OverviewPanel(
          data: data,
          unreadCount: unreadCount,
          totalMessages: store.messages.length,
          onNavigateSection: (idx) => setState(() => _selectedSection = idx),
          onDiscardChanges: _hasUnsavedChanges(store)
              ? () => setState(() {
                    _editableData = store.portfolioData.copyWith();
                  })
              : null,
        ),
      1 => AboutForm(
          about: data.about,
          onChanged: (updated) {
            setState(() {
              _editableData = data.copyWith(about: updated);
            });
          },
        ),
      2 => SkillsForm(
          skills: data.skills,
          onChanged: (updated) {
            setState(() {
              _editableData = data.copyWith(skills: updated);
            });
          },
        ),
      3 => ProjectsForm(
          projects: data.projects,
          onProjectsChanged: (updated) {
            setState(() {
              _editableData = data.copyWith(projects: updated);
            });
          },
        ),
      4 => TrainingForm(
          training: data.training,
          onChanged: (updated) {
            setState(() {
              _editableData = data.copyWith(training: updated);
            });
          },
        ),
      5 => CertificatesForm(
          certificates: data.certificates,
          onChanged: (updated) {
            setState(() {
              _editableData = data.copyWith(certificates: updated);
            });
          },
        ),
      6 => ContactInfoForm(
          contactInfo: data.contactInfo,
          onChanged: (updated) {
            setState(() {
              _editableData = data.copyWith(contactInfo: updated);
            });
          },
        ),
      7 => const InboxPanel(),
      _ => const SizedBox.shrink(),
    };
  }
}

class _AdminTopBar extends StatelessWidget {
  const _AdminTopBar({
    required this.dirty,
    required this.isSaving,
    required this.onViewSite,
    required this.onSave,
    required this.onSignOut,
  });

  final bool dirty;
  final bool isSaving;
  final VoidCallback onViewSite;
  final VoidCallback? onSave;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Brand(onTap: onViewSite, size: 18, markSize: 30),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.line),
            ),
            child: Text(
              'ADMIN',
              style: AppText.mono(size: 10, color: AppColors.cyan),
            ),
          ),
          if (dirty && !compact) ...[
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.warning.o(.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.warning.o(.35)),
              ),
              child: Text(
                'Unsaved changes',
                style: AppText.body(
                  size: 11.5,
                  color: AppColors.warning,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const Spacer(),
          if (!compact) ...[
            OutlinedButton.icon(
              onPressed: onViewSite,
              icon: const Icon(Icons.open_in_new, size: 15),
              label: const Text('View Site'),
            ),
            const SizedBox(width: 10),
          ],
          ElevatedButton.icon(
            onPressed: onSave,
            icon: isSaving
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined, size: 16),
            label: Text(isSaving ? 'Saving...' : 'Save Changes'),
          ),
          const SizedBox(width: 10),
          IconButton(
            tooltip: 'Sign Out',
            onPressed: onSignOut,
            icon: const Icon(Icons.logout, size: 19, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.selectedIndex,
    required this.unreadCount,
    required this.onSelect,
  });

  final int selectedIndex;
  final int unreadCount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.line)),
      ),
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
            child: Text(
              'WORKSPACE',
              style: AppText.mono(size: 10, color: AppColors.muted),
            ),
          ),
          for (var i = 0; i < _navItems.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _SidebarTile(
                item: _navItems[i],
                selected: selectedIndex == i,
                badge: i == 7 && unreadCount > 0 ? '$unreadCount' : null,
                onTap: () => onSelect(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final _AdminNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.cyan.o(.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.cyan.o(.35) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              item.icon,
              size: 17,
              color: selected ? AppColors.cyan : AppColors.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                item.label,
                style: AppText.body(
                  size: 13,
                  weight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? AppColors.text : AppColors.muted,
                ),
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.cyan,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: AppText.mono(
                    size: 10,
                    color: const Color(0xFF04111C),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AdminMobileNav extends StatelessWidget {
  const _AdminMobileNav({
    required this.selectedIndex,
    required this.unreadCount,
    required this.onSelect,
  });

  final int selectedIndex;
  final int unreadCount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _navItems.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final selected = selectedIndex == i;
          final item = _navItems[i];
          final label = i == 7 && unreadCount > 0
              ? '${item.label} ($unreadCount)'
              : item.label;
          return ChoiceChip(
            label: Text(label),
            selected: selected,
            onSelected: (_) => onSelect(i),
            selectedColor: AppColors.cyan.o(.15),
          );
        },
      ),
    );
  }
}

class _OverviewPanel extends StatelessWidget {
  const _OverviewPanel({
    required this.data,
    required this.unreadCount,
    required this.totalMessages,
    required this.onNavigateSection,
    this.onDiscardChanges,
  });

  final PortfolioData data;
  final int unreadCount;
  final int totalMessages;
  final ValueChanged<int> onNavigateSection;
  final VoidCallback? onDiscardChanges;

  @override
  Widget build(BuildContext context) {
    final cols = R.isSmall(context) ? 1 : (R.isTablet(context) ? 2 : 4);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dashboard Overview',
                    style: AppText.display(size: 22, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your live portfolio sections and visitor messages.',
                    style: AppText.body(size: 13, color: AppColors.muted),
                  ),
                ],
              ),
              if (onDiscardChanges != null)
                OutlinedButton.icon(
                  onPressed: onDiscardChanges,
                  icon: const Icon(Icons.undo, size: 16),
                  label: const Text('Discard Unsaved Edits'),
                ),
            ],
          ),
          const SizedBox(height: 24),
          ResponsiveGrid(
            columns: cols,
            gap: 16,
            children: [
              _OverviewMetricCard(
                label: 'SKILLS',
                value: '${data.skills.length}',
                icon: Icons.code,
                onTap: () => onNavigateSection(2),
              ),
              _OverviewMetricCard(
                label: 'PROJECTS',
                value: '${data.projects.length}',
                icon: Icons.folder_open_outlined,
                onTap: () => onNavigateSection(3),
              ),
              _OverviewMetricCard(
                label: 'CERTIFICATES',
                value: '${data.certificates.length}',
                icon: Icons.verified_outlined,
                onTap: () => onNavigateSection(5),
              ),
              _OverviewMetricCard(
                label: 'INBOX ($unreadCount UNREAD)',
                value: '$totalMessages',
                icon: Icons.inbox_outlined,
                onTap: () => onNavigateSection(7),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Panel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Published Profile Summary',
                  style: AppText.display(size: 16, weight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Text(
                  '${data.about.name} · ${data.about.profession}',
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w600,
                    color: AppColors.cyan,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data.about.summary,
                  style: AppText.body(size: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton(
                      onPressed: () => onNavigateSection(1),
                      child: const Text('Edit Bio'),
                    ),
                    OutlinedButton(
                      onPressed: () => onNavigateSection(3),
                      child: const Text('Manage Projects'),
                    ),
                    OutlinedButton(
                      onPressed: () => onNavigateSection(6),
                      child: const Text('Update Contact Links'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewMetricCard extends StatelessWidget {
  const _OverviewMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: HoverCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: AppText.mono(size: 10.5, color: AppColors.muted),
                    ),
                    Icon(icon, size: 17, color: AppColors.cyan),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: AppText.display(size: 28, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
