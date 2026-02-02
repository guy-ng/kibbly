import 'package:flutter/widgets.dart';
import 'en.dart';
import 'he.dart';

/// Abstract class defining ALL localized string keys for Kibbly.
/// Access via `AppStrings.of(context)`.
abstract class AppStrings {
  // ─── Factory / Lookup ──────────────────────────────────────
  static AppStrings of(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return fromLocale(locale);
  }

  static AppStrings fromLocale(Locale locale) {
    switch (locale.languageCode) {
      case 'he':
        return const HeStrings();
      default:
        return const EnStrings();
    }
  }

  const AppStrings();

  // ─── General / App ─────────────────────────────────────────
  String get appName;
  String get appTagline;
  String get loading;
  String get error;
  String get somethingWentWrong;
  String get cancel;
  String get save;
  String get delete;
  String get done;
  String get skip;
  String get next;
  String get back;
  String get confirm;
  String get ok;
  String get yes;
  String get no;
  String get retry;
  String get close;
  String get search;
  String get all;
  String get you;

  // ─── Onboarding ────────────────────────────────────────────
  String get onboardingTitle1;
  String get onboardingSubtitle1;
  String get onboardingTitle2;
  String get onboardingSubtitle2;
  String get onboardingTitle3;
  String get onboardingSubtitle3;
  String get getStarted;

  // ─── Sign In ───────────────────────────────────────────────
  String get welcomeToKibbly;
  String get enterPhoneNumber;
  String get enterTheCode;
  String get weSentCode;
  String get sendCode;
  String get verify;
  String get changeNumber;
  String get resendCode;
  String get chooseCountry;
  String get pleaseEnterPhone;
  String get pleaseEnterCode;
  String get termsText;

  // ─── Create / Join Family ──────────────────────────────────
  String get createYourFamilySquad;
  String get createFamilySubtitle;
  String get familyNameHint;
  String get createFamily;
  String get alreadyHaveCode;
  String get joinFamily;
  String get joinAFamily;
  String get joinFamilySubtitle;
  String get inviteCodeHint;
  String get lookUpCode;
  String get joinThisFamily;
  String get wantToStartFresh;
  String get funTip;
  String get funTipContent;
  String get photoComingSoon;
  String get giveFamilyName;
  String get nameMinChars;
  String get enterFullCode;
  String familyPreviewMembers(int count);
  String get readyForYou;

  // ─── Invite Members ────────────────────────────────────────
  String familyIsReady(String familyName);
  String get inviteFamilyMembers;
  String get yourInviteCode;
  String get copy;
  String get copied;
  String get share;
  String get inviteByPhone;
  String get invitePending;
  String get inviteCodeCopied;
  String get inviteMessageCopied;
  String sendInvites(int count);
  String get doneLetGo;
  String get allSetLetGo;
  String get skipForNow;
  String get inviteNewMember;

  // ─── Home / Dashboard ──────────────────────────────────────
  String get dailyQuests;
  String get noQuestsToday;
  String get noQuestsSubtitle;
  String get allQuestsComplete;
  String get familyLeaderboard;
  String get viewAll;
  String pts(int points);
  String get questComplete;
  String questCompletePoints(int points);
  String get failedToClaimQuest;
  String get failedToCompleteQuest;

  // ─── Quest Sections (Time Slots) ───────────────────────────
  String get morningQuests;
  String get afternoonQuests;
  String get eveningQuests;
  String get anytimeQuests;

  // ─── Task Board / Quest Log ────────────────────────────────
  String get questLog;
  String get available;
  String get myQuests;
  String get completed;
  String get activeFilter;
  String activeFilters(int count);
  String get noQuestsAvailable;
  String get noQuestsAvailableSubtitle;
  String get noActiveQuests;
  String get noActiveQuestsSubtitle;
  String get noCompletedQuests;
  String get noCompletedQuestsSubtitle;
  String get questLogError;
  String get questAccepted;

  // ─── Time Slots ────────────────────────────────────────────
  String get morning;
  String get afternoon;
  String get evening;
  String get anytime;

  // ─── Categories ────────────────────────────────────────────
  String get kitchen;
  String get bathroom;
  String get bedroom;
  String get laundry;
  String get yardAndOutdoor;
  String get pets;
  String get general;

