import 'app_strings.dart';

class EnStrings extends AppStrings {
  const EnStrings();

  // ─── General / App ─────────────────────────────────────────
  @override String get appName => 'Kibbly';
  @override String get appTagline => 'Chores made fun!';
  @override String get loading => 'Loading...';
  @override String get error => 'Error';
  @override String get somethingWentWrong => 'Something went wrong 😕';
  @override String get cancel => 'Cancel';
  @override String get save => 'Save';
  @override String get delete => 'Delete';
  @override String get done => 'Done';
  @override String get skip => 'Skip';
  @override String get next => 'Next';
  @override String get back => 'Back';
  @override String get confirm => 'Confirm';
  @override String get ok => 'OK';
  @override String get yes => 'Yes';
  @override String get no => 'No';
  @override String get retry => 'Retry';
  @override String get close => 'Close';
  @override String get search => 'Search';
  @override String get all => 'All';
  @override String get you => 'YOU';

  // ─── Onboarding ────────────────────────────────────────────
  @override String get onboardingTitle1 => 'Turn chores into\nadventures!';
  @override String get onboardingSubtitle1 => 'No more nagging — tasks become quests that everyone actually wants to do.';
  @override String get onboardingTitle2 => 'Earn points &\nlevel up!';
  @override String get onboardingSubtitle2 => 'Complete tasks to earn XP, climb the leaderboard, and unlock awesome rewards.';
  @override String get onboardingTitle3 => 'Your family,\nyour squad!';
  @override String get onboardingSubtitle3 => 'Work together, compete for fun, and make the house sparkle as a team.';
  @override String get getStarted => 'Get Started';

  // ─── Sign In ───────────────────────────────────────────────
  @override String get welcomeToKibbly => 'Welcome to Kibbly!';
  @override String get enterPhoneNumber => 'Enter your phone number to get started';
  @override String get enterTheCode => 'Enter the code';
  @override String get weSentCode => 'We sent a 6-digit code to';
  @override String get sendCode => 'Send Code 📲';
  @override String get verify => 'Verify ✓';
  @override String get changeNumber => 'Change number';
  @override String get resendCode => 'Resend code';
  @override String get chooseCountry => 'Choose Country';
  @override String get pleaseEnterPhone => 'Please enter your phone number';
  @override String get pleaseEnterCode => 'Please enter the 6-digit code';
  @override String get termsText => 'By continuing, you agree to our Terms of Service and Privacy Policy';

  // ─── Create / Join Family ──────────────────────────────────
  @override String get createYourFamilySquad => 'Create Your\nFamily Squad!';
  @override String get createFamilySubtitle => 'This is your team. Pick a name that\nmakes everyone smile 😊';
  @override String get familyNameHint => 'The Awesome Family';
  @override String get createFamily => 'Create Family! 🎉';
  @override String get alreadyHaveCode => 'Already have a code? ';
  @override String get joinFamily => 'Join Family';
  @override String get joinAFamily => 'Join a Family';
  @override String get joinFamilySubtitle => 'Ask your family admin for the\ninvite code and enter it below';
  @override String get inviteCodeHint => 'ABC123';
  @override String get lookUpCode => 'Look Up Code 🔍';
  @override String get joinThisFamily => 'Join This Family! 🎉';
  @override String get wantToStartFresh => 'Want to start fresh? ';
  @override String get funTip => '💡 Fun tip!';
  @override String get funTipContent => 'Creative family names make it more fun! Try things like "The Task Force" or "House Heroes" 🦸';
  @override String get photoComingSoon => 'Photo upload coming soon! 📸';
  @override String get giveFamilyName => 'Give your family a name! 🏠';
  @override String get nameMinChars => 'Name should be at least 2 characters';
  @override String get enterFullCode => 'Enter the full 6-character code';
  @override String familyPreviewMembers(int count) => '$count member${count == 1 ? '' : 's'}';
  @override String get readyForYou => 'Ready for you!';

