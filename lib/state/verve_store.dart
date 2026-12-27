import 'package:material_ui/material_ui.dart';

import '../models/verve_models.dart';
import '../theme/verve_theme.dart';

class VerveStore extends ChangeNotifier {
  VerveStore() {
    _seed();
  }

  static const String userName = 'Aarav Mehta';
  static const String userUpi = 'aarav@verve';
  static const String userAvatar = 'assets/images/aarav.jpg';
  static const String cardLast4 = '4821';
  static const String fullCardNumber = '6521 8904 3312 4821';
  static const String cardExpiry = '09/29';

  late double walletBalance;
  late double monthlyCashback;
  bool hideBalance = false;
  bool isDarkMode = false;
  String langCode = 'en';
  int currentTabIndex = 0;

  late List<ChatThread> chats;
  late List<PaymentRequestItem> requests;
  late List<LedgerTx> transactions;
  late List<SavingsVault> vaults;
  late List<FeedPost> feedPosts;
  late List<StoryItem> stories;
  late List<LocalPerk> perks;
  late List<MomentItem> moments;

  int get pendingRequestCount => requests.where((r) => !r.resolved).length;
  int get totalUnreadChats =>
      chats.fold<int>(0, (sum, c) => sum + c.unreadCount);

  String _nowLabel() {
    final now = DateTime.now();
    final h12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final m = now.minute.toString().padLeft(2, '0');
    final suffix = now.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$m $suffix';
  }

