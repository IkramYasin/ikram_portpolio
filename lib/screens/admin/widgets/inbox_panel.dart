import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/services/portfolio_store.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class InboxPanel extends StatefulWidget {
  const InboxPanel({super.key});

  @override
  State<InboxPanel> createState() => _InboxPanelState();
}

class _InboxPanelState extends State<InboxPanel> {
  bool _unreadOnly = false;

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PortfolioStore store,
    ContactMessage msg,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Message'),
        content: Text(
          'Delete message from ${msg.name} (${msg.email})? This cannot be undone.',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await store.deleteMessage(msg.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PortfolioStore>(
      builder: (context, store, _) {
        final all = store.messages;
        final unreadCount = all.where((m) => !m.isRead).length;
        final visible = _unreadOnly
            ? all.where((m) => !m.isRead).toList()
            : all;

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Visitor Inbox',
                        style: AppText.display(size: 18, weight: FontWeight.w700),
                      ),
                      const SizedBox(width: 10),
                      TagChip('$unreadCount unread'),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilterChip(
                        label: const Text('Unread only'),
                        selected: _unreadOnly,
                        onSelected: (v) => setState(() => _unreadOnly = v),
                        selectedColor: AppColors.cyan.o(.15),
                        checkmarkColor: AppColors.cyan,
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed:
                            store.isLoadingMessages ? null : store.loadMessages,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Refresh'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (store.messagesError != null) ...[
                ErrorBanner(
                  message: store.messagesError!,
                  onRetry: store.loadMessages,
                ),
                const SizedBox(height: 16),
              ],
              Expanded(
                child: store.isLoadingMessages && all.isEmpty
                    ? ListView.separated(
                        itemCount: 3,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, _) =>
                            const SkeletonBox(height: 110, radius: 12),
                      )
                    : visible.isEmpty
                        ? EmptyStateCard(
                            icon: Icons.inbox_outlined,
                            title: _unreadOnly
                                ? 'No unread messages'
                                : 'Inbox is empty',
                            subtitle: _unreadOnly
                                ? 'All visitor inquiries have been reviewed.'
                                : 'Messages submitted through the Contact form will appear here.',
                            actionLabel:
                                _unreadOnly ? 'Show All Messages' : null,
                            onAction: _unreadOnly
                                ? () => setState(() => _unreadOnly = false)
                                : null,
                          )
                        : ListView.separated(
                            itemCount: visible.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final msg = visible[index];
                              return Panel(
                                padding: const EdgeInsets.all(20),
                                border: msg.isRead
                                    ? AppColors.line
                                    : AppColors.cyan.o(.45),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  if (!msg.isRead) ...[
                                                    const StatusDot(
                                                      size: 7,
                                                      color: AppColors.cyan,
                                                    ),
                                                    const SizedBox(width: 8),
                                                  ],
                                                  Expanded(
                                                    child: Text(
                                                      msg.subject,
                                                      style: AppText.display(
                                                        size: 15,
                                                        weight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${msg.name} · ${msg.email} · ${_formatDate(msg.createdAt)}',
                                                style: AppText.body(
                                                  size: 12,
                                                  color: AppColors.muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: msg.isRead
                                              ? 'Mark as unread'
                                              : 'Mark as read',
                                          icon: Icon(
                                            msg.isRead
                                                ? Icons.mark_email_unread_outlined
                                                : Icons.mark_email_read_outlined,
                                            size: 18,
                                            color: AppColors.cyan,
                                          ),
                                          onPressed: () =>
                                              store.toggleMessageRead(msg),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete message',
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 18,
                                            color: AppColors.danger,
                                          ),
                                          onPressed: () =>
                                              _confirmDelete(context, store, msg),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    SelectableText(
                                      msg.message,
                                      style: AppText.body(
                                        size: 13.5,
                                        color: AppColors.text,
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}
