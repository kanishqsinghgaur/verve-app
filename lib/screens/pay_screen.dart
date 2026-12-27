import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/verve_i18n.dart';
import '../state/verve_store.dart';
import '../theme/verve_theme.dart';
import '../widgets/payment_sheets.dart';
import '../widgets/verve_widgets.dart';

class PayScreen extends StatefulWidget {
  const PayScreen({super.key, required this.store});

  final VerveStore store;

  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  bool _showCardDetails = false;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final store = widget.store;
    final lang = store.langCode;

    return Column(
      children: [
        VerveTopBar(store: store, title: VerveI18n.tr(lang, 'payTitle')),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // Hero Wallet & RuPay Virtual Card
              InkWell(
                onTap: () =>
                    setState(() => _showCardDetails = !_showCardDetails),
                borderRadius: BorderRadius.circular(VerveRadii.lg),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: p.isDark ? p.primaryContainer : p.primary,
                    borderRadius: BorderRadius.circular(VerveRadii.lg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'UPI · ${VerveStore.userUpi}',
                                  style: VerveType.labelMd(
                                      p.onPrimaryContainer),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  store.hideBalance
                                      ? '₹••••••'
                                      : formatInr(store.walletBalance),
                                  style:
                                      VerveType.displayLgMobile(Colors.white),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: p.isDark
                                  ? Colors.black.withValues(alpha: 0.25)
                                  : p.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(VerveRadii.sm),
                            ),
                            child: Text(
                              'RuPay •• ${VerveStore.cardLast4}',
                              style: VerveType.monoSm(Colors.white),
                            ),
                          ),
                        ],
                      ),
                      if (_showCardDetails) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(VerveRadii.md),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      VerveStore.fullCardNumber,
                                      style: VerveType.monoMd(Colors.white),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'EXP ${VerveStore.cardExpiry}  ·  CVV 842',
                                      style: VerveType.monoSm(
                                          p.onPrimaryContainer),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Clipboard.setData(const ClipboardData(
                                      text: VerveStore.fullCardNumber));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('RuPay card number copied')),
                                  );
                                },
                                icon: const Icon(Icons.copy_rounded,
                                    color: Colors.white, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Divider(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.16)),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  VerveI18n.tr(lang, 'monthlyCashback'),
                                  style: VerveType.labelSm(
                                      p.onPrimaryContainer),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  formatInr(store.monthlyCashback,
                                      showPlus: true),
                                  style: VerveType.monoMd(Colors.white),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () => showAddFundsSheet(context, store),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF00443E),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(VerveRadii.md),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(
                              VerveI18n.tr(lang, 'addFunds'),
                              style: VerveType.labelMd(const Color(0xFF00443E)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Quick Pay Actions
              Row(
                children: [
                  _QuickAction(
                    icon: Icons.qr_code_scanner_rounded,
                    label: VerveI18n.tr(lang, 'scanUpi'),
                    circleBg: p.surfaceContainerLow,
                    iconColor: p.primary,
                    onTap: () => showQrSheet(context, store),
                  ),
                  const SizedBox(width: 8),
                  _QuickAction(
                    icon: Icons.send_rounded,
                    label: VerveI18n.tr(lang, 'toBank'),
                    circleBg: p.surfaceContainerLow,
                    iconColor: p.primary,
                    onTap: () => showSendUpiSheet(context, store),
                  ),
                  const SizedBox(width: 8),
                  _QuickAction(
                    icon: Icons.redeem_rounded,
                    label: VerveI18n.tr(lang, 'shagun'),
                    circleBg: p.secondaryContainer,
                    iconColor: p.onSecondaryContainer,
                    onTap: () => showSendShagunSheet(context, store),
                  ),
                  const SizedBox(width: 8),
                  _QuickAction(
                    icon: Icons.call_received_rounded,
                    label: VerveI18n.tr(lang, 'request'),
                    circleBg: p.surfaceContainerLow,
                    iconColor: p.primary,
                    onTap: () => showRequestMoneySheet(context, store),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Savings Vaults
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(VerveI18n.tr(lang, 'savingsVaults'),
                      style: VerveType.titleLg(p.onSurface)),
                  Text('6.50% p.a.', style: VerveType.labelSm(p.primary)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(store.vaults.length, (i) {
                  final v = store.vaults[i];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          left: i == 0 ? 0 : 6, right: i == 0 ? 6 : 0),
                      child: InkWell(
                        onTap: () => showVaultSheet(context, store, v),
                        borderRadius: BorderRadius.circular(VerveRadii.lg),
                        child: Container(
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(
                                    v.icon,
                                    size: 20,
                                    color: v.useSecondaryTint
                                        ? p.secondary
                                        : p.primary,
                                  ),
                                  Text(
                                    '${v.percent}%',
                                    style:
                                        VerveType.labelSm(p.onSurfaceVariant),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                VerveI18n.tr(lang, v.i18nKey),
                                style: VerveType.titleMd(p.onSurface),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatInr(v.balance, decimals: false),
                                style: VerveType.monoMd(
                                  v.useSecondaryTint ? p.onSurface : p.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              // Recent Activity Ledger
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(VerveI18n.tr(lang, 'recentActivity'),
                      style: VerveType.titleLg(p.onSurface)),
                  TextButton(
                    onPressed: () => showAllActivitySheet(context, store),
                    child: Text(
                      VerveI18n.tr(lang, 'seeAll'),
                      style: VerveType.labelMd(p.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                decoration: BoxDecoration(
                  color: p.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(VerveRadii.lg),
                  border: Border.all(color: p.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: List.generate(
                    store.transactions.take(4).length,
                    (i) => Column(
                      children: [
                        if (i > 0) Divider(height: 1, color: p.outlineVariant),
                        LedgerTile(tx: store.transactions[i]),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.circleBg,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color circleBg;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VerveRadii.md),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: p.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(VerveRadii.md),
            border: Border.all(color: p.outlineVariant),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: circleBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VerveType.labelSm(p.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