  // ─── Invite Members ────────────────────────────────────────
  @override String familyIsReady(String familyName) => '$familyName\nis ready!';
  @override String get inviteFamilyMembers => 'Now invite your family members\nto join the squad!';
  @override String get yourInviteCode => 'Your Invite Code';
  @override String get copy => 'Copy';
  @override String get copied => 'Copied!';
  @override String get share => 'Share';
  @override String get inviteByPhone => 'Invite by phone number';
  @override String get invitePending => 'Invite pending';
  @override String get inviteCodeCopied => 'Invite code copied!';
  @override String get inviteMessageCopied => 'Invite message copied — paste it in SMS or WhatsApp!';
  @override String sendInvites(int count) => 'Send $count invite${count == 1 ? '' : 's'}';
  @override String get doneLetGo => "Done — Let's Go! 🚀";
  @override String get allSetLetGo => "All Set — Let's Go! 🚀";
  @override String get skipForNow => 'Skip for now';
  @override String get inviteNewMember => 'Invite New Member';

  // ─── Home / Dashboard ──────────────────────────────────────
  @override String get dailyQuests => '⚔️ Daily Quests';
  @override String get noQuestsToday => 'No quests today!';
  @override String get noQuestsSubtitle => 'Check back later or ask a family admin\nto add some quests.';
  @override String get allQuestsComplete => 'All quests complete! 🎉';
  @override String get familyLeaderboard => '🏆 Family Leaderboard';
  @override String get viewAll => 'View all →';
  @override String pts(int points) => '$points pts';
  @override String get questComplete => '🎉 Quest complete! ';
  @override String questCompletePoints(int points) => '+$points pts';
  @override String get failedToClaimQuest => 'Failed to claim quest';
  @override String get failedToCompleteQuest => 'Failed to complete quest';

  // ─── Quest Sections (Time Slots) ───────────────────────────
  @override String get morningQuests => 'Morning Quests';
  @override String get afternoonQuests => 'Afternoon Quests';
  @override String get eveningQuests => 'Evening Quests';
  @override String get anytimeQuests => 'Anytime Quests';

  // ─── Task Board / Quest Log ────────────────────────────────
  @override String get questLog => 'Quest Log 📜';
  @override String get available => 'Available';
  @override String get myQuests => 'My Quests';
  @override String get completed => 'Completed';
  @override String get activeFilter => 'All';
  @override String activeFilters(int count) => '$count active';
  @override String get noQuestsAvailable => 'No quests available!';
  @override String get noQuestsAvailableSubtitle => 'All quests are claimed or completed.\nCheck back later, adventurer!';
  @override String get noActiveQuests => 'No active quests';
  @override String get noActiveQuestsSubtitle => 'Head to the Available tab and\nclaim some quests!';
  @override String get noCompletedQuests => 'No completed quests yet';
  @override String get noCompletedQuestsSubtitle => 'Complete some quests to see\nyour victories here!';
  @override String get questLogError => 'Quest Log Error';
  @override String get questAccepted => '⚔️ Quest accepted!';

  // ─── Time Slots ────────────────────────────────────────────
  @override String get morning => 'Morning';
  @override String get afternoon => 'Afternoon';
  @override String get evening => 'Evening';
  @override String get anytime => 'Anytime';

  // ─── Categories ────────────────────────────────────────────
  @override String get kitchen => 'Kitchen';
  @override String get bathroom => 'Bathroom';
  @override String get bedroom => 'Bedroom';
  @override String get laundry => 'Laundry';
  @override String get yardAndOutdoor => 'Yard & Outdoor';
  @override String get pets => 'Pets';
  @override String get general => 'General';

  // ─── Task Detail ───────────────────────────────────────────
  @override String get questDetails => 'Quest Details';
  @override String get questDescription => '📝 Quest Description';
  @override String get noDescription => 'No description provided. Just do the quest, adventurer! 🗡️';
  @override String get photoProofRequired => 'Photo proof required';
  @override String get questChampion => '🛡️ Quest Champion';
  @override String get questCompleted => 'Quest Completed!';
  @override String get inProgress => 'In Progress...';
  @override String get assigned => 'Assigned';
  @override String get openQuest => 'Open Quest';
  @override String get anyoneCanClaim => 'Anyone can claim this quest!';
  @override String get questSchedule => '📅 Quest Schedule';
  @override String get photoProof => '📸 Photo Proof';
  @override String get noPhotoUploaded => 'No photo uploaded yet';
  @override String get questHistory => '📖 Quest Log';
  @override String get questCreated => 'Quest created';
  @override String claimedQuest(String name) => '$name claimed this quest';
  @override String get questCompletedLog => 'Quest completed!';
  @override String get editQuest => 'Edit Quest';
  @override String get deleteQuest => 'Delete';
  @override String get acceptQuest => 'Accept Quest! ⚔️';
  @override String get completeQuest => 'Complete Quest! ✅';
  @override String get questTaken => 'Quest Taken';
  @override String ptsEarned(int points) => '+$points pts earned!';