  // ─── Task Detail ───────────────────────────────────────────
  String get questDetails;
  String get questDescription;
  String get noDescription;
  String get photoProofRequired;
  String get questChampion;
  String get questCompleted;
  String get inProgress;
  String get assigned;
  String get openQuest;
  String get anyoneCanClaim;
  String get questSchedule;
  String get photoProof;
  String get noPhotoUploaded;
  String get questHistory;
  String get questCreated;
  String claimedQuest(String name);
  String get questCompletedLog;
  String get editQuest;
  String get deleteQuest;
  String get acceptQuest;
  String get completeQuest;
  String get questTaken;
  String ptsEarned(int points);

  // ─── Delete Dialog ─────────────────────────────────────────
  String get deleteQuestTitle;
  String deleteQuestConfirm(String title);
  String get questDeleted;

  // ─── Difficulty ────────────────────────────────────────────
  String get easy;
  String get medium;
  String get hard;
  String get epic;

  // ─── Schedule ──────────────────────────────────────────────
  String get oneTime;
  String get daily;
  String get weekly;
  String get custom;

  // ─── Create/Edit Task ──────────────────────────────────────
  String get forgeNewQuest;
  String get editQuestTitle;
  String get questName;
  String get questNameHint;
  String get descriptionOptional;
  String get descriptionHint;
  String get category;
  String get difficulty;
  String get schedule;
  String get timeSlot;
  String get assignTo;
  String get anyone;
  String get requirePhotoProof;
  String get deadlineOptional;
  String get minimumAge;
  String get questPreview;
  String get createQuestButton;
  String get saveChanges;
  String get questNeedsName;
  String get nameMinThreeChars;
  String points(int pts);
  String get questUpdated;
  String get questCreatedSuccess;
  String get failedToSaveQuest;

  // ─── Profile ───────────────────────────────────────────────
  String get heroProfile;
  String get editProfileComingSoon;
  String adventurerSince(String date);
  String get experiencePoints;
  String get xpTotal;
  String get heroStats;
  String get totalXp;
  String get level;
  String get questsDone;
  String get streak;
  String get bestStreak;
  String get badges;
  String get thisWeek;
  String get tipHistory;
  String get noTipsYet;
  String get sendTipFromLeaderboard;
  String get achievementShowcase;
  String get recentActivity;
  String get noQuestsCompletedYet;
  String get goClaimSomeQuests;
  String sentTo(String name);
  String receivedFrom(String name);
  String days(int count);

  // ─── Leaderboard ───────────────────────────────────────────
  String get hallOfFame;
  String get family;
  String get weeklyTab;
  String get allTimeTab;
  String get categoryTab;
  String get youreTheChampion;
  String get inviteMoreMembers;
  String get noQuestsCompletedInCategory;
  String get beFirstToConquer;
  String get tip;

  // ─── Reward Store ──────────────────────────────────────────
  String get questShop;
  String get shop;
  String get history;
  String get noRewardsYet;
  String get stockTheShop;
  String get askParentToStock;
  String get addFirstReward;
  String get addNewReward;
  String get buy;
  String get noPurchasesYet;
  String get noPurchasesSubtitle;
  String get rewardName;
  String get rewardNameHint;
  String get rewardDescOptional;
  String get costCoins;
  String get addReward;
  String get icon;
  String buyConfirm(String title);
  String get cost;
  String balanceAfter(int amount);
  String purchasedReward(String title);
  String get purchaseFailed;
  String rewardAdded(String name);
  String get failedToAddReward;
  String get pleaseEnterNameAndCost;
  String get unknownReward;

  // ─── Redemption Status ─────────────────────────────────────
  String get pending;
  String get approved;
  String get rejected;

