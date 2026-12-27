import 'package:material_ui/material_ui.dart';

import '../models/verve_models.dart';
import '../state/verve_store.dart';
import '../theme/verve_theme.dart';
import 'verve_widgets.dart';

void showSendUpiSheet(
  BuildContext context,
  VerveStore store, {
  String? chatId,
  String? prefillName,
  String? prefillUpi,
  double? prefillAmount,
  String? prefillNote,
  double cashbackRate = 0,
  bool isMerchant = false,
}) {
  final contacts = store.chats;
  var selectedChat = chatId != null
      ? store.chatById(chatId)
      : (prefillName == null ? contacts.first : null);
  final nameCtrl = TextEditingController(
      text: prefillName ?? selectedChat?.name ?? 'Ananya Sharma');
  final upiCtrl = TextEditingController(
      text: prefillUpi ?? selectedChat?.upiId ?? 'ananya@verve');
  final amountCtrl = TextEditingController(
      text: prefillAmount != null ? prefillAmount.toStringAsFixed(0) : '');
  final noteCtrl = TextEditingController(text: prefillNote ?? '');

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final p = ctx.verve;
          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 18, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Send Money via UPI',
                      style: VerveType.titleLg(p.onSurface)),
                  const SizedBox(height: 4),
                  Text(
                    'Available balance: ${formatInr(store.walletBalance)}',
                    style: VerveType.monoSm(p.primary),
                  ),
                  if (prefillName == null) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 76,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: contacts.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, i) {
                          final c = contacts[i];
                          final picked = selectedChat?.id == c.id;
                          return GestureDetector(
                            onTap: () => setState(() {
                              selectedChat = c;
                              nameCtrl.text = c.name;
                              upiCtrl.text = c.upiId;
                            }),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: picked
                                          ? p.primary
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: VerveAvatar(
                                    assetPath: c.avatarAsset,
                                    initials: c.initials,
                                    size: 46,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  c.name.split(' ').first,
                                  style: VerveType.labelSm(
                                    picked ? p.primary : p.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: upiCtrl,
                    decoration: _inputDec(p, 'UPI ID / Bank handle',
                        Icons.alternate_email_rounded),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: VerveType.monoLg(p.onSurface),
                    decoration: _inputDec(
                        p, 'Amount (₹)', Icons.currency_rupee_rounded),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [100, 250, 500, 1000]
                        .map(
                          (amt) => ActionChip(
                            label: Text('₹$amt'),
                            onPressed: () =>
                                setState(() => amountCtrl.text = '$amt'),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteCtrl,
                    decoration: _inputDec(p, 'Note (e.g. Dinner split)',
                        Icons.sticky_note_2_outlined),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.primary,
                        foregroundColor: p.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(VerveRadii.md),
                        ),
                      ),
                      onPressed: () {
                        final amt = double.tryParse(amountCtrl.text.trim());
                        if (amt == null || amt <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Enter a valid amount')),
                          );
                          return;
                        }
                        final cb = cashbackRate > 0 ? amt * cashbackRate : 0.0;
                        final ok = store.sendTransfer(
                          recipientName: nameCtrl.text.trim(),
                          upiId: upiCtrl.text.trim(),
                          amount: amt,
                          note: noteCtrl.text.trim().isEmpty
                              ? 'UPI Transfer'
                              : noteCtrl.text.trim(),
                          chatId: selectedChat?.id ?? chatId,
                          cashbackEarned: cb,
                          isMerchant: isMerchant,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Sent ${formatInr(amt)} to ${nameCtrl.text.trim()}${cb > 0 ? ' (+${formatInr(cb)} cashback)' : ''}'
                                  : 'Insufficient wallet balance',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Pay Instantly'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

void showSendShagunSheet(
  BuildContext context,
  VerveStore store, {
  String? chatId,
}) {
  final friends = store.chats.where((c) => !c.isMerchant).toList();
  var selected = chatId != null
      ? friends.firstWhere((c) => c.id == chatId, orElse: () => friends.first)
      : friends.first;
  int selectedAmt = 101;
  final msgCtrl = TextEditingController(text: 'Happy Friday! Chai on me');

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final p = ctx.verve;
        return Padding(
          padding: EdgeInsets.fromLTRB(
              20, 18, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.secondaryContainer,
                    borderRadius: BorderRadius.circular(VerveRadii.lg),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Send Shagun Gift',
                                style:
                                    VerveType.titleLg(p.onSecondaryContainer)),
                            Text(
                              'Auspicious festive envelope · Instant claim',
                              style: VerveType.bodySm(p.onSecondaryContainer
                                  .withValues(alpha: 0.85)),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.card_giftcard_rounded,
                          size: 32, color: p.onSecondaryContainer),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Send to', style: VerveType.labelSm(p.onSurfaceVariant)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: friends.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final f = friends[i];
                      final picked = selected.id == f.id;
                      return GestureDetector(
                        onTap: () => setState(() => selected = f),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: picked
                                      ? p.secondaryContainer
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: VerveAvatar(
                                  assetPath: f.avatarAsset, size: 46),
                            ),
                            const SizedBox(height: 4),
                            Text(f.name.split(' ').first,
                                style: VerveType.labelSm(
                                    picked ? p.secondary : p.onSurfaceVariant)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Text('Auspicious amounts',
                    style: VerveType.labelSm(p.onSurfaceVariant)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [51, 101, 251, 501, 1101].map((amt) {
                    final active = selectedAmt == amt;
                    return ChoiceChip(
                      label: Text('₹$amt'),
                      selected: active,
                      selectedColor: p.secondaryContainer,
                      labelStyle: VerveType.monoMd(
                        active ? p.onSecondaryContainer : p.onSurface,
                      ),
                      onSelected: (_) => setState(() => selectedAmt = amt),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: msgCtrl,
                  decoration: _inputDec(
                      p, 'Blessing or note', Icons.celebration_rounded),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: p.secondaryContainer,
                      foregroundColor: p.onSecondaryContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VerveRadii.md),
                      ),
                    ),
                    onPressed: () {
                      final ok = store.sendShagun(
                        chatId: selected.id,
                        amount: selectedAmt.toDouble(),
                        message: msgCtrl.text,
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Shagun of ₹$selectedAmt sent to ${selected.name}!'
                                : 'Insufficient balance',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.redeem_rounded, size: 18),
                    label: Text('Send ₹$selectedAmt Shagun'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

void showRequestMoneySheet(BuildContext context, VerveStore store) {
  final friends = store.chats.where((c) => !c.isMerchant).toList();
  var selected = friends.first;
  final amtCtrl = TextEditingController(text: '250');
  final noteCtrl = TextEditingController(text: 'Dinner split');

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final p = ctx.verve;
        return Padding(
          padding: EdgeInsets.fromLTRB(
              20, 18, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Request Split / UPI',
                  style: VerveType.titleLg(p.onSurface)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selected.id,
                decoration:
                    _inputDec(p, 'Request from', Icons.person_outline_rounded),
                items: friends
                    .map((f) => DropdownMenuItem(
                        value: f.id, child: Text('${f.name} (${f.upiId})')))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => selected =
                        friends.firstWhere((f) => f.id == v));
                  }
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                style: VerveType.monoLg(p.onSurface),
                decoration:
                    _inputDec(p, 'Amount (₹)', Icons.currency_rupee_rounded),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                decoration:
                    _inputDec(p, 'Split reason', Icons.receipt_long_rounded),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: p.primary,
                    foregroundColor: p.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(VerveRadii.md),
                    ),
                  ),
                  onPressed: () {
                    final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                    if (amt <= 0) return;
                    store.createPaymentRequest(
                      chatId: selected.id,
                      amount: amt,
                      note: noteCtrl.text,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Requested ${formatInr(amt)} from ${selected.name}'),
                      ),
                    );
                  },
                  child: const Text('Send Request'),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

void showAddFundsSheet(BuildContext context, VerveStore store) {
  final amtCtrl = TextEditingController(text: '2000');
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 18, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add Funds to Wallet', style: VerveType.titleLg(ctx.verve.onSurface)),
          const SizedBox(height: 4),
          Text('From HDFC Bank •• 7214 · Zero fee',
              style: VerveType.bodySm(ctx.verve.onSurfaceVariant)),
          const SizedBox(height: 14),
          TextField(
            controller: amtCtrl,
            keyboardType: TextInputType.number,
            style: VerveType.monoLg(ctx.verve.onSurface),
            decoration:
                _inputDec(ctx.verve, 'Amount (₹)', Icons.currency_rupee_rounded),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [500, 1000, 2000, 5000]
                .map((a) => ActionChip(
                      label: Text('+₹$a'),
                      onPressed: () => amtCtrl.text = '$a',
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ctx.verve.primary,
                foregroundColor: ctx.verve.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(VerveRadii.md),
                ),
              ),
              onPressed: () {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0) return;
                store.addFunds(amt);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Added ${formatInr(amt)} to Main Wallet')),
                );
              },
              child: const Text('Add Money'),
            ),
          ),
        ],
      ),
    ),
  );
}

void showVaultSheet(
    BuildContext context, VerveStore store, SavingsVault vault) {
  final amtCtrl = TextEditingController(text: '1000');
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => ListenableBuilder(
      listenable: store,
      builder: (_, _) {
        final p = ctx.verve;
        final live = store.vaults.firstWhere((v) => v.id == vault.id);
        return Padding(
          padding: EdgeInsets.fromLTRB(
              20, 18, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: p.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(VerveRadii.md),
                    ),
                    child: Icon(
                      live.icon,
                      color: live.useSecondaryTint ? p.secondary : p.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${live.fallbackName} Vault',
                            style: VerveType.titleLg(p.onSurface)),
                        Text('Earning 6.50% p.a. daily interest',
                            style: VerveType.bodySm(p.primary)),
                      ],
                    ),
                  ),
                  Text('${live.percent}%', style: VerveType.monoMd(p.primary)),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '${formatInr(live.balance, decimals: false)} of ${formatInr(live.target, decimals: false)} goal',
                style: VerveType.monoMd(p.onSurface),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: (live.balance / live.target).clamp(0, 1),
                  minHeight: 10,
                  backgroundColor: p.surfaceContainer,
                  color: live.useSecondaryTint ? p.secondaryContainer : p.primary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                style: VerveType.monoLg(p.onSurface),
                decoration:
                    _inputDec(p, 'Amount (₹)', Icons.currency_rupee_rounded),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                        final ok = store.withdrawFromVault(live.id, amt);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok
                                ? 'Withdrew ${formatInr(amt)} to Wallet'
                                : 'Exceeds vault balance'),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(VerveRadii.md)),
                      ),
                      child: const Text('Withdraw'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                        final ok = store.depositToVault(live.id, amt);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok
                                ? 'Added ${formatInr(amt)} to ${live.fallbackName}'
                                : 'Insufficient wallet balance'),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: p.primary,
                        foregroundColor: p.onPrimary,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(VerveRadii.md)),
                      ),
                      child: const Text('Deposit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}

void showAllActivitySheet(BuildContext context, VerveStore store) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, sc) {
        final p = ctx.verve;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('All Activity', style: VerveType.titleLg(p.onSurface)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: sc,
                  itemCount: store.transactions.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: p.outlineVariant),
                  itemBuilder: (_, i) =>
                      LedgerTile(tx: store.transactions[i]),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

void showPerkDetailSheet(
    BuildContext context, VerveStore store, LocalPerk perk) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (ctx) {
      final p = ctx.verve;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                VerveAvatar(
                  initials: perk.initials,
                  icon: perk.icon,
                  size: 48,
                  backgroundColor: perk.isSuccessBadge
                      ? p.primary
                      : p.secondaryContainer,
                  foregroundColor: perk.isSuccessBadge
                      ? p.onPrimary
                      : p.onSecondaryContainer,
                  showBorder: false,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(perk.merchantName,
                          style: VerveType.titleLg(p.onSurface)),
                      Text(perk.subtitle,
                          style: VerveType.bodySm(p.onSurfaceVariant)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: perk.isSuccessBadge
                        ? p.successContainer
                        : p.secondaryContainer,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    perk.badge,
                    style: VerveType.labelSm(perk.isSuccessBadge
                        ? p.onSuccessContainer
                        : p.onSecondaryContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(perk.description, style: VerveType.bodyMd(p.onSurfaceVariant)),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: p.primary,
                  foregroundColor: p.onPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(VerveRadii.md)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  showSendUpiSheet(
                    context,
                    store,
                    prefillName: perk.merchantName,
                    prefillUpi: perk.upiId,
                    prefillAmount: (perk.defaultAmount - perk.flatDiscount)
                        .clamp(1, 50000),
                    prefillNote: perk.flatDiscount > 0
                        ? '${perk.merchantName} (₹${perk.flatDiscount.toInt()} off)'
                        : perk.merchantName,
                    chatId: perk.id == 'perk_cp' ? 'chaipoint' : null,
                    cashbackRate: perk.cashbackRate,
                    isMerchant: true,
                  );
                },
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                label: Text('Pay ${perk.merchantName}'),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class LedgerTile extends StatelessWidget {
  const LedgerTile({super.key, required this.tx});

  final LedgerTx tx;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          VerveAvatar(
            assetPath: tx.avatarAsset,
            initials: tx.initials,
            icon: tx.icon,
            size: 40,
            backgroundColor:
                tx.initials != null ? p.primary : p.surfaceContainer,
            foregroundColor:
                tx.initials != null ? p.onPrimary : p.onSurface,
            showBorder: tx.avatarAsset != null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VerveType.titleMd(p.onSurface),
                ),
                Text(
                  tx.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VerveType.bodySm(p.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            tx.isCredit
                ? formatInr(tx.amount, showPlus: true)
                : formatInr(-tx.amount),
            style: VerveType.monoMd(tx.isCredit ? p.success : p.onSurface),
          ),
        ],
      ),
    );
  }
}

InputDecoration _inputDec(VervePalette p, String hint, IconData icon) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, color: p.onSurfaceVariant, size: 20),
    filled: true,
    fillColor: p.surfaceContainerLow,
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
  );
}