  // ─── Delete Dialog ─────────────────────────────────────────
  @override String get deleteQuestTitle => '🗑️ Delete Quest?';
  @override String deleteQuestConfirm(String title) => 'Are you sure you want to delete "$title"?\nThis action cannot be undone.';
  @override String get questDeleted => '🗑️ Quest deleted';

  // ─── Difficulty ────────────────────────────────────────────
  @override String get easy => 'Easy';
  @override String get medium => 'Medium';
  @override String get hard => 'Hard';
  @override String get epic => 'Epic';

  // ─── Schedule ──────────────────────────────────────────────
  @override String get oneTime => '📌 One-time';
  @override String get daily => '🔄 Daily';
  @override String get weekly => '📅 Weekly';
  @override String get custom => '⚙️ Custom';

  // ─── Create/Edit Task ──────────────────────────────────────
  @override String get forgeNewQuest => 'Forge a New Quest ⚒️';
  @override String get editQuestTitle => 'Edit Quest ✏️';
  @override String get questName => '📝 Quest Name';
  @override String get questNameHint => 'e.g., Take out the trash';
  @override String get descriptionOptional => '📖 Description (optional)';
  @override String get descriptionHint => 'Optional instructions or details...';
  @override String get category => '🏷️ Category';
  @override String get difficulty => '⭐ Difficulty';
  @override String get schedule => '📅 Schedule';
  @override String get timeSlot => '🕐 Time Slot';
  @override String get assignTo => '👤 Assign to';
  @override String get anyone => 'Anyone';
  @override String get requirePhotoProof => 'Require photo proof';
  @override String get deadlineOptional => 'Deadline (optional)';
  @override String get minimumAge => 'Minimum age (optional)';
  @override String get questPreview => '👁️ Quest Preview';
  @override String get createQuestButton => 'Create Quest! ⚔️';
  @override String get saveChanges => 'Save Changes ✅';
  @override String get questNeedsName => 'Every quest needs a name!';
  @override String get nameMinThreeChars => 'At least 3 characters, hero!';
  @override String points(int pts) => '$pts points';
  @override String get questUpdated => '✅ Quest updated!';
  @override String get questCreatedSuccess => '⚔️ Quest created!';
  @override String get failedToSaveQuest => 'Failed to save quest';

  // ─── Profile ───────────────────────────────────────────────
  @override String get heroProfile => 'Hero Profile 🛡️';
  @override String get editProfileComingSoon => '✏️ Edit profile coming soon!';
  @override String adventurerSince(String date) => 'Adventurer since $date';
  @override String get experiencePoints => '⚡ Experience Points';
  @override String get xpTotal => 'XP total';
  @override String get heroStats => '📊 Hero Stats';
  @override String get totalXp => 'Total XP';
  @override String get level => 'Level';
  @override String get questsDone => 'Quests Done';
  @override String get streak => 'Streak';
  @override String get bestStreak => 'Best Streak';
  @override String get badges => 'Badges';
  @override String get thisWeek => '📈 This Week';
  @override String get tipHistory => '🎁 Tip History';
  @override String get noTipsYet => 'No tips yet!';
  @override String get sendTipFromLeaderboard => 'Send a tip from the leaderboard 🏆';
  @override String get achievementShowcase => '🏅 Achievement Showcase';
  @override String get recentActivity => '📜 Recent Activity';
  @override String get noQuestsCompletedYet => 'No quests completed yet!';
  @override String get goClaimSomeQuests => 'Go claim some quests, adventurer!';
  @override String sentTo(String name) => 'Sent to $name';
  @override String receivedFrom(String name) => 'Received from $name';
  @override String days(int count) => '$count days';

  // ─── Leaderboard ───────────────────────────────────────────
  @override String get hallOfFame => 'Hall of Fame 🏆';
  @override String get family => 'Family';
  @override String get weeklyTab => '📅 Weekly';
  @override String get allTimeTab => '⭐ All-Time';
  @override String get categoryTab => '🏷️ Category';
  @override String get youreTheChampion => "You're the Champion!";
  @override String get inviteMoreMembers => 'Invite more family members to\nmake the leaderboard more exciting!';
  @override String get noQuestsCompletedInCategory => 'No quests completed yet!';
  @override String get beFirstToConquer => 'Be the first to conquer this category!';
  @override String get tip => 'Tip';

