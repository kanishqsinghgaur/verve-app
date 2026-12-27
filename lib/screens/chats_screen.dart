import 'package:material_ui/material_ui.dart';

import '../l10n/verve_i18n.dart';
import '../models/verve_models.dart';
import '../state/verve_store.dart';
import '../theme/verve_theme.dart';
import '../widgets/verve_widgets.dart';
import 'chat_thread_screen.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key, required this.store});

  final VerveStore store;

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  int _segment = 0; // 0 = Chats, 1 = Requests
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final store = widget.store;
    final q = _query.trim().toLowerCase();

    final filteredChats = store.chats.where((c) {
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.upiId.toLowerCase().contains(q) ||
          c.subtitle.toLowerCase().contains(q);
    }).toList();

    final pendingRequests = store.requests.where((r) => !r.resolved).toList();
    final filteredRequests = pendingRequests.where((r) {
      if (q.isEmpty) return true;
      return r.senderName.toLowerCase().contains(q) ||
          r.subtitle.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        VerveTopBar(store: store, title: 'Verve', showBalancePill: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                style: VerveType.bodyMd(p.onSurface),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded,
                      size: 19, color: p.onSurfaceVariant),
                  hintText: VerveI18n.tr(store.langCode, 'searchChats'),
                  hintStyle: VerveType.bodyMd(p.onSurfaceVariant),
                  filled: true,
                  fillColor: p.surfaceContainerLow,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(VerveRadii.md),
                    borderSide: BorderSide(color: p.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(VerveRadii.md),
                    borderSide: BorderSide(color: p.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(VerveRadii.md),
                    borderSide: BorderSide(color: p.primary, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: p.surfaceContainer,
                  borderRadius: BorderRadius.circular(VerveRadii.md),
                ),
                child: Row(
                  children: [
                    _SegmentButton(
                      selected: _segment == 0,
                      onTap: () => setState(() => _segment = 0),
                      child: Text(
                        VerveI18n.tr(store.langCode, 'navChats'),
                        style: VerveType.labelLg(_segment == 0
                            ? p.onSurface
                            : p.onSurfaceVariant),
                      ),
                    ),
                    _SegmentButton(
                      selected: _segment == 1,
                      onTap: () => setState(() => _segment = 1),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            VerveI18n.tr(store.langCode, 'requests'),
                            style: VerveType.labelLg(_segment == 1
                                ? p.onSurface
                                : p.onSurfaceVariant),
                          ),
                          if (pendingRequests.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.secondaryContainer,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                '${pendingRequests.length}',
                                style:
                                    VerveType.labelSm(p.onSecondaryContainer),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_segment == 0)
                _cardShell(
                  p,
                  filteredChats.isEmpty
                      ? _emptyBox(p, 'No matching chats found')
                      : Column(
                          children: List.generate(filteredChats.length, (i) {
                            final chat = filteredChats[i];
                            return Column(
                              children: [
                                if (i > 0)
                                  Divider(height: 1, color: p.outlineVariant),
                                _ChatRow(
                                  chat: chat,
                                  onTap: () {
                                    store.markChatRead(chat.id);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => ChatThreadScreen(
                                          store: store,
                                          chatId: chat.id,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                          }),
                        ),
                )
              else
                _cardShell(
                  p,
                  filteredRequests.isEmpty
                      ? _emptyBox(p, 'All caught up! No pending requests.')
                      : Column(
                          children:
                              List.generate(filteredRequests.length, (i) {
                            final req = filteredRequests[i];
                            return Column(
                              children: [
                                if (i > 0)
                                  Divider(height: 1, color: p.outlineVariant),
                                _RequestRow(
                                  item: req,
                                  onAction: () {
                                    final ok = store.resolveRequest(req.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          !ok
                                              ? 'Insufficient wallet balance'
                                              : req.kind == RequestKind.pay
                                                  ? 'Paid ${formatInr(req.amount)} to ${req.senderName}'
                                                  : 'Claimed ${formatInr(req.amount)} Shagun gift!',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                          }),
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cardShell(VervePalette p, Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: p.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(VerveRadii.lg),
        border: Border.all(color: p.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _emptyBox(VervePalette p, String text) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Text(text, style: VerveType.bodyMd(p.onSurfaceVariant)),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VerveRadii.sm),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? p.surfaceContainerLowest : Colors.transparent,
            borderRadius: BorderRadius.circular(VerveRadii.sm),
            boxShadow: selected && !p.isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({required this.chat, required this.onTap});

  final ChatThread chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            VerveAvatar(
              assetPath: chat.avatarAsset,
              initials: chat.initials,
              size: 48,
              backgroundColor: p.primary,
              foregroundColor: p.onPrimary,
              showBorder: chat.avatarAsset != null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          chat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VerveType.titleMd(p.onSurface),
                        ),
                      ),
                      if (chat.isMerchant) ...[
                        const SizedBox(width: 4),
                        Icon(Icons.verified_rounded,
                            size: 15, color: p.primary),
                      ],
                      const Spacer(),
                      const SizedBox(width: 6),
                      Text(
                        chat.timeLabel,
                        style: VerveType.monoSm(
                          chat.unreadCount > 0 ? p.primary : p.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: chat.unreadCount > 0
                              ? VerveType.labelMd(p.onSurface)
                              : chat.badgeIsShagun
                                  ? VerveType.labelMd(p.secondary)
                                  : VerveType.bodySm(p.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (chat.badgeIsSuccess && chat.badgeText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: p.successContainer,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            chat.badgeText!,
                            style: VerveType.labelSm(p.onSuccessContainer),
                          ),
                        )
                      else if (chat.badgeText != null)
                        Text(
                          chat.badgeText!,
                          style: VerveType.monoSm(p.onSurface)
                              .copyWith(fontWeight: FontWeight.w700),
                        )
                      else if (chat.unreadCount > 0)
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: p.primary,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${chat.unreadCount}',
                            style: VerveType.labelSm(p.onPrimary)
                                .copyWith(fontSize: 11),
                          ),
                        )
                      else if (chat.badgeIsShagun)
                        Icon(Icons.redeem_rounded,
                            size: 18, color: p.secondary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestRow extends StatelessWidget {
  const _RequestRow({required this.item, required this.onAction});

  final PaymentRequestItem item;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final isPay = item.kind == RequestKind.pay;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          VerveAvatar(assetPath: item.avatarAsset, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.senderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VerveType.titleMd(p.onSurface),
                ),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VerveType.bodySm(p.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: isPay ? p.primary : p.secondaryContainer,
              foregroundColor: isPay ? p.onPrimary : p.onSecondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              minimumSize: const Size(0, 34),
              shape: const StadiumBorder(),
            ),
            child: Text(
              isPay
                  ? 'Pay ${formatInr(item.amount, decimals: false)}'
                  : 'Open',
              style: VerveType.labelSm(
                  isPay ? p.onPrimary : p.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