  void _seed() {
    walletBalance = 18450.00;
    monthlyCashback = 248.00;
    hideBalance = false;

    chats = [
      ChatThread(
        id: 'ananya',
        name: 'Ananya Sharma',
        upiId: 'ananya@verve',
        subtitle: 'UPI split · Banjara Kitchen',
        timeLabel: '10:42 AM',
        avatarAsset: 'assets/images/ananya.jpg',
        isOnline: true,
        badgeText: '+₹420.00',
        badgeIsSuccess: true,
        messages: [
          ChatMessage(
            id: 'm1',
            kind: MessageKind.text,
            isMe: false,
            timestamp: '10:38 AM',
            text: 'Banjara Kitchen was amazing! Here is my half of the bill.',
          ),
          ChatMessage(
            id: 'm2',
            kind: MessageKind.text,
            isMe: true,
            timestamp: '10:40 AM',
            text: 'Got it! Let’s definitely go back next weekend.',
          ),
          ChatMessage(
            id: 'm3',
            kind: MessageKind.transfer,
            isMe: false,
            timestamp: '10:42 AM',
            title: 'Banjara Kitchen',
            subtitle: 'UPI transfer from Ananya Sharma',
            amount: 420.00,
          ),
          ChatMessage(
            id: 'm4',
            kind: MessageKind.shagun,
            isMe: false,
            timestamp: '10:44 AM',
            title: 'Happy Friday! Chai on me',
            subtitle: 'Claimed ₹101.00 into Main Wallet',
            amount: 101.00,
            claimed: false,
          ),
        ],
      ),
      ChatThread(
        id: 'rohan',
        name: 'Rohan Kapoor',
        upiId: 'rohan@verve',
        subtitle: 'Did you book the Goa train tickets?',
        timeLabel: '9:58 AM',
        avatarAsset: 'assets/images/rohan.jpg',
        isOnline: true,
        unreadCount: 2,
        messages: [
          ChatMessage(
            id: 'r1',
            kind: MessageKind.text,
            isMe: false,
            timestamp: '9:54 AM',
            text: 'Hey Aarav, we’re almost at ₹15k in the Goa Trip vault!',
          ),
          ChatMessage(
            id: 'r2',
            kind: MessageKind.text,
            isMe: false,
            timestamp: '9:58 AM',
            text: 'Did you book the Goa train tickets?',
          ),
        ],
      ),
      ChatThread(
        id: 'chaipoint',
        name: 'Chai Point',
        upiId: 'chaipoint@vervepay',
        subtitle: 'UPI Pay · +₹5.00 cashback',
        timeLabel: '9:15 AM',
        initials: 'CP',
        isMerchant: true,
        badgeText: '-₹95.00',
        messages: [
          ChatMessage(
            id: 'cp1',
            kind: MessageKind.transfer,
            isMe: true,
            timestamp: '9:15 AM',
            title: 'Chai Point · Indiranagar',
            subtitle: 'UPI QR · +₹5.00 cashback earned',
            amount: 95.00,
          ),
          ChatMessage(
            id: 'cp2',
            kind: MessageKind.text,
            isMe: false,
            timestamp: '9:15 AM',
            text: 'Thanks for visiting! Use Verve UPI on your next masala chai order for 5% instant cashback.',
          ),
        ],
      ),
      ChatThread(
        id: 'priya',
        name: 'Priya Nair',
        upiId: 'priya@verve',
        subtitle: 'Sent you a Shagun gift',
        timeLabel: 'Yesterday',
        avatarAsset: 'assets/images/priya.jpg',
        isOnline: false,
        badgeIsShagun: true,
        messages: [
          ChatMessage(
            id: 'p1',
            kind: MessageKind.text,
            isMe: false,
            timestamp: 'Yesterday',
            text: 'Finally made it to Jaipur! Sending a little festive Shagun.',
          ),
          ChatMessage(
            id: 'p2',
            kind: MessageKind.shagun,
            isMe: false,
            timestamp: 'Yesterday',
            title: 'Pink City blessings!',
            subtitle: 'Claimed ₹251.00 into Main Wallet',
            amount: 251.00,
            claimed: false,
          ),
        ],
      ),
      ChatThread(
        id: 'vikram',
        name: 'Vikram Joshi',
        upiId: 'vikram@verve',
        subtitle: 'Thanks for covering the auto!',
        timeLabel: 'Dec 24',
        avatarAsset: 'assets/images/vikram.jpg',
        isOnline: false,
        messages: [
          ChatMessage(
            id: 'v1',
            kind: MessageKind.transfer,
            isMe: true,
            timestamp: 'Dec 24',
            title: 'Auto Ride Split',
            subtitle: 'Paid to Vikram Joshi',
            amount: 140.00,
          ),
          ChatMessage(
            id: 'v2',
            kind: MessageKind.text,
            isMe: false,
            timestamp: 'Dec 24',
            text: 'Thanks for covering the auto! Catch you at coffee tomorrow.',
          ),
        ],
      ),
    ];

    requests = [
      PaymentRequestItem(
        id: 'req1',
        chatId: 'rohan',
        senderName: 'Rohan Kapoor',
        avatarAsset: 'assets/images/rohan.jpg',
        subtitle: 'Chai & snacks · ₹180.00',
        amount: 180.00,
        kind: RequestKind.pay,
      ),
      PaymentRequestItem(
        id: 'req2',
        chatId: 'priya',
        senderName: 'Priya Nair',
        avatarAsset: 'assets/images/priya.jpg',
        subtitle: 'Shagun gift waiting',
        amount: 251.00,
        kind: RequestKind.shagunGift,
      ),
    ];

    vaults = [
      SavingsVault(
        id: 'goa',
        i18nKey: 'goaTrip',
        fallbackName: 'Goa Trip',
        balance: 14500,
        target: 25000,
        icon: Icons.flight_takeoff_rounded,
        useSecondaryTint: false,
      ),
      SavingsVault(
        id: 'emergency',
        i18nKey: 'emergency',
        fallbackName: 'Emergency',
        balance: 32000,
        target: 40000,
        icon: Icons.shield_outlined,
        useSecondaryTint: true,
      ),
    ];

    transactions = [
      LedgerTx(
        id: 'tx1',
        title: 'Ananya Sharma',
        subtitle: 'UPI split · 10:42 AM',
        amount: 420.00,
        isCredit: true,
        avatarAsset: 'assets/images/ananya.jpg',
      ),
      LedgerTx(
        id: 'tx2',
        title: 'Chai Point',
        subtitle: 'UPI QR · +₹5.00 cashback',
        amount: 95.00,
        isCredit: false,
        initials: 'CP',
        cashback: 5.00,
      ),
      LedgerTx(
        id: 'tx3',
        title: 'Banjara Kitchen',
        subtitle: 'RuPay Card · Yesterday',
        amount: 840.00,
        isCredit: false,
        icon: Icons.restaurant_rounded,
      ),
      LedgerTx(
        id: 'tx4',
        title: 'Goa Trip Vault',
        subtitle: 'Auto-save deposit · Dec 23',
        amount: 2500.00,
        isCredit: false,
        icon: Icons.savings_outlined,
      ),
      LedgerTx(
        id: 'tx5',
        title: 'Salary Credit',
        subtitle: 'NEFT · Dec 20',
        amount: 65000.00,
        isCredit: true,
        icon: Icons.account_balance_rounded,
      ),
    ];

    stories = [
      StoryItem(
        id: 'st_self',
        name: 'Your story',
        avatarAsset: 'assets/images/aarav.jpg',
        photoAsset: 'assets/images/marine_drive.jpg',
        caption: 'Weekend plans in Indiranagar — who’s in for chai?',
        timeAgo: 'Just now',
        isSelf: true,
        hasUnseen: false,
      ),
      StoryItem(
        id: 'st_ananya',
        name: 'Ananya',
        avatarAsset: 'assets/images/ananya.jpg',
        photoAsset: 'assets/images/banjara_dinner.jpg',
        caption: 'Dal makhani & garlic naan night at Banjara Kitchen.',
        timeAgo: '18m ago',
        useSecondaryRing: true,
      ),
      StoryItem(
        id: 'st_priya',
        name: 'Priya',
        avatarAsset: 'assets/images/priya.jpg',
        photoAsset: 'assets/images/hawa_mahal.jpg',
        caption: 'Golden hour at Hawa Mahal — pure magic!',
        timeAgo: '12m ago',
        useSecondaryRing: true,
      ),
      StoryItem(
        id: 'st_rohan',
        name: 'Rohan',
        avatarAsset: 'assets/images/rohan.jpg',
        photoAsset: 'assets/images/chai_samosas.jpg',
        caption: 'Morning kulhad chai before the metro.',
        timeAgo: '2h ago',
        useSecondaryRing: false,
      ),
      StoryItem(
        id: 'st_vikram',
        name: 'Vikram',
        avatarAsset: 'assets/images/vikram.jpg',
        photoAsset: 'assets/images/marine_drive.jpg',
        caption: 'Evening breeze along the promenade.',
        timeAgo: '4h ago',
        hasUnseen: false,
      ),
    ];

    feedPosts = [
      FeedPost(
        id: 'post1',
        chatId: 'priya',
        author: 'Priya Nair',
        avatarAsset: 'assets/images/priya.jpg',
        location: 'Jaipur, Rajasthan',
        mediaAsset: 'assets/images/hawa_mahal.jpg',
        caption: 'Golden hour glow over Hawa Mahal. Pink City never misses.',
        meta: '12m ago · #Jaipur #IncredibleIndia',
        likes: 248,
        verified: true,
        isFollowing: false,
        comments: const [
          PostComment(
            author: 'Ananya Sharma',
            text: 'The sunlight on the sandstone looks surreal!',
            time: '8m',
          ),
          PostComment(
            author: 'Rohan Kapoor',
            text: 'Save us a postcard from Jaipur!',
            time: '4m',
          ),
        ],
      ),
      FeedPost(
        id: 'post2',
        chatId: 'rohan',
        author: 'Rohan Kapoor',
        avatarAsset: 'assets/images/rohan.jpg',
        location: 'Marine Drive, Mumbai',
        mediaAsset: 'assets/images/marine_drive.jpg',
        caption: 'Queen’s Necklace lighting up right after sunset.',
        meta: '1h ago · #Mumbai #MarineDrive',
        likes: 182,
        verified: false,
        isFollowing: true,
        comments: const [
          PostComment(
            author: 'Vikram Joshi',
            text: 'Best view in the city right after 6 PM.',
            time: '42m',
          ),
        ],
      ),
    ];

    perks = const [
      LocalPerk(
        id: 'perk_cp',
        merchantName: 'Chai Point',
        upiId: 'chaipoint@vervepay',
        badge: '5% back',
        subtitle: '300 m · Masala Chai',
        description:
            'Pay via Verve UPI QR at any Chai Point counter and get 5% instant cashback straight into your wallet.',
        initials: 'CP',
        isSuccessBadge: true,
        defaultAmount: 95,
        cashbackRate: 0.05,
      ),
      LocalPerk(
        id: 'perk_bk',
        merchantName: 'Banjara Kitchen',
        upiId: 'banjara@vervepay',
        badge: '₹100 off',
        subtitle: '650 m · North Indian',
        description:
            'Enjoy ₹100 flat instant off on dining bills above ₹500 when you settle with Verve UPI or RuPay card.',
        icon: Icons.restaurant_rounded,
        isSuccessBadge: false,
        defaultAmount: 650,
        cashbackRate: 0,
        flatDiscount: 100,
      ),
    ];

    moments = [
      MomentItem(
        id: 'mom1',
        chatId: 'ananya',
        author: 'Ananya Sharma',
        avatarAsset: 'assets/images/ananya.jpg',
        meta: 'Banjara Kitchen · 18m ago',
        photoAsset: 'assets/images/banjara_dinner.jpg',
        caption:
            'Garlic naan and dal makhani with the Indiranagar crew. Split the UPI bill right in chat.',
        likes: 14,
        commentCount: 3,
        statusLabel: 'Split settled',
        statusIsSuccess: true,
      ),
      MomentItem(
        id: 'mom2',
        chatId: 'rohan',
        author: 'Rohan Kapoor',
        avatarAsset: 'assets/images/rohan.jpg',
        meta: 'Chai Point · 2h ago',
        photoAsset: 'assets/images/chai_samosas.jpg',
        caption: 'Morning kulhad chai and samosas before catching the metro.',
        likes: 9,
        commentCount: 2,
        statusLabel: '5% cashback',
        statusIsSuccess: false,
      ),
    ];
  }