  // ─── Reward Store ──────────────────────────────────────────
  @override String get questShop => 'Quest Shop 🎁';
  @override String get shop => '🛒 Shop';
  @override String get history => '📜 History';
  @override String get noRewardsYet => 'No rewards yet!';
  @override String get stockTheShop => 'Stock the shop with rewards\nfor your family to earn!';
  @override String get askParentToStock => 'Ask a parent to stock the shop 🏪';
  @override String get addFirstReward => 'Add First Reward';
  @override String get addNewReward => 'Add New Reward';
  @override String get buy => 'Buy';
  @override String get noPurchasesYet => 'No purchases yet!';
  @override String get noPurchasesSubtitle => 'Complete quests, earn coins,\nand buy some rewards! 🛍️';
  @override String get rewardName => 'Reward name';
  @override String get rewardNameHint => 'e.g., 30 min screen time';
  @override String get rewardDescOptional => 'Description (optional)';
  @override String get costCoins => 'Cost (coins)';
  @override String get addReward => 'Add Reward';
  @override String get icon => 'Icon';
  @override String buyConfirm(String title) => 'Buy "$title"?';
  @override String get cost => 'Cost:';
  @override String balanceAfter(int amount) => 'Balance after: 🪙 $amount';
  @override String purchasedReward(String title) => 'Purchased "$title"!';
  @override String get purchaseFailed => 'Purchase failed';
  @override String rewardAdded(String name) => 'Reward "$name" added!';
  @override String get failedToAddReward => 'Failed to add reward';
  @override String get pleaseEnterNameAndCost => 'Please enter a name and valid cost';
  @override String get unknownReward => 'Unknown Reward';

  // ─── Redemption Status ─────────────────────────────────────
  @override String get pending => '⏳ Pending';
  @override String get approved => '✅ Approved';
  @override String get rejected => '❌ Rejected';

  // ─── Family Settings ───────────────────────────────────────
  @override String get familyHQ => 'Family HQ ⚙️';
  @override String get familyInviteCode => '🔑 Family Invite Code';
  @override String get shareCodeSubtitle => 'Share this code to invite new members';
  @override String get codeCopied => '📋 Code copied!';
  @override String get members => '👥 Members';
  @override String get notifications => '🔔 Notifications';
  @override String get taskUpdates => '🎯 Task updates';
  @override String get taskUpdatesDesc => 'When tasks are claimed or completed';
  @override String get streakReminders => '🔥 Streak reminders';
  @override String get streakRemindersDesc => "Don't lose your streak!";
  @override String get achievements => '🏅 Achievements';
  @override String get achievementsDesc => 'When you unlock something new';
  @override String get weeklySummary => '📊 Weekly summary';
  @override String get weeklySummaryDesc => 'Sunday evening recap';
  @override String get leaveFamily => 'Leave Family';
  @override String get leaveFamilyTitle => '👋 Leave Family?';
  @override String get leaveFamilyBody => 'You will lose access to all family tasks, rewards, and leaderboards. Your progress will be kept if you rejoin.';
  @override String get stay => 'Stay';
  @override String get leave => 'Leave';
  @override String get leftFamily => 'Left family';
  @override String get dangerZone => '⚠️ Danger Zone';
  @override String get dangerZoneDesc => 'This action cannot be undone. All family data will be permanently deleted.';
  @override String get deleteFamilyButton => 'Delete Family';
  @override String get deleteFamilyTitle => '⚠️ Delete Family?';
  @override String deleteFamilyBody(String name) => 'This will permanently delete "$name" and all its data. All members will lose access. This cannot be undone!';
  @override String get deleteForever => 'Delete Forever';
  @override String get familyDeleted => 'Family deleted';
  @override String get editFamilyName => '✏️ Edit Family Name';
  @override String get familyNameLabel => 'Family name';
  @override String familyNameUpdated(String name) => 'Family name updated to "$name"';
  @override String memberRoleChanged(String name, String role) => '$name is now $role';
  @override String get admin => 'Admin';
  @override String get member => 'Member';
  @override String get junior => 'Junior';
  @override String get language => '🌐 Language';

