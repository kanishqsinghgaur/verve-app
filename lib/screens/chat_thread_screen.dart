import 'package:material_ui/material_ui.dart';

import '../l10n/verve_i18n.dart';
import '../models/verve_models.dart';
import '../state/verve_store.dart';
import '../theme/verve_theme.dart';
import '../widgets/payment_sheets.dart';
import '../widgets/verve_widgets.dart';

class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({
    super.key,
    required this.store,
    required this.chatId,
  });

  final VerveStore store;
  final String chatId;

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    // Smart ₹amount detection inside chat composer!
    final amtMatch = RegExp(r'^₹\s*(\d+(?:\.\d{1,2})?)$').firstMatch(text);
    if (amtMatch != null) {
      final amt = double.tryParse(amtMatch.group(1)!);
      if (amt != null && amt > 0) {
        final chat = widget.store.chatById(widget.chatId);
        final ok = widget.store.sendTransfer(
          recipientName: chat.name,
          upiId: chat.upiId,
          amount: amt,
          note: 'Quick Chat Transfer',
          chatId: chat.id,
          isMerchant: chat.isMerchant,
        );
        _msgCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Sent ${formatInr(amt)} to ${chat.name}'
                  : 'Insufficient wallet balance',
            ),
          ),
        );
        _scrollToBottom();
        return;
      }
    }

    widget.store.sendTextMessage(widget.chatId, text);
    _msgCtrl.clear();
    _scrollToBottom();
  }

  void _openQuickAttach() {
    final p = context.verve;
    final store = widget.store;
    final chat = store.chatById(widget.chatId);

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quick Actions with ${chat.name}',
                style: VerveType.titleLg(p.onSurface)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _attachTile(
                    ctx,
                    Icons.send_rounded,
                    'UPI Transfer',
                    p.primary,
                    p.onPrimary,
                    () {
                      Navigator.pop(ctx);
                      showSendUpiSheet(
                        context,
                        store,
                        chatId: chat.id,
                        prefillName: chat.name,
                        prefillUpi: chat.upiId,
                        isMerchant: chat.isMerchant,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _attachTile(
                    ctx,
                    Icons.redeem_rounded,
                    'Shagun Gift',
                    p.secondaryContainer,
                    p.onSecondaryContainer,
                    () {
                      Navigator.pop(ctx);
                      showSendShagunSheet(context, store, chatId: chat.id);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _attachTile(BuildContext context, IconData icon, String label,
      Color bg, Color fg, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VerveRadii.lg),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(VerveRadii.lg),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: fg),
            const SizedBox(height: 8),
            Text(label, style: VerveType.labelLg(fg)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final p = context.verve;
        final chat = store.chatById(widget.chatId);
        final lang = store.langCode;

        return Scaffold(
          backgroundColor: p.surface,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(68),
            child: Container(
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(bottom: BorderSide(color: p.outlineVariant)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: p.surfaceContainerLowest,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.outlineVariant),
                          ),
                          child: Icon(Icons.arrow_back_rounded,
                              size: 20, color: p.onSurface),
                        ),
                      ),
                      const SizedBox(width: 10),
                      VerveAvatar(
                        assetPath: chat.avatarAsset,
                        initials: chat.initials,
                        size: 40,
                        backgroundColor: p.primary,
                        foregroundColor: p.onPrimary,
                        showBorder: chat.avatarAsset != null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chat.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VerveType.titleMd(p.onSurface),
                            ),
                            Text(
                              chat.isMerchant
                                  ? 'Verified merchant'
                                  : chat.isOnline
                                      ? VerveI18n.tr(lang, 'activeNow')
                                      : chat.upiId,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VerveType.bodySm(
                                chat.isOnline ? p.success : p.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => showSendUpiSheet(
                          context,
                          store,
                          chatId: chat.id,
                          prefillName: chat.name,
                          prefillUpi: chat.upiId,
                          isMerchant: chat.isMerchant,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: p.primary,
                          foregroundColor: p.onPrimary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(VerveRadii.md),
                          ),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 15),
                        label: Text(
                          VerveI18n.tr(lang, 'send'),
                          style: VerveType.labelMd(p.onPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  itemCount: chat.messages.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (_, i) {
                    if (i == 0) {
                      return Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: p.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'Today · 10:38 AM',
                            style: VerveType.monoSm(p.onSurfaceVariant),
                          ),
                        ),
                      );
                    }
                    final msg = chat.messages[i - 1];
                    return _buildMessage(context, p, lang, chat, msg);
                  },
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: p.surfaceContainerLowest,
                  border: Border(top: BorderSide(color: p.outlineVariant)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: _openQuickAttach,
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: p.surfaceContainerLow,
                              shape: BoxShape.circle,
                              border: Border.all(color: p.outlineVariant),
                            ),
                            child: Icon(Icons.add_rounded,
                                size: 22, color: p.primary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _msgCtrl,
                            onSubmitted: (_) => _handleSend(),
                            style: VerveType.bodyMd(p.onSurface),
                            decoration: InputDecoration(
                              hintText:
                                  VerveI18n.tr(lang, 'messagePlaceholder'),
                              hintStyle: VerveType.bodyMd(p.onSurfaceVariant),
                              filled: true,
                              fillColor: p.surfaceContainerLow,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(99),
                                borderSide:
                                    BorderSide(color: p.outlineVariant),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(99),
                                borderSide:
                                    BorderSide(color: p.outlineVariant),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(99),
                                borderSide:
                                    BorderSide(color: p.primary, width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _handleSend,
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: p.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.arrow_upward_rounded,
                                size: 20, color: p.onPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessage(BuildContext context, VervePalette p, String lang,
      ChatThread chat, ChatMessage msg) {
    final align = msg.isMe ? Alignment.centerRight : Alignment.centerLeft;
    final maxW = MediaQuery.sizeOf(context).width * 0.84;

    if (msg.kind == MessageKind.text) {
      return Align(
        alignment: align,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: msg.isMe ? p.primary : p.surfaceContainerLow,
              borderRadius: BorderRadius.circular(VerveRadii.md),
              border: msg.isMe ? null : Border.all(color: p.outlineVariant),
            ),
            child: Text(
              msg.text,
              style: VerveType.bodyMd(msg.isMe ? p.onPrimary : p.onSurface),
            ),
          ),
        ),
      );
    }

    if (msg.kind == MessageKind.transfer) {
      return Align(
        alignment: align,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: Container(
            width: 280,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(VerveRadii.lg),
              border: Border.all(color: p.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 18, color: p.success),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        msg.title ?? 'Transfer',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VerveType.titleMd(p.onSurface),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.successContainer,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        VerveI18n.tr(lang, 'settled'),
                        style: VerveType.labelSm(p.onSuccessContainer),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  formatInr(msg.amount ?? 0),
                  style: VerveType.monoLg(p.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  msg.subtitle ?? '',
                  style: VerveType.bodySm(p.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: p.outlineVariant),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Verve UPI',
                        style: VerveType.labelSm(p.onSurfaceVariant)),
                    Text(msg.timestamp,
                        style: VerveType.monoSm(p.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Shagun Gift Card
    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: InkWell(
          onTap: () {
            if (!msg.claimed && !msg.isMe) {
              widget.store.claimShagun(chat.id, msg.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Claimed ${formatInr(msg.amount ?? 101)} into Main Wallet!',
                  ),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(VerveRadii.lg),
          child: Container(
            width: 280,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: msg.claimed
                  ? p.secondaryContainer.withValues(alpha: 0.78)
                  : p.secondaryContainer,
              borderRadius: BorderRadius.circular(VerveRadii.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      VerveI18n.tr(lang, 'shagunGift'),
                      style: VerveType.titleMd(p.onSecondaryContainer),
                    ),
                    Icon(
                      msg.claimed
                          ? Icons.mark_email_read_rounded
                          : Icons.redeem_rounded,
                      size: 20,
                      color: p.onSecondaryContainer,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  msg.title ?? 'Happy Friday!',
                  style: VerveType.titleMd(p.onSecondaryContainer),
                ),
                const SizedBox(height: 3),
                Text(
                  msg.claimed
                      ? (msg.isMe
                          ? (msg.subtitle ?? 'Sent Shagun gift')
                          : 'Claimed ${formatInr(msg.amount ?? 101)} into Main Wallet')
                      : VerveI18n.tr(lang, 'tapToOpen'),
                  style: VerveType.labelSm(
                    p.onSecondaryContainer.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
