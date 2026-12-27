import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/verve_i18n.dart';
import '../state/verve_store.dart';
import '../theme/verve_theme.dart';
import 'payment_sheets.dart';

class VerveAvatar extends StatelessWidget {
  const VerveAvatar({
    super.key,
    this.assetPath,
    this.initials,
    this.icon,
    this.size = 40,
    this.backgroundColor,
    this.foregroundColor,
    this.showBorder = true,
  });

  final String? assetPath;
  final String? initials;
  final IconData? icon;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    Widget inner;
    if (assetPath != null) {
      inner = Image.asset(
        assetPath!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Center(
          child: Text(
            initials ?? 'V',
            style: VerveType.labelMd(foregroundColor ?? p.onSurface),
          ),
        ),
      );
    } else if (initials != null) {
      inner = Container(
        color: backgroundColor ?? p.primary,
        alignment: Alignment.center,
        child: Text(
          initials!,
          style: VerveType.labelMd(foregroundColor ?? p.onPrimary),
        ),
      );
    } else {
      inner = Container(
        color: backgroundColor ?? p.surfaceContainer,
        alignment: Alignment.center,
        child: Icon(
          icon ?? Icons.person_rounded,
          size: size * 0.48,
          color: foregroundColor ?? p.onSurface,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: p.surfaceContainer,
        border: showBorder
            ? Border.all(color: p.outlineVariant, width: 1)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: inner,
    );
  }
}

class VerveTopBar extends StatelessWidget implements PreferredSizeWidget {
  const VerveTopBar({
    super.key,
    required this.store,
    required this.title,
    this.showBalancePill = false,
  });

  final VerveStore store;
  final String title;
  final bool showBalancePill;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final langMeta = VerveI18n.metaFor(store.langCode);

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.outlineVariant, width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => showProfileSheet(context, store),
                  child: const VerveAvatar(
                    assetPath: VerveStore.userAvatar,
                    initials: 'AM',
                    size: 40,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VerveType.headlineMd(p.onSurface),
                  ),
                ),
                if (showBalancePill) ...[
                  _BalancePill(store: store),
                  const SizedBox(width: 6),
                ],
                _PillButton(
                  onTap: () => showLanguageSheet(context, store),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.translate_rounded, size: 17, color: p.primary),
                      const SizedBox(width: 4),
                      Text(
                        langMeta.short,
                        style: VerveType.labelSm(p.onSurface),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => showQrSheet(context, store),
                  borderRadius: BorderRadius.circular(VerveRadii.full),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: p.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(color: p.outlineVariant),
                    ),
                    child: Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 20,
                      color: p.onSurface,
                    ),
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

class _BalancePill extends StatelessWidget {
  const _BalancePill({required this.store});