  // ─── Notifications / Activity Feed ─────────────────────────
  @override String get activityFeed => 'Activity Feed 📢';
  @override String newNotifications(int count) => '$count new';
  @override String get markAllRead => 'Mark all read';
  @override String get allMarkedRead => '✅ All marked as read';
  @override String get noNotificationsYet => 'No notifications yet';
  @override String get noNotificationsSubtitle => 'Start completing quests to see\nyour activity feed here! ⚔️';
  @override String get today => 'Today';
  @override String get yesterday => 'Yesterday';
  @override String get thisWeekLabel => 'This Week';
  @override String get older => 'Older';
  @override String get justNow => 'Just now';
  @override String minutesAgo(int minutes) => '${minutes}m ago';
  @override String hoursAgo(int hours) => '${hours}h ago';
  @override String daysAgo(int d) => '${d}d ago';

  // ─── Weekly Report ─────────────────────────────────────────
  @override String get battleReport => 'Battle Report 📊';
  @override String get thisWeekReport => 'This Week';
  @override String get lastWeekReport => 'Last Week';
  @override String get familyOverview => '🏰 Family Overview';
  @override String get questsDoneReport => 'Quests Done';
  @override String get pointsEarned => 'Points Earned';
  @override String get activeMembers => 'Active Members';
  @override String get topPerformer => '⭐ Top Performer';
  @override String get memberBreakdown => '👥 Member Breakdown';
  @override String questsAndPoints(int quests, int points, int target) => '$quests quests · $points/$target pts';
  @override String get categoryBreakdown => '🏷️ Category Breakdown';
  @override String get dailyBreakdown => '📅 Daily Breakdown';
  @override String get shareReport => 'Share Report';
  @override String get shareComingSoon => '📤 Share feature coming soon!';

  // ─── Streak Banner ─────────────────────────────────────────
  @override String get firstQuestBonus => 'First quest bonus!';
  @override String get firstQuestBonusSubtitle => '+1 pt for your first task today';
  @override String dayStreak(int count) => '$count-day streak!';
  @override String daysForBonus(int count) => '$count more day${count > 1 ? 's' : ''} for +10 bonus!';
  @override String get keepTheFireGoing => 'Keep the fire going!';
  @override String dayStreakMilestone(int count) => '$count-day streak milestone!';
  @override String get streakBonusEarned => "+10 bonus points earned! You're on fire!";

  // ─── Tip Dialog ────────────────────────────────────────────
  @override String get sendATip => 'Send a Tip 🎁';
  @override String sentPointsTo(int amount, String name) => 'Sent $amount points to $name!';
  @override String get generosityReward => 'Generosity is its own reward ✨';
  @override String get minimumTipError => 'Minimum tip is 1 point';
  @override String notEnoughCoins(int balance) => 'Not enough coins! You have $balance 🪙';
  @override String yourBalance(int balance) => 'Your balance: $balance coins';
  @override String get sendTip => 'Send Tip 🎁';

  // ─── Proof Picker ──────────────────────────────────────────
  @override String get addProof => '📸 Add Proof';
  @override String get showQuestComplete => 'Show that you completed the quest!';
  @override String get takePhoto => 'Take Photo';
  @override String get recordVideo => 'Record Video';
  @override String get chooseFromGallery => 'Choose from Gallery';
  @override String get removePhoto => 'Remove Photo';
  @override String get proofUploaded => '✅ Proof uploaded';
  @override String get replace => 'Replace';
  @override String get upload => 'Upload';
  @override String get tapToAddProof => 'Tap to add photo/video proof';
  @override String uploading(int percent) => 'Uploading... $percent%';
  @override String get proofUploadedSuccess => '📸 Proof uploaded!';
  @override String get uploadFailed => 'Upload failed';

  // ─── Quest Card ────────────────────────────────────────────
  @override String get completedStatus => 'Completed ✓';
  @override String get inProgressStatus => 'In Progress';
  @override String get takenStatus => 'Taken';
  @override String get availableStatus => 'Available';
  @override String get doneButton => 'Done! ✓';
  @override String get acceptButton => 'Accept!';
  @override String get acceptQuestButton => 'Accept Quest! ⚔️';

  // ─── Player HUD ────────────────────────────────────────────
  @override String dayStreakLabel(int count) => '$count day streak';
  @override String get thisWeekPoints => 'this week';

  // ─── Main Shell / Nav ──────────────────────────────────────
  @override String get navHome => 'Home';
  @override String get navQuests => 'Quests';
  @override String get navBoard => 'Board';
  @override String get navShop => 'Shop';
  @override String get navProfile => 'Profile';