  void setTab(int idx) {
    currentTabIndex = idx;
    notifyListeners();
  }

  void toggleBalanceVisibility() {
    hideBalance = !hideBalance;
    notifyListeners();
  }

  void toggleDarkMode() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }

  void setLanguage(String code) {
    langCode = code;
    notifyListeners();
  }

  void resetDemo() {
    _seed();
    notifyListeners();
  }

  ChatThread chatById(String id) {
    return chats.firstWhere((c) => c.id == id, orElse: () => chats.first);
  }

  void markChatRead(String chatId) {
    final chat = chatById(chatId);
    if (chat.unreadCount != 0) {
      chat.unreadCount = 0;
      notifyListeners();
    }
  }

  void sendTextMessage(String chatId, String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    final chat = chatById(chatId);
    final now = _nowLabel();
    chat.messages.add(
      ChatMessage(
        id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
        kind: MessageKind.text,
        isMe: true,
        timestamp: now,
        text: text,
      ),
    );
    chat.subtitle = text;
    chat.timeLabel = now;
    chat.badgeText = null;
    chat.badgeIsShagun = false;
    notifyListeners();
  }

  /// Sends a UPI transfer. Returns false if insufficient balance.
  bool sendTransfer({
    required String recipientName,
    required String upiId,
    required double amount,
    String note = 'UPI Transfer',
    String? chatId,
    double cashbackEarned = 0,
    bool isMerchant = false,
  }) {
    if (amount <= 0 || amount > walletBalance) return false;
    walletBalance -= amount;
    if (cashbackEarned > 0) {
      walletBalance += cashbackEarned;
      monthlyCashback += cashbackEarned;
    }
    final now = _nowLabel();
    final cbText = cashbackEarned > 0
        ? ' · +${formatInr(cashbackEarned)} cashback'
        : '';

    ChatThread? target;
    if (chatId != null) {
      target = chats.where((c) => c.id == chatId).firstOrNull;
    } else {
      target = chats.where((c) => c.upiId == upiId).firstOrNull;
    }

    if (target != null) {
      target.messages.add(
        ChatMessage(
          id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
          kind: MessageKind.transfer,
          isMe: true,
          timestamp: now,
          title: note,
          subtitle: 'UPI transfer to $recipientName$cbText',
          amount: amount,
        ),
      );
      target.subtitle = '$note$cbText';
      target.timeLabel = now;
      target.badgeText = '-${formatInr(amount)}';
      target.badgeIsSuccess = false;
      target.badgeIsShagun = false;
    }

    transactions.insert(
      0,
      LedgerTx(
        id: 'ltx_${DateTime.now().microsecondsSinceEpoch}',
        title: recipientName,
        subtitle: '$note · $now$cbText',
        amount: amount,
        isCredit: false,
        avatarAsset: target?.avatarAsset,
        initials: target?.initials ?? (isMerchant ? 'UP' : null),
        icon: isMerchant ? Icons.storefront_rounded : Icons.send_rounded,
        cashback: cashbackEarned,
      ),
    );
    notifyListeners();
    return true;
  }

  /// Sends a celebratory Shagun gift card. Returns false if insufficient funds.
  bool sendShagun({
    required String chatId,
    required double amount,
    required String message,
  }) {
    if (amount <= 0 || amount > walletBalance) return false;
    final chat = chatById(chatId);
    walletBalance -= amount;
    final now = _nowLabel();
    chat.messages.add(
      ChatMessage(
        id: 'sg_${DateTime.now().microsecondsSinceEpoch}',
        kind: MessageKind.shagun,
        isMe: true,
        timestamp: now,
        title: message.trim().isEmpty ? 'Wishing you joy & prosperity!' : message.trim(),
        subtitle: 'Sent ${formatInr(amount)} Shagun gift',
        amount: amount,
        claimed: true,
      ),
    );
    chat.subtitle = 'Sent a Shagun gift · ${formatInr(amount, decimals: false)}';
    chat.timeLabel = now;
    chat.badgeIsShagun = true;
    chat.badgeText = null;
    transactions.insert(
      0,
      LedgerTx(
        id: 'lsg_${DateTime.now().microsecondsSinceEpoch}',
        title: '${chat.name} (Shagun)',
        subtitle: 'Shagun gift · $now',
        amount: amount,
        isCredit: false,
        avatarAsset: chat.avatarAsset,
      ),
    );
    notifyListeners();
    return true;
  }

  void claimShagun(String chatId, String messageId) {
    final chat = chatById(chatId);
    final msg = chat.messages.where((m) => m.id == messageId).firstOrNull;
    if (msg == null || msg.claimed) return;
    msg.claimed = true;
    final amt = msg.amount ?? 101.0;
    walletBalance += amt;
    final now = _nowLabel();

    // Also resolve matching pending Shagun request if present
    for (final r in requests) {
      if (r.chatId == chatId && r.kind == RequestKind.shagunGift && !r.resolved) {
        r.resolved = true;
      }
    }

    if (chat.badgeIsShagun) {
      chat.badgeIsShagun = false;
      chat.badgeText = '+${formatInr(amt)}';
      chat.badgeIsSuccess = true;
      chat.subtitle = 'Claimed Shagun gift';
    }

    transactions.insert(
      0,
      LedgerTx(
        id: 'csg_${DateTime.now().microsecondsSinceEpoch}',
        title: '${chat.name} (Shagun)',
        subtitle: 'Gift claimed · $now',
        amount: amt,
        isCredit: true,
        avatarAsset: chat.avatarAsset,
      ),
    );
    notifyListeners();
  }

  bool resolveRequest(String requestId) {
    final req = requests.where((r) => r.id == requestId).firstOrNull;
    if (req == null || req.resolved) return false;
    if (req.kind == RequestKind.pay) {
      final ok = sendTransfer(
        recipientName: req.senderName,
        upiId: chatById(req.chatId).upiId,
        amount: req.amount,
        note: req.subtitle.split('·').first.trim(),
        chatId: req.chatId,
      );
      if (!ok) return false;
      req.resolved = true;
      notifyListeners();
      return true;
    } else {
      // Shagun gift request -> claim the unclaimed Shagun in that chat
      final chat = chatById(req.chatId);
      final gift = chat.messages
          .where((m) => m.kind == MessageKind.shagun && !m.claimed)
          .firstOrNull;
      if (gift != null) {
        claimShagun(chat.id, gift.id);
      } else {
        walletBalance += req.amount;
        transactions.insert(
          0,
          LedgerTx(
            id: 'csg_${DateTime.now().microsecondsSinceEpoch}',
            title: '${req.senderName} (Shagun)',
            subtitle: 'Gift claimed · ${_nowLabel()}',
            amount: req.amount,
            isCredit: true,
            avatarAsset: req.avatarAsset,
          ),
        );
      }
      req.resolved = true;
      notifyListeners();
      return true;
    }
  }

  void createPaymentRequest({
    required String chatId,
    required double amount,
    required String note,
  }) {
    final chat = chatById(chatId);
    final now = _nowLabel();
    chat.messages.add(
      ChatMessage(
        id: 'rq_${DateTime.now().microsecondsSinceEpoch}',
        kind: MessageKind.transfer,
        isMe: true,
        timestamp: now,
        title: note.trim().isEmpty ? 'Split Bill Request' : note.trim(),
        subtitle: 'Requested ${formatInr(amount)} from ${chat.name}',
        amount: amount,
      ),
    );
    chat.subtitle = 'Requested ${formatInr(amount)}';
    chat.timeLabel = now;
    notifyListeners();
  }

  void addFunds(double amount, {String source = 'HDFC Bank •• 7214'}) {
    if (amount <= 0) return;
    walletBalance += amount;
    transactions.insert(
      0,
      LedgerTx(
        id: 'af_${DateTime.now().microsecondsSinceEpoch}',
        title: 'Added to Wallet',
        subtitle: '$source · ${_nowLabel()}',
        amount: amount,
        isCredit: true,
        icon: Icons.account_balance_rounded,
      ),
    );
    notifyListeners();
  }

  bool depositToVault(String vaultId, double amount) {
    if (amount <= 0 || amount > walletBalance) return false;
    final v = vaults.firstWhere((x) => x.id == vaultId);
    walletBalance -= amount;
    v.balance += amount;
    transactions.insert(
      0,
      LedgerTx(
        id: 'vd_${DateTime.now().microsecondsSinceEpoch}',
        title: '${v.fallbackName} Vault',
        subtitle: 'Savings deposit · ${_nowLabel()}',
        amount: amount,
        isCredit: false,
        icon: v.icon,
      ),
    );
    notifyListeners();
    return true;
  }

  bool withdrawFromVault(String vaultId, double amount) {
    final v = vaults.firstWhere((x) => x.id == vaultId);
    if (amount <= 0 || amount > v.balance) return false;
    v.balance -= amount;
    walletBalance += amount;
    transactions.insert(
      0,
      LedgerTx(
        id: 'vw_${DateTime.now().microsecondsSinceEpoch}',
        title: '${v.fallbackName} Vault',
        subtitle: 'Moved to wallet · ${_nowLabel()}',
        amount: amount,
        isCredit: true,
        icon: v.icon,
      ),
    );
    notifyListeners();
    return true;
  }

  void toggleFollow(String postId) {
    final p = feedPosts.firstWhere((x) => x.id == postId);
    p.isFollowing = !p.isFollowing;
    notifyListeners();
  }

  void toggleLikePost(String postId) {
    final p = feedPosts.firstWhere((x) => x.id == postId);
    p.isLiked = !p.isLiked;
    p.likes += p.isLiked ? 1 : -1;
    notifyListeners();
  }

  void toggleSavePost(String postId) {
    final p = feedPosts.firstWhere((x) => x.id == postId);
    p.isSaved = !p.isSaved;
    notifyListeners();
  }

  void addComment(String postId, String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    final p = feedPosts.firstWhere((x) => x.id == postId);
    p.comments.add(PostComment(author: userName, text: t, time: 'Just now'));
    notifyListeners();
  }

  void toggleLikeMoment(String momentId) {
    final m = moments.firstWhere((x) => x.id == momentId);
    m.isLiked = !m.isLiked;
    m.likes += m.isLiked ? 1 : -1;
    notifyListeners();
  }

  void markStorySeen(String storyId) {
    final s = stories.where((x) => x.id == storyId).firstOrNull;
    if (s != null && s.hasUnseen) {
      s.hasUnseen = false;
      notifyListeners();
    }
  }

  void updateMyStory(String caption) {
    final s = stories.first;
    s.caption = caption.trim();
    s.hasUnseen = true;
    notifyListeners();
  }
}
