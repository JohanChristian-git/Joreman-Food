import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/notification_item.dart';
import '../../../providers/notification_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _selectionMode = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<NotificationProvider>();
      provider.load().then((_) => provider.markAllRead());
    });
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'order':
        return Icons.receipt_long;
      case 'rating':
        return Icons.star;
      case 'welcome':
        return Icons.waving_hand;
      default:
        return Icons.local_offer;
    }
  }

  Color _colorFor(String type) {
    switch (type) {
      case 'order':
        return Colors.orange;
      case 'rating':
        return AppColors.star;
      case 'welcome':
        return AppColors.primaryGreen;
      default:
        return Colors.lightBlueAccent;
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;

    final provider = context.read<NotificationProvider>();
    final navigator = Navigator.of(context);

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hapus notifikasi terpilih?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Anda ingin menghapus ${_selectedIds.length} notifikasi terpilih?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => navigator.pop(false),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => navigator.pop(true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    await provider.deleteSelected(_selectedIds.toList());
    if (!mounted) return;
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  Future<void> _deleteAll() async {
    final provider = context.read<NotificationProvider>();
    final navigator = Navigator.of(context);

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hapus semua notifikasi?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Semua notifikasi akan dihapus secara permanen.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => navigator.pop(false),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => navigator.pop(true),
            child: const Text('Hapus semua', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    await provider.deleteAll();
    if (!mounted) return;
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(NotificationItem notification) {
    final id = notification.id;
    if (id == null) return;

    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
      if (_selectedIds.isEmpty) {
        _selectionMode = false;
      } else {
        _selectionMode = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<NotificationProvider>().notifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_selectionMode ? '${_selectedIds.length} dipilih' : 'Notifikasi'),
        actions: _selectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete_forever_rounded),
                  tooltip: 'Hapus yang dipilih',
                  onPressed: _deleteSelected,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Batal pilih',
                  onPressed: () => setState(() {
                    _selectionMode = false;
                    _selectedIds.clear();
                  }),
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.checklist_rtl_rounded),
                  tooltip: 'Pilih notifikasi',
                  onPressed: () => setState(() => _selectionMode = true),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded),
                  tooltip: 'Hapus semua',
                  onPressed: notifications.isEmpty ? null : _deleteAll,
                ),
              ],
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Text('Belum ada notifikasi',
                  style: TextStyle(color: AppColors.textSecondary)),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final n = notifications[index];
                final isSelected = _selectedIds.contains(n.id);

                return Dismissible(
                  key: ValueKey(n.id ?? '${n.title}-${n.createdAt.millisecondsSinceEpoch}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) async {
                    if (n.id == null) return;
                    await context.read<NotificationProvider>().deleteById(n.id!);
                  },
                  child: GestureDetector(
                    onLongPress: () {
                      if (!_selectionMode) {
                        setState(() {
                          _selectionMode = true;
                          if (n.id != null) _selectedIds.add(n.id!);
                        });
                        return;
                      }
                      _toggleSelection(n);
                    },
                    onTap: () {
                      if (_selectionMode) {
                        _toggleSelection(n);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryGreen.withValues(alpha: 0.12) : AppColors.surface,
                        border: isSelected
                            ? Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.6), width: 1.2)
                            : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: _colorFor(n.type).withValues(alpha: 0.18),
                            child: Icon(_iconFor(n.type),
                                color: _colorFor(n.type), size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(n.title,
                                    style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 3),
                                Text(n.message,
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(n.timeAgo,
                                    style: const TextStyle(
                                        color: AppColors.textMuted, fontSize: 11)),
                              ],
                            ),
                          ),
                          if (_selectionMode)
                            Padding(
                              padding: const EdgeInsets.only(left: 12, top: 2),
                              child: Icon(
                                isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                                color: isSelected ? AppColors.primaryGreen : AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