  // ─── Level Titles ──────────────────────────────────────────
  @override String get levelRookieHelper => 'Rookie Helper';
  @override String get levelTaskApprentice => 'Task Apprentice';
  @override String get levelChoreChampion => 'Chore Champion';
  @override String get levelHouseHero => 'House Hero';
  @override String get levelDomesticLegend => 'Domestic Legend';
  @override String get levelMasterOfHouse => 'Master of the House';
  @override String get levelSupremeOverlord => 'Supreme Overlord';
  @override String get levelHouseholdDeity => 'Household Deity';
  @override List<String> get levelTitles => [
    levelRookieHelper, levelTaskApprentice, levelChoreChampion, levelHouseHero,
    levelDomesticLegend, levelMasterOfHouse, levelSupremeOverlord, levelHouseholdDeity,
  ];

  // ─── Time Slot Labels ──────────────────────────────────────
  @override String get morningLabel => '🌅 Morning';
  @override String get afternoonLabel => '☀️ Afternoon';
  @override String get eveningLabel => '🌙 Evening';
  @override String get anytimeLabel => '🕐 Anytime';
  @override Map<String, String> get timeSlotLabels => {
    'morning': morningLabel,
    'afternoon': afternoonLabel,
    'evening': eveningLabel,
    'anytime': anytimeLabel,
  };

  // ─── Category Names ────────────────────────────────────────
  @override Map<String, String> get categoryNames => {
    'kitchen': kitchen,
    'bathroom': bathroom,
    'bedroom': bedroom,
    'laundry': laundry,
    'yard': yardAndOutdoor,
    'pets': pets,
    'general': general,
  };

  // ─── Task Template Titles ──────────────────────────────────
  @override Map<String, String> get taskTemplateTitles => {
    'Load Dishwasher': 'Load Dishwasher',
    'Unload Dishwasher': 'Unload Dishwasher',
    'Set the Table': 'Set the Table',
    'Clear the Table': 'Clear the Table',
    'Wash Dishes': 'Wash Dishes',
    'Wipe Kitchen Counters': 'Wipe Kitchen Counters',
    'Take Out Garbage': 'Take Out Garbage',
    'Take Out Recycling': 'Take Out Recycling',
    'Put Laundry In Washer': 'Put Laundry In Washer',
    'Move Laundry to Dryer': 'Move Laundry to Dryer',
    'Fold Laundry': 'Fold Laundry',
    'Put Away Clothes': 'Put Away Clothes',
    'Iron Clothes': 'Iron Clothes',
    'Hang Laundry to Dry': 'Hang Laundry to Dry',
    'Make Your Bed': 'Make Your Bed',
    'Tidy Your Room': 'Tidy Your Room',
    'Organize Closet': 'Organize Closet',
    'Change Bed Sheets': 'Change Bed Sheets',
    'Put Away Toys': 'Put Away Toys',
    'Clean Bathroom Sink': 'Clean Bathroom Sink',
    'Clean Toilet': 'Clean Toilet',
    'Clean Shower / Bathtub': 'Clean Shower / Bathtub',
    'Replace Towels': 'Replace Towels',
    'Mop Bathroom Floor': 'Mop Bathroom Floor',
    'Water Plants': 'Water Plants',
    'Mow the Lawn': 'Mow the Lawn',
    'Sweep Porch / Patio': 'Sweep Porch / Patio',
    'Take In Mail / Packages': 'Take In Mail / Packages',
    'Walk the Dog': 'Walk the Dog',
    'Feed the Pet': 'Feed the Pet',
    'Clean Litter Box': 'Clean Litter Box',
    'Brush the Pet': 'Brush the Pet',
    'Refill Water Bowl': 'Refill Water Bowl',
    'Vacuum Living Room': 'Vacuum Living Room',
    'Mop Floors': 'Mop Floors',
    'Dust Furniture': 'Dust Furniture',
    'Organize Bookshelf': 'Organize Bookshelf',
    'Wipe Windows': 'Wipe Windows',
    'Sort Mail': 'Sort Mail',
    'Do Homework': 'Do Homework',
    'Practice Instrument': 'Practice Instrument',
    'Pack School Bag': 'Pack School Bag',
    'Prepare Lunch Box': 'Prepare Lunch Box',
  };

  // ─── Achievement Names & Descriptions ──────────────────────
  @override Map<String, String> get achievementNames => {
    'first_steps': 'First Steps',
    'early_riser': 'Early Riser',
    'iron_streak': 'Iron Streak',
    'diamond_streak': 'Diamond Streak',
    'jack_of_all_trades': 'Jack of All Trades',
    'speed_demon': 'Speed Demon',
    'team_player': 'Team Player',
    'perfectionist': 'Perfectionist',
    'overachiever': 'Overachiever',
    'night_owl': 'Night Owl',
  };

