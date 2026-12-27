import 'package:material_ui/material_ui.dart';

import '../l10n/verve_i18n.dart';
import '../state/verve_store.dart';
import '../theme/verve_theme.dart';
import '../widgets/payment_sheets.dart';
import '../widgets/verve_widgets.dart';
import 'chat_thread_screen.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key, required this.store});

  final VerveStore store;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final lang = store.langCode;

    return Column(
      children: [
        VerveTopBar(store: store, title: VerveI18n.tr(lang, 'navDiscover')),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // Local Merchant Perks
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(VerveI18n.tr(lang, 'localPerks'),
                      style: VerveType.titleLg(p.onSurface)),
                  TextButton(
                    onPressed: () => store.setTab(1),
                    child: Text(
                      VerveI18n.tr(lang, 'payWithUpi'),
                      style: VerveType.labelMd(p.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(store.perks.length, (i) {
                  final perk = store.perks[i];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          left: i == 0 ? 0 : 6, right: i == 0 ? 6 : 0),
                      child: InkWell(
                        onTap: () => showPerkDetailSheet(context, store, perk),
                        borderRadius: BorderRadius.circular(VerveRadii.lg),
                        child: Container(
                          padding: const EdgeInsets.all(14),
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
                                  VerveAvatar(
                                    initials: perk.initials,
                                    icon: perk.icon,
                                    size: 32,
                                    backgroundColor: perk.isSuccessBadge
                                        ? p.primary
                                        : p.secondaryContainer,
                                    foregroundColor: perk.isSuccessBadge
                                        ? p.onPrimary
                                        : p.onSecondaryContainer,
                                    showBorder: false,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: perk.isSuccessBadge
                                          ? p.successContainer
                                          : p.secondaryContainer,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      perk.badge,
                                      style: VerveType.labelSm(
                                        perk.isSuccessBadge
                                            ? p.onSuccessContainer
                                            : p.onSecondaryContainer,
                                      ).copyWith(fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                perk.merchantName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VerveType.titleMd(p.onSurface),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                perk.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VerveType.bodySm(p.onSurfaceVariant),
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
              // Moments Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(VerveI18n.tr(lang, 'moments'),
                      style: VerveType.titleLg(p.onSurface)),
                  Text(VerveI18n.tr(lang, 'friends'),
                      style: VerveType.labelSm(p.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 12),
              // Friend Moments
              ...store.moments.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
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
                          children: [
                            VerveAvatar(assetPath: m.avatarAsset, size: 40),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.author,
                                      style: VerveType.titleMd(p.onSurface)),
                                  Text(m.meta,
                                      style: VerveType.bodySm(
                                          p.onSurfaceVariant)),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ChatThreadScreen(
                                    store: store,
                                    chatId: m.chatId,
                                  ),
                                ),
                              ),
                              borderRadius: BorderRadius.circular(99),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: p.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  'Message',
                                  style: VerveType.labelSm(p.primary),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(VerveRadii.md),
                          child: AspectRatio(
                            aspectRatio: 16 / 10,
                            child: Image.asset(
                              m.photoAsset,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(m.caption, style: VerveType.bodyMd(p.onSurface)),
                        const SizedBox(height: 12),
                        Divider(height: 1, color: p.outlineVariant),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            InkWell(
                              onTap: () => store.toggleLikeMoment(m.id),
                              borderRadius: BorderRadius.circular(8),
                              child: Row(
                                children: [
                                  Icon(
                                    m.isLiked
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 18,
                                    color: m.isLiked
                                        ? p.primary
                                        : p.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${m.likes}',
                                    style: VerveType.monoSm(
                                      m.isLiked
                                          ? p.primary
                                          : p.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 18),
                            InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ChatThreadScreen(
                                    store: store,
                                    chatId: m.chatId,
                                  ),
                                ),
                              ),
                              borderRadius: BorderRadius.circular(8),
                              child: Row(
                                children: [
                                  Icon(Icons.chat_bubble_outline_rounded,
                                      size: 18, color: p.onSurfaceVariant),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${m.commentCount}',
                                    style:
                                        VerveType.monoSm(p.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Text(
                              m.statusLabel,
                              style: VerveType.labelSm(
                                m.statusIsSuccess
                                    ? p.success
                                    : p.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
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