  // ─── Family Settings ───────────────────────────────────────
  String get familyHQ;
  String get familyInviteCode;
  String get shareCodeSubtitle;
  String get codeCopied;
  String get members;
  String get notifications;
  String get taskUpdates;
  String get taskUpdatesDesc;
  String get streakReminders;
  String get streakRemindersDesc;
  String get achievements;
  String get achievementsDesc;
  String get weeklySummary;
  String get weeklySummaryDesc;
  String get leaveFamily;
  String get leaveFamilyTitle;
  String get leaveFamilyBody;
  String get stay;
  String get leave;
  String get leftFamily;
  String get dangerZone;
  String get dangerZoneDesc;
  String get deleteFamilyButton;
  String get deleteFamilyTitle;
  String deleteFamilyBody(String name);
  String get deleteForever;
  String get familyDeleted;
  String get editFamilyName;
  String get familyNameLabel;
  String familyNameUpdated(String name);
  String memberRoleChanged(String name, String role);
  String get admin;
  String get member;
  String get junior;
  String get language;

  // ─── Notifications / Activity Feed ─────────────────────────
  String get activityFeed;
  String newNotifications(int count);
  String get markAllRead;
  String get allMarkedRead;
  String get noNotificationsYet;
  String get noNotificationsSubtitle;
  String get today;
  String get yesterday;
  String get thisWeekLabel;
  String get older;
  String get justNow;
  String minutesAgo(int minutes);
  String hoursAgo(int hours);
  String daysAgo(int d);

  // ─── Weekly Report ─────────────────────────────────────────
  String get battleReport;
  String get thisWeekReport;
  String get lastWeekReport;
  String get familyOverview;
  String get questsDoneReport;
  String get pointsEarned;
  String get activeMembers;
  String get topPerformer;
  String get memberBreakdown;
  String questsAndPoints(int quests, int points, int target);
  String get categoryBreakdown;
  String get dailyBreakdown;
  String get shareReport;
  String get shareComingSoon;

  // ─── Streak Banner ─────────────────────────────────────────
  String get firstQuestBonus;
  String get firstQuestBonusSubtitle;
  String dayStreak(int count);
  String daysForBonus(int count);
  String get keepTheFireGoing;
  String dayStreakMilestone(int count);
  String get streakBonusEarned;

  // ─── Tip Dialog ────────────────────────────────────────────
  String get sendATip;
  String sentPointsTo(int amount, String name);
  String get generosityReward;
  String get minimumTipError;
  String notEnoughCoins(int balance);
  String yourBalance(int balance);
  String get sendTip;

  // ─── Proof Picker ──────────────────────────────────────────
  String get addProof;
  String get showQuestComplete;
  String get takePhoto;
  String get recordVideo;
  String get chooseFromGallery;
  String get removePhoto;
  String get proofUploaded;
  String get replace;
  String get upload;
  String get tapToAddProof;
  String uploading(int percent);
  String get proofUploadedSuccess;
  String get uploadFailed;

  // ─── Quest Card ────────────────────────────────────────────
  String get completedStatus;
  String get inProgressStatus;
  String get takenStatus;
  String get availableStatus;
  String get doneButton;
  String get acceptButton;
  String get acceptQuestButton;

  // ─── Player HUD ────────────────────────────────────────────
  String dayStreakLabel(int count);
  String get thisWeekPoints;

  // ─── Main Shell / Nav ──────────────────────────────────────
  String get navHome;
  String get navQuests;
  String get navBoard;
  String get navShop;
  String get navProfile;

  // ─── Level Titles ──────────────────────────────────────────
  String get levelRookieHelper;
  String get levelTaskApprentice;
  String get levelChoreChampion;
  String get levelHouseHero;
  String get levelDomesticLegend;
  String get levelMasterOfHouse;
  String get levelSupremeOverlord;
  String get levelHouseholdDeity;
  List<String> get levelTitles;

  // ─── Time Slot Labels ──────────────────────────────────────
  String get morningLabel;
  String get afternoonLabel;
  String get eveningLabel;
  String get anytimeLabel;
  Map<String, String> get timeSlotLabels;

  // ─── Category Names ────────────────────────────────────────
  Map<String, String> get categoryNames;

  // ─── Task Template Titles ──────────────────────────────────
  Map<String, String> get taskTemplateTitles;

  // ─── Achievement Names & Descriptions ──────────────────────
  Map<String, String> get achievementNames;
  Map<String, String> get achievementDescriptions;

  // ─── Splash ────────────────────────────────────────────────
  String get choresMadeFun;