  @override Map<String, String> get achievementDescriptions => {
    'first_steps': 'Complete your first task',
    'early_riser': 'Complete 5 morning tasks before 7 AM',
    'iron_streak': '7-day streak on any task',
    'diamond_streak': '30-day streak on any task',
    'jack_of_all_trades': 'Complete tasks in every category',
    'speed_demon': 'Earn 10 speed bonuses',
    'team_player': 'Help others 5 times',
    'perfectionist': 'Hit weekly target 4 weeks in a row',
    'overachiever': 'Score 150% of weekly target',
    'night_owl': 'Complete all evening tasks for a week',
  };

  // ─── Splash ────────────────────────────────────────────────
  @override String get choresMadeFun => 'Chores made fun! ✨';

  // ─── Day Labels ────────────────────────────────────────────
  @override List<String> get dayLabelsShort => ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  @override List<String> get dayLabelsMedium => ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  // ─── Notification Types (sample) ───────────────────────────
  @override String get questCompleteNotif => 'Quest Complete!';
  @override String get streakMilestoneNotif => '5-Day Streak! 🔥';
  @override String get questClaimedNotif => 'Quest Claimed';
  @override String get achievementUnlockedNotif => 'Achievement Unlocked! 🏅';
  @override String get rewardPurchasedNotif => 'Reward Purchased!';
  @override String get newFamilyMemberNotif => 'New Family Member!';
  @override String get weeklyBattleReportNotif => 'Weekly Battle Report';

  // ─── Age Gate ──────────────────────────────────────────────
  @override String get ageGateTitle => 'Before We Start';
  @override String get ageGateSubtitle => 'We need to verify your age to keep\neveryone safe and compliant.';
  @override String get dateOfBirth => 'Date of birth';
  @override String get dateHintDD => 'DD';
  @override String get dateHintMM => 'MM';
  @override String get dateHintYYYY => 'YYYY';
  @override String get invalidDateError => 'Please enter a valid date of birth (DD/MM/YYYY).';
  @override String get tooYoungError => 'You must be 13 or older to create an account. A parent or guardian can create a family account and add you.';
  @override String get underageInviteOnly => 'Under 18? No problem! You can join your family if you have an invite code.';
  @override String get underageJoinFamily => 'Join with Invite Code 🎟️';
  @override String get confirmParentError => 'Please confirm you are a parent or legal guardian.';
  @override String get continueButton => 'Continue';
  @override String get orDivider => 'OR';
  @override String get imAParent => "👨‍👩‍👧‍👦 I'm a Parent / Guardian";
  @override String get parentSetupText => 'Setting up Kibbly for your family? You can add your children after creating a family.';
  @override String get parentConfirmText => 'I confirm that I am a parent or legal guardian and I consent to creating this account for my family.';
  @override String get continueAsParent => 'Continue as Parent';

  // ─── Account Settings ──────────────────────────────────────
  @override String get accountSettingsTitle => 'Account Settings';
  @override String get legalSection => '📋 Legal';
  @override String get privacyPolicyTitle => 'Privacy Policy';
  @override String get termsOfServiceTitle => 'Terms of Service';
  @override String get accountActionsSection => '⚠️ Account Actions';
  @override String get deleteAccountLabel => 'Delete Account';
  @override String get deleteAccountDesc => 'Permanently delete your account and all associated data';
  @override String get removeSelfFromFamily => 'Remove yourself from the current family';
  @override String get leaveFamilyDialogBody => 'You will lose access to all family tasks, rewards, and leaderboards. Your progress will be kept if you rejoin.\n\nAdmins cannot leave — transfer admin role or delete the family first.';
  @override String get youHaveLeftFamily => 'You have left the family.';
  @override String failedToLeaveFamily(String error) => 'Failed to leave family: $error';
  @override String get deleteAccountTitle => '⚠️ Delete Account?';
  @override String get deleteAccountBody => 'This will permanently delete:\n\n• Your user profile\n• All member records\n• Your uploaded photos and avatars\n• Your Firebase Auth account\n\nThis action cannot be undone!';
  @override String failedToDeleteAccount(String error) => 'Failed to delete account: $error';