  final VerveStore store;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    return InkWell(
      onTap: store.toggleBalanceVisibility,
      borderRadius: BorderRadius.circular(VerveRadii.full),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: p.surfaceContainerLow,
          borderRadius: BorderRadius.circular(VerveRadii.full),
          border: Border.all(color: p.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance_wallet_rounded, size: 15, color: p.primary),
            const SizedBox(width: 5),
            Text(
              store.hideBalance
                  ? '••••••'
                  : formatInr(store.walletBalance, decimals: false),
              style: VerveType.monoMd(p.onSurface).copyWith(fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VerveRadii.full),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: p.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(VerveRadii.full),
          border: Border.all(color: p.outlineVariant),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class VerveBottomNav extends StatelessWidget {
  const VerveBottomNav({
    super.key,
    required this.store,
  });

  final VerveStore store;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final items = [
      (
        icon: Icons.chat_bubble_outline_rounded,
        activeIcon: Icons.chat_bubble_rounded,
        label: VerveI18n.tr(store.langCode, 'navChats'),
        badge: store.totalUnreadChats + store.pendingRequestCount,
      ),
      (
        icon: Icons.account_balance_wallet_outlined,
        activeIcon: Icons.account_balance_wallet_rounded,
        label: VerveI18n.tr(store.langCode, 'navPay'),
        badge: 0,
      ),
      (
        icon: Icons.photo_library_outlined,
        activeIcon: Icons.photo_library_rounded,
        label: VerveI18n.tr(store.langCode, 'navFeed'),
        badge: 0,
      ),
      (
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
        label: VerveI18n.tr(store.langCode, 'navDiscover'),
        badge: 0,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: p.surfaceContainerLowest,
        border: Border(top: BorderSide(color: p.outlineVariant, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final selected = store.currentTabIndex == i;
              final color = selected ? p.primary : p.onSurfaceVariant;
              return Expanded(
                child: InkWell(
                  onTap: () => store.setTab(i),
                  borderRadius: BorderRadius.circular(VerveRadii.md),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              selected ? item.activeIcon : item.icon,
                              size: 22,
                              color: color,
                            ),
                            if (item.badge > 0)
                              Positioned(
                                right: -7,
                                top: -4,
                                child: Container(
                                  constraints: const BoxConstraints(minWidth: 16),
                                  height: 16,
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: p.secondaryContainer,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${item.badge}',
                                    style: VerveType.labelSm(p.onSecondaryContainer)
                                        .copyWith(fontSize: 10),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VerveType.labelSm(color),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

void showLanguageSheet(BuildContext context, VerveStore store) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _LanguagePickerSheet(store: store),
  );
}

class _LanguagePickerSheet extends StatefulWidget {
  const _LanguagePickerSheet({required this.store});

  final VerveStore store;

  @override
  State<_LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<_LanguagePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final store = widget.store;
    final q = _query.trim().toLowerCase();

    List<VerveLang> filter(List<VerveLang> src) {
      if (q.isEmpty) return src;
      return src
          .where((l) =>
              l.englishName.toLowerCase().contains(q) ||
              l.nativeName.toLowerCase().contains(q))
          .toList();
    }

    final popular = filter(VerveI18n.popularLangs);
    final indian = filter(VerveI18n.indianLangs);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, scrollController) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        VerveI18n.tr(store.langCode, 'chooseLanguage'),
                        style: VerveType.titleLg(p.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        VerveI18n.tr(store.langCode, 'chooseLanguageSub'),
                        style: VerveType.bodySm(p.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(
                    backgroundColor: p.surfaceContainerLow,
                    side: BorderSide(color: p.outlineVariant),
                  ),
                  icon: Icon(Icons.close_rounded, color: p.onSurface),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: p.onSurfaceVariant),
                hintText: 'Search language...',
                filled: true,
                fillColor: p.surfaceContainerLow,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(VerveRadii.md),
                  borderSide: BorderSide(color: p.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(VerveRadii.md),
                  borderSide: BorderSide(color: p.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                controller: scrollController,
                children: [
                  if (popular.isNotEmpty) ...[
                    Text('Most Popular',
                        style: VerveType.labelSm(p.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    _LangGrid(
                      langs: popular,
                      selectedCode: store.langCode,
                      onPick: (code) {
                        store.setLanguage(code);
                        Navigator.pop(context);
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (indian.isNotEmpty) ...[
                    Text('All 22 Indian Languages',
                        style: VerveType.labelSm(p.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    _LangGrid(
                      langs: indian,
                      selectedCode: store.langCode,
                      onPick: (code) {
                        store.setLanguage(code);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangGrid extends StatelessWidget {
  const _LangGrid({
    required this.langs,
    required this.selectedCode,
    required this.onPick,
  });

  final List<VerveLang> langs;
  final String selectedCode;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: langs.map((l) {
        final active = l.code == selectedCode;
        return LayoutBuilder(
          builder: (ctx, _) {
            final width = (MediaQuery.sizeOf(ctx).width - 48) / 2;
            return InkWell(
              onTap: () => onPick(l.code),
              borderRadius: BorderRadius.circular(VerveRadii.md),
              child: Container(
                width: width,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: active ? p.primary : p.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(VerveRadii.md),
                  border: Border.all(
                    color: active ? p.primary : p.outlineVariant,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.nativeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VerveType.titleMd(
                          active ? p.onPrimary : p.onSurface),
                    ),
                    Text(
                      l.englishName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VerveType.bodySm(
                        (active ? p.onPrimary : p.onSurfaceVariant)
                            .withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}

void showProfileSheet(BuildContext context, VerveStore store) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (ctx) {
      return ListenableBuilder(
        listenable: store,
        builder: (_, _) {
          final p = ctx.verve;
          final langMeta = VerveI18n.metaFor(store.langCode);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const VerveAvatar(
                      assetPath: VerveStore.userAvatar,
                      initials: 'AM',
                      size: 56,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(VerveStore.userName,
                              style: VerveType.titleLg(p.onSurface)),
                          const SizedBox(height: 2),
                          Text('UPI · ${VerveStore.userUpi}',
                              style: VerveType.monoSm(p.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(
                            const ClipboardData(text: VerveStore.userUpi));
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Copied aarav@verve to clipboard')),
                        );
                      },
                      icon: Icon(Icons.copy_rounded, color: p.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: p.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(VerveRadii.lg),
                    border: Border.all(color: p.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: store.isDarkMode,
                        onChanged: (_) => store.toggleDarkMode(),
                        secondary: Icon(
                          store.isDarkMode
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: p.primary,
                        ),
                        title: Text('Dark Mode',
                            style: VerveType.titleMd(p.onSurface)),
                        subtitle: Text(
                          store.isDarkMode
                              ? 'Deep Pine & Teal Mint'
                              : 'Warm Ivory & Peacock Teal',
                          style: VerveType.bodySm(p.onSurfaceVariant),
                        ),
                      ),
                      Divider(height: 1, color: p.outlineVariant),
                      ListTile(
                        leading: Icon(Icons.translate_rounded, color: p.primary),
                        title: Text('App Language',
                            style: VerveType.titleMd(p.onSurface)),
                        subtitle: Text(
                          '${langMeta.nativeName} (${langMeta.englishName})',
                          style: VerveType.bodySm(p.onSurfaceVariant),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.pop(ctx);
                          showLanguageSheet(context, store);
                        },
                      ),
                      Divider(height: 1, color: p.outlineVariant),
                      ListTile(
                        leading: Icon(Icons.qr_code_2_rounded, color: p.primary),
                        title: Text('My Verve QR',
                            style: VerveType.titleMd(p.onSurface)),
                        subtitle: Text(
                          'Show QR to receive instant UPI',
                          style: VerveType.bodySm(p.onSurfaceVariant),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.pop(ctx);
                          showQrSheet(context, store, initialTab: 1);
                        },
                      ),
                      Divider(height: 1, color: p.outlineVariant),
                      ListTile(
                        leading: Icon(Icons.refresh_rounded, color: p.secondary),
                        title: Text('Reset Demo Data',
                            style: VerveType.titleMd(p.onSurface)),
                        subtitle: Text(
                          'Restore initial ₹18,450.00 balance & gifts',
                          style: VerveType.bodySm(p.onSurfaceVariant),
                        ),
                        onTap: () {
                          store.resetDemo();
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Demo wallet & chats reset')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

void showQrSheet(BuildContext context, VerveStore store, {int initialTab = 0}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _QrScannerSheet(store: store, initialTab: initialTab),
  );
}

class _QrScannerSheet extends StatefulWidget {
  const _QrScannerSheet({required this.store, required this.initialTab});

  final VerveStore store;
  final int initialTab;

  @override
  State<_QrScannerSheet> createState() => _QrScannerSheetState();
}

class _QrScannerSheetState extends State<_QrScannerSheet> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final store = widget.store;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _tab == 0 ? 'Scan UPI QR' : 'My Verve QR',
                  style: VerveType.titleLg(p.onSurface),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: p.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: p.surfaceContainer,
              borderRadius: BorderRadius.circular(VerveRadii.md),
            ),
            child: Row(
              children: [
                _segTab(context, 0, 'Scan QR'),
                _segTab(context, 1, 'My QR'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_tab == 0) ...[
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF0E1B19),
                borderRadius: BorderRadius.circular(VerveRadii.lg),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 156,
                    height: 156,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF5EEAD4),
                        width: 2.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.qr_code_scanner_rounded,
                            color: Color(0xFF5EEAD4), size: 52),
                        const SizedBox(height: 8),
                        Text(
                          'Align merchant QR',
                          style: VerveType.bodySm(Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Demo Quick Scan',
                  style: VerveType.labelSm(p.onSurfaceVariant)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _quickScanBtn(
                    context,
                    'Chai Point',
                    '5% back',
                    () {
                      Navigator.pop(context);
                      showSendUpiSheet(
                        context,
                        store,
                        prefillName: 'Chai Point',
                        prefillUpi: 'chaipoint@vervepay',
                        prefillAmount: 95,
                        prefillNote: 'Masala Chai & Samosa',
                        chatId: 'chaipoint',
                        cashbackRate: 0.05,
                        isMerchant: true,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickScanBtn(
                    context,
                    'Banjara Kitchen',
                    '₹100 off',
                    () {
                      Navigator.pop(context);
                      showSendUpiSheet(
                        context,
                        store,
                        prefillName: 'Banjara Kitchen',
                        prefillUpi: 'banjara@vervepay',
                        prefillAmount: 550,
                        prefillNote: 'Dining (₹100 perk applied)',
                        isMerchant: true,
                      );
                    },
                  ),
                ),
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(VerveRadii.lg),
                border: Border.all(color: p.outlineVariant),
              ),
              child: Column(
                children: [
                  const VerveAvatar(
                    assetPath: VerveStore.userAvatar,
                    initials: 'AM',
                    size: 52,
                  ),
                  const SizedBox(height: 8),
                  Text(VerveStore.userName,
                      style: VerveType.titleMd(p.onSurface)),
                  Text(VerveStore.userUpi,
                      style: VerveType.monoSm(p.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.outlineVariant),
                    ),
                    child: CustomPaint(
                      size: const Size(180, 180),
                      painter: _FakeQrPainter(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                          const ClipboardData(text: VerveStore.userUpi));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('UPI ID copied')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy UPI ID'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _segTab(BuildContext context, int idx, String label) {
    final p = context.verve;
    final active = _tab == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = idx),
        borderRadius: BorderRadius.circular(VerveRadii.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? p.surfaceContainerLowest : Colors.transparent,
            borderRadius: BorderRadius.circular(VerveRadii.sm),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: VerveType.labelLg(active ? p.onSurface : p.onSurfaceVariant),
          ),
        ),
      ),
    );
  }

  Widget _quickScanBtn(
      BuildContext context, String name, String perk, VoidCallback onTap) {
    final p = context.verve;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VerveRadii.md),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.surfaceContainerLow,
          borderRadius: BorderRadius.circular(VerveRadii.md),
          border: Border.all(color: p.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: VerveType.titleMd(p.onSurface)),
            const SizedBox(height: 2),
            Text(perk, style: VerveType.labelSm(p.success)),
          ],
        ),
      ),
    );
  }
}

/// Deterministic stylized QR matrix painted natively so zero plugins are needed.
class _FakeQrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const n = 21;
    final cell = size.width / n;
    final dark = Paint()..color = const Color(0xFF00443E);
    final accent = Paint()..color = const Color(0xFFF59E0B);

    void drawFinder(int gx, int gy) {
      for (int y = 0; y < 7; y++) {
        for (int x = 0; x < 7; x++) {
          final isBorder = x == 0 || y == 0 || x == 6 || y == 6;
          final isCore = x >= 2 && x <= 4 && y >= 2 && y <= 4;
          if (isBorder || isCore) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH((gx + x) * cell, (gy + y) * cell, cell * 0.92, cell * 0.92),
                const Radius.circular(1.4),
              ),
              dark,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(14, 0);
    drawFinder(0, 14);

    for (int y = 0; y < n; y++) {
      for (int x = 0; x < n; x++) {
        final inTopLeft = x < 8 && y < 8;
        final inTopRight = x >= 13 && y < 8;
        final inBottomLeft = x < 8 && y >= 13;
        final inCenter = x >= 8 && x <= 12 && y >= 8 && y <= 12;
        if (inTopLeft || inTopRight || inBottomLeft || inCenter) continue;
        final hash = (x * 37 + y * 17 + x * y * 7) % 11;
        if (hash < 6) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x * cell, y * cell, cell * 0.88, cell * 0.88),
              const Radius.circular(1.4),
            ),
            dark,
          );
        }
      }
    }

    // Marigold center emblem
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8.3 * cell, 8.3 * cell, 4.4 * cell, 4.4 * cell),
        const Radius.circular(8),
      ),
      dark,
    );
    canvas.drawCircle(
      Offset(10.5 * cell, 10.5 * cell),
      1.15 * cell,
      accent,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