  // ─── Day Labels ────────────────────────────────────────────
  List<String> get dayLabelsShort; // M, T, W, T, F, S, S
  List<String> get dayLabelsMedium; // Mon, Tue, ...

  // ─── Notification Types (sample) ───────────────────────────
  String get questCompleteNotif;
  String get streakMilestoneNotif;
  String get questClaimedNotif;
  String get achievementUnlockedNotif;
  String get rewardPurchasedNotif;
  String get newFamilyMemberNotif;
  String get weeklyBattleReportNotif;

  // ─── Age Gate ──────────────────────────────────────────────
  String get ageGateTitle;
  String get ageGateSubtitle;
  String get dateOfBirth;
  String get dateHintDD;
  String get dateHintMM;
  String get dateHintYYYY;
  String get invalidDateError;
  String get tooYoungError;
  String get underageInviteOnly;
  String get underageJoinFamily;
  String get confirmParentError;
  String get continueButton;
  String get orDivider;
  String get imAParent;
  String get parentSetupText;
  String get parentConfirmText;
  String get continueAsParent;

  // ─── Account Settings ──────────────────────────────────────
  String get accountSettingsTitle;
  String get legalSection;
  String get privacyPolicyTitle;
  String get termsOfServiceTitle;
  String get accountActionsSection;
  String get deleteAccountLabel;
  String get deleteAccountDesc;
  String get removeSelfFromFamily;
  String get leaveFamilyDialogBody;
  String get youHaveLeftFamily;
  String failedToLeaveFamily(String error);
  String get deleteAccountTitle;
  String get deleteAccountBody;
  String failedToDeleteAccount(String error);

  // ─── Shopping List ─────────────────────────────────────────
  String get shoppingListTitle;
  String get shoppingListSubtitle;
  String get pendingTab;
  String get doneCheckTab;
  String get clearDone;
  String get noCompletedItemsYet;
  String get shoppingListEmpty;
  String get addItem;
  String get whatDoYouNeed;
  String get quantityHint;
  String get categoryLabel;
  String get addToList;
  String get clearDoneItemsTitle;
  String get clearDoneItemsBody;
  String get clearButton;
  String addedByLabel(String name);
  String doneByLabel(String name);
  String get someoneLabel;
  String get noMemberProfileFound;

  // ─── Validation / Misc ──────────────────────────────────────
  String get enterValidPhone;
  String get alreadyAdded;
  String get errorLoadingRewards;
  String get couldNotLoadTipHistory;
  String get couldNotLoadActivity;
  String get couldNotLoadMembers;
  String get noFamilyFound;
  String get buyEmoji;

  // ─── Privacy Policy & Terms (titles only) ──────────────────
  String get lastUpdatedJan2025;

  // ─── Sign In (hardcoded bits) ──────────────────────────────
  String weSentCodeTo(String phone);
  String get byContPrefix;
  String get termsOfServiceLink;
  String get andWord;
  String get privacyPolicyLink;

  // ─── Task Detail (hardcoded bits) ──────────────────────────
  String get questNotFound;
  String get noMemberProfile;
  String get photoUnavailable;
  String get questCompleteLabel;
  String failedToClaimQuestError(String error);
  String failedToCompleteQuestError(String error);

  // ─── Off Days ───────────────────────────────────────────────
  String get offDays;
  String get myOffDays;
  String get addOffDays;
  String get noOffDaysSet;
  String get offDaysBanner;
  String get removeOffDays;
  String offDaysRange(String from, String to);
  String memberAway(String name);
  String get offDaysSaved;
  String get pendingApproval;
  String get approveOffDays;
  String get rejectOffDays;
  String get offDaysPending;
  String get offDaysApproved;
  String get offDaysRejected;
  String get reason;
  String get selectMemberForOffDays;
  String get pendingRequests;
  String offDaysFor(String name);
  String get noPendingRequests;
  String get offDayRequestSent;

  // ─── Act As / Member Switcher ──────────────────────────────
  String get actingAs;
  String get switchMember;
  String get actAsMyself;
  String get selectMember;
  String actingAsBanner(String name);
  String get onlyAdminsCanSwitch;
}