  // ─── Shopping List ─────────────────────────────────────────
  @override String get shoppingListTitle => '🛒 Shopping List';
  @override String get shoppingListSubtitle => 'Add what you need — anyone can shop!';
  @override String get pendingTab => 'Pending';
  @override String get doneCheckTab => 'Done ✓';
  @override String get clearDone => 'Clear Done';
  @override String get noCompletedItemsYet => 'No completed items yet';
  @override String get shoppingListEmpty => 'Shopping list is empty!\nTap + to add items';
  @override String get addItem => 'Add Item';
  @override String get whatDoYouNeed => 'What do you need?';
  @override String get quantityHint => 'Quantity (optional) — e.g., 2 kg, 1 bottle';
  @override String get categoryLabel => 'Category';
  @override String get addToList => 'Add to List 🛒';
  @override String get clearDoneItemsTitle => 'Clear Done Items?';
  @override String get clearDoneItemsBody => 'This will remove all completed items from the list.';
  @override String get clearButton => 'Clear';
  @override String addedByLabel(String name) => 'Added by $name';
  @override String doneByLabel(String name) => '✓ $name';
  @override String get someoneLabel => 'Someone';
  @override String get noMemberProfileFound => 'No member profile found';

  // ─── Validation / Misc ──────────────────────────────────────
  @override String get enterValidPhone => 'Enter a valid phone number';
  @override String get alreadyAdded => 'Already added!';
  @override String get errorLoadingRewards => 'Error loading rewards';
  @override String get couldNotLoadTipHistory => 'Could not load tip history';
  @override String get couldNotLoadActivity => 'Could not load activity';
  @override String get couldNotLoadMembers => 'Could not load members';
  @override String get noFamilyFound => 'No family found';
  @override String get buyEmoji => 'Buy! 🛒';

  // ─── Privacy Policy & Terms ────────────────────────────────
  @override String get lastUpdatedJan2025 => 'Last updated: January 2025';

  // ─── Sign In (hardcoded bits) ──────────────────────────────
  @override String weSentCodeTo(String phone) => 'We sent a 6-digit code to\n$phone';
  @override String get byContPrefix => 'By continuing, you agree to our ';
  @override String get termsOfServiceLink => 'Terms of Service';
  @override String get andWord => ' and ';
  @override String get privacyPolicyLink => 'Privacy Policy';

  // ─── Task Detail (hardcoded bits) ──────────────────────────
  @override String get questNotFound => 'Quest not found 🗺️';
  @override String get noMemberProfile => 'No member profile';
  @override String get photoUnavailable => '📷 Photo unavailable';
  @override String get questCompleteLabel => 'Quest Complete 🎉';
  @override String failedToClaimQuestError(String error) => 'Failed to claim quest: $error';
  @override String failedToCompleteQuestError(String error) => 'Failed to complete quest: $error';

  // ─── Off Days ───────────────────────────────────────────────
  @override String get offDays => 'Off Days';
  @override String get myOffDays => 'My Off Days';
  @override String get addOffDays => 'Add Off Days';
  @override String get noOffDaysSet => 'No off days set. Tap + to add days when you\'ll be away.';
  @override String get offDaysBanner => 'Away';
  @override String get removeOffDays => 'Remove';
  @override String offDaysRange(String from, String to) => '$from - $to';
  @override String memberAway(String name) => '$name is away';
  @override String get offDaysSaved => 'Off days saved!';
  @override String get pendingApproval => 'Pending Approval';
  @override String get approveOffDays => 'Approve';
  @override String get rejectOffDays => 'Reject';
  @override String get offDaysPending => 'Your off days request is pending approval';
  @override String get offDaysApproved => 'Off days approved!';
  @override String get offDaysRejected => 'Off days rejected';
  @override String get reason => 'Reason (optional)';
  @override String get selectMemberForOffDays => 'Select member';
  @override String get pendingRequests => 'Pending Requests';
  @override String offDaysFor(String name) => 'Off Days for $name';
  @override String get noPendingRequests => 'No pending requests';
  @override String get offDayRequestSent => 'Off day request sent for approval!';

  // ─── Act As / Member Switcher ──────────────────────────────
  @override String get actingAs => 'Acting as';
  @override String get switchMember => 'Switch Member';
  @override String get actAsMyself => 'Back to Myself';
  @override String get selectMember => 'Select Member';
  @override String actingAsBanner(String name) => "You're acting as $name";
  @override String get onlyAdminsCanSwitch => 'Only admins can switch members';
}
