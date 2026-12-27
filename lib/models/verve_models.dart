import 'package:material_ui/material_ui.dart';

enum MessageKind { text, transfer, shagun }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.kind,
    required this.isMe,
    required this.timestamp,
    this.text = '',
    this.title,
    this.subtitle,
    this.amount,
    this.claimed = false,
  });

  final String id;
  final MessageKind kind;
  final bool isMe;
  final String timestamp;
  final String text;
  final String? title;
  final String? subtitle;
  final double? amount;
  bool claimed;
}

class ChatThread {
  ChatThread({
    required this.id,
    required this.name,
    required this.upiId,
    required this.subtitle,
    required this.timeLabel,
    this.avatarAsset,
    this.initials,
    this.isMerchant = false,
    this.isOnline = false,
    this.badgeText,
    this.badgeIsSuccess = false,
    this.badgeIsShagun = false,
    this.unreadCount = 0,
    required this.messages,
  });

  final String id;
  final String name;
  final String upiId;
  String subtitle;
  String timeLabel;
  final String? avatarAsset;
  final String? initials;
  final bool isMerchant;
  final bool isOnline;
  String? badgeText;
  bool badgeIsSuccess;
  bool badgeIsShagun;
  int unreadCount;
  final List<ChatMessage> messages;
}

enum RequestKind { pay, shagunGift }

class PaymentRequestItem {
  PaymentRequestItem({
    required this.id,
    required this.chatId,
    required this.senderName,
    required this.avatarAsset,
    required this.subtitle,
    required this.amount,
    required this.kind,
    this.resolved = false,
  });

  final String id;
  final String chatId;
  final String senderName;
  final String avatarAsset;
  final String subtitle;
  final double amount;
  final RequestKind kind;
  bool resolved;
}

class LedgerTx {
  LedgerTx({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    this.avatarAsset,
    this.initials,
    this.icon,
    this.cashback = 0,
  });

  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final bool isCredit;
  final String? avatarAsset;
  final String? initials;
  final IconData? icon;
  final double cashback;
}

class SavingsVault {
  SavingsVault({
    required this.id,
    required this.i18nKey,
    required this.fallbackName,
    required this.balance,
    required this.target,
    required this.icon,
    required this.useSecondaryTint,
  });

  final String id;
  final String i18nKey;
  final String fallbackName;
  double balance;
  final double target;
  final IconData icon;
  final bool useSecondaryTint;

  int get percent => target <= 0 ? 0 : ((balance / target) * 100).round().clamp(0, 100);
}

class PostComment {
  const PostComment({
    required this.author,
    required this.text,
    required this.time,
  });

  final String author;
  final String text;
  final String time;
}

class FeedPost {
  FeedPost({
    required this.id,
    required this.chatId,
    required this.author,
    required this.avatarAsset,
    required this.location,
    required this.mediaAsset,
    required this.caption,
    required this.meta,
    required this.likes,
    required this.comments,
    this.verified = false,
    this.isFollowing = false,
    this.isLiked = false,
    this.isSaved = false,
  });

  final String id;
  final String chatId;
  final String author;
  final String avatarAsset;
  final String location;
  final String mediaAsset;
  final String caption;
  final String meta;
  int likes;
  final List<PostComment> comments;
  final bool verified;
  bool isFollowing;
  bool isLiked;
  bool isSaved;
}

class StoryItem {
  StoryItem({
    required this.id,
    required this.name,
    required this.avatarAsset,
    required this.photoAsset,
    required this.caption,
    required this.timeAgo,
    this.isSelf = false,
    this.hasUnseen = true,
    this.useSecondaryRing = true,
  });

  final String id;
  final String name;
  final String avatarAsset;
  final String photoAsset;
  String caption;
  final String timeAgo;
  final bool isSelf;
  bool hasUnseen;
  final bool useSecondaryRing;
}

class LocalPerk {
  const LocalPerk({
    required this.id,
    required this.merchantName,
    required this.upiId,
    required this.badge,
    required this.subtitle,
    required this.description,
    this.initials,
    this.icon,
    this.isSuccessBadge = true,
    this.defaultAmount = 120,
    this.cashbackRate = 0.05,
    this.flatDiscount = 0,
  });

  final String id;
  final String merchantName;
  final String upiId;
  final String badge;
  final String subtitle;
  final String description;
  final String? initials;
  final IconData? icon;
  final bool isSuccessBadge;
  final double defaultAmount;
  final double cashbackRate;
  final double flatDiscount;
}

class MomentItem {
  MomentItem({
    required this.id,
    required this.chatId,
    required this.author,
    required this.avatarAsset,
    required this.meta,
    required this.photoAsset,
    required this.caption,
    required this.likes,
    required this.commentCount,
    required this.statusLabel,
    this.statusIsSuccess = false,
    this.isLiked = false,
  });

  final String id;
  final String chatId;
  final String author;
  final String avatarAsset;
  final String meta;
  final String photoAsset;
  final String caption;
  int likes;
  final int commentCount;
  final String statusLabel;
  final bool statusIsSuccess;
  bool isLiked;
}
