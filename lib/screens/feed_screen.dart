import 'package:material_ui/material_ui.dart';

import '../l10n/verve_i18n.dart';
import '../models/verve_models.dart';
import '../state/verve_store.dart';
import '../theme/verve_theme.dart';
import '../widgets/payment_sheets.dart';
import '../widgets/verve_widgets.dart';
import 'chat_thread_screen.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key, required this.store});

  final VerveStore store;

  void _openStory(BuildContext context, StoryItem story) {
    store.markStorySeen(story.id);
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (ctx) => _StoryViewerDialog(store: store, story: story),
    );
  }

  void _openComments(BuildContext context, FeedPost post) {
    final ctrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => ListenableBuilder(
        listenable: store,
        builder: (_, _) {
          final p = ctx.verve;
          final live = store.feedPosts.firstWhere((x) => x.id == post.id);
          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 18, 20, MediaQuery.viewInsetsOf(ctx).bottom + 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Comments (${live.comments.length})',
                    style: VerveType.titleLg(p.onSurface)),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: live.comments.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final c = live.comments[i];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(c.author,
                                  style: VerveType.labelLg(p.onSurface)),
                              const SizedBox(width: 8),
                              Text(c.time,
                                  style: VerveType.bodySm(p.onSurfaceVariant)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(c.text, style: VerveType.bodyMd(p.onSurface)),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        decoration: InputDecoration(
                          hintText: 'Add a comment...',
                          filled: true,
                          fillColor: p.surfaceContainerLow,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(99),
                            borderSide: BorderSide(color: p.outlineVariant),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(99),
                            borderSide: BorderSide(color: p.outlineVariant),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () {
                        if (ctrl.text.trim().isEmpty) return;
                        store.addComment(live.id, ctrl.text);
                        ctrl.clear();
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: p.primary,
                        foregroundColor: p.onPrimary,
                      ),
                      icon: const Icon(Icons.arrow_upward_rounded),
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

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    final lang = store.langCode;

    return Column(
      children: [
        VerveTopBar(store: store, title: VerveI18n.tr(lang, 'navFeed')),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 24),
            children: [
              // Stories Tray
              SizedBox(
                height: 98,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: store.stories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (_, i) {
                    final st = store.stories[i];
                    final ringColor = st.isSelf
                        ? p.outlineVariant
                        : st.hasUnseen
                            ? (st.useSecondaryRing
                                ? p.secondaryContainer
                                : p.primary)
                            : p.outlineVariant;
                    return GestureDetector(
                      onTap: () => _openStory(context, st),
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 66,
                                height: 66,
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: ringColor,
                                    width: st.hasUnseen ? 2.4 : 1.5,
                                  ),
                                ),
                                child: VerveAvatar(
                                  assetPath: st.avatarAsset,
                                  size: 58,
                                  showBorder: false,
                                ),
                              ),
                              if (st.isSelf)
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: p.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: p.surface, width: 2),
                                    ),
                                    child: Icon(Icons.add_rounded,
                                        size: 13, color: p.onPrimary),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            st.isSelf
                                ? VerveI18n.tr(lang, 'yourStory')
                                : st.name,
                            style: VerveType.labelSm(
                              st.hasUnseen ? p.onSurface : p.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              // Posts
              ...store.feedPosts.map(
                (post) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(VerveRadii.lg),
                      border: Border.all(color: p.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              VerveAvatar(
                                  assetPath: post.avatarAsset, size: 40),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            post.author,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                VerveType.titleMd(p.onSurface),
                                          ),
                                        ),
                                        if (post.verified) ...[
                                          const SizedBox(width: 4),
                                          Icon(Icons.verified_rounded,
                                              size: 15, color: p.primary),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      post.location,
                                      style: VerveType.bodySm(
                                          p.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () => store.toggleFollow(post.id),
                                borderRadius: BorderRadius.circular(99),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: post.isFollowing
                                        ? p.surfaceContainer
                                        : p.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    VerveI18n.tr(
                                      lang,
                                      post.isFollowing ? 'following' : 'follow',
                                    ),
                                    style: VerveType.labelSm(
                                      post.isFollowing
                                          ? p.onSurfaceVariant
                                          : p.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Media
                        AspectRatio(
                          aspectRatio: 4 / 3,
                          child: Image.asset(
                            post.mediaAsset,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                        // Actions + Caption
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () => store.toggleLikePost(post.id),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4, horizontal: 2),
                                      child: Row(
                                        children: [
                                          Icon(
                                            post.isLiked
                                                ? Icons.favorite_rounded
                                                : Icons.favorite_border_rounded,
                                            size: 22,
                                            color: post.isLiked
                                                ? p.primary
                                                : p.onSurface,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '${post.likes}',
                                            style: VerveType.monoSm(
                                              post.isLiked
                                                  ? p.primary
                                                  : p.onSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  InkWell(
                                    onTap: () => _openComments(context, post),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4, horizontal: 2),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.chat_bubble_outline_rounded,
                                            size: 21,
                                            color: p.onSurface,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '${post.comments.length + (post.id == 'post1' ? 32 : 18)}',
                                            style: VerveType.monoSm(p.onSurface),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  InkWell(
                                    onTap: () => showSendShagunSheet(
                                      context,
                                      store,
                                      chatId: post.chatId,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.redeem_rounded,
                                        size: 21,
                                        color: p.secondary,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  InkWell(
                                    onTap: () => store.toggleSavePost(post.id),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Icon(
                                        post.isSaved
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_border_rounded,
                                        size: 22,
                                        color: post.isSaved
                                            ? p.primary
                                            : p.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              RichText(
                                text: TextSpan(
                                  style: VerveType.bodyMd(p.onSurface),
                                  children: [
                                    TextSpan(
                                      text: '${post.author}  ',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                    TextSpan(text: post.caption),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                post.meta,
                                style: VerveType.bodySm(p.onSurfaceVariant),
                              ),
                            ],
                          ),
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

class _StoryViewerDialog extends StatefulWidget {
  const _StoryViewerDialog({required this.store, required this.story});

  final VerveStore store;
  final StoryItem story;

  @override
  State<_StoryViewerDialog> createState() => _StoryViewerDialogState();
}

class _StoryViewerDialogState extends State<_StoryViewerDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.story;
    return Dialog.fullscreen(
      backgroundColor: const Color(0xFF0E1413),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(s.photoAsset, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.65),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.78),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: const LinearProgressIndicator(
                      value: 0.72,
                      minHeight: 3,
                      backgroundColor: Colors.white30,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      VerveAvatar(
                          assetPath: s.avatarAsset, size: 38, showBorder: false),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name, style: VerveType.titleMd(Colors.white)),
                          Text(s.timeAgo,
                              style: VerveType.bodySm(Colors.white70)),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(s.caption,
                      style: VerveType.titleLg(Colors.white)
                          .copyWith(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          style: VerveType.bodyMd(Colors.white),
                          decoration: InputDecoration(
                            hintText: s.isSelf
                                ? 'Update your story caption...'
                                : 'Reply to ${s.name}...',
                            hintStyle: VerveType.bodyMd(Colors.white60),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(99),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () {
                          final txt = _ctrl.text.trim();
                          if (txt.isEmpty) return;
                          if (s.isSelf) {
                            widget.store.updateMyStory(txt);
                            Navigator.pop(context);
                          } else {
                            final match = widget.store.chats
                                .where((c) => c.name.startsWith(s.name))
                                .firstOrNull;
                            if (match != null) {
                              widget.store.sendTextMessage(match.id, txt);
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ChatThreadScreen(
                                    store: widget.store,
                                    chatId: match.id,
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF59E0B),
                          foregroundColor: const Color(0xFF451A03),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
