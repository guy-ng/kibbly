import 'app_strings.dart';

class HeStrings extends AppStrings {
  const HeStrings();

  // ─── General / App ─────────────────────────────────────────
  @override String get appName => 'Kibbly';
  @override String get appTagline => '!משימות בית בכיף';
  @override String get loading => '...טוען';
  @override String get error => 'שגיאה';
  @override String get somethingWentWrong => 'משהו השתבש 😕';
  @override String get cancel => 'ביטול';
  @override String get save => 'שמירה';
  @override String get delete => 'מחיקה';
  @override String get done => 'סיום';
  @override String get skip => 'דלג';
  @override String get next => 'הבא';
  @override String get back => 'חזרה';
  @override String get confirm => 'אישור';
  @override String get ok => 'אוקיי';
  @override String get yes => 'כן';
  @override String get no => 'לא';
  @override String get retry => 'נסה שוב';
  @override String get close => 'סגירה';
  @override String get search => 'חיפוש';
  @override String get all => 'הכל';
  @override String get you => 'אתה';

  // ─── Onboarding ────────────────────────────────────────────
  @override String get onboardingTitle1 => 'הפכו משימות\nלהרפתקאות!';
  @override String get onboardingSubtitle1 => 'בלי נודניקים — המשימות הופכות לאתגרים שכולם באמת רוצים לעשות.';
  @override String get onboardingTitle2 => 'צברו נקודות\nועלו שלב!';
  @override String get onboardingSubtitle2 => 'השלימו משימות כדי לצבור XP, לטפס בטבלה ולפתוח פרסים מגניבים.';
  @override String get onboardingTitle3 => 'המשפחה שלכם,\nהקבוצה שלכם!';
  @override String get onboardingSubtitle3 => 'עבדו יחד, התחרו בכיף, וגרמו לבית לזרוח כצוות.';
  @override String get getStarted => '!יאללה מתחילים';

  // ─── Sign In ───────────────────────────────────────────────
  @override String get welcomeToKibbly => '!ברוכים הבאים ל-Kibbly';
  @override String get enterPhoneNumber => 'הזינו מספר טלפון כדי להתחיל';
  @override String get enterTheCode => 'הזינו את הקוד';
  @override String get weSentCode => 'שלחנו קוד בן 6 ספרות ל-';
  @override String get sendCode => '📲 שלחו קוד';
  @override String get verify => '✓ אימות';
  @override String get changeNumber => 'שנו מספר';
  @override String get resendCode => 'שלחו שוב';
  @override String get chooseCountry => 'בחירת מדינה';
  @override String get pleaseEnterPhone => 'נא להזין מספר טלפון';
  @override String get pleaseEnterCode => 'נא להזין את הקוד בן 6 הספרות';
  @override String get termsText => 'בהמשך, אתם מסכימים לתנאי השימוש ומדיניות הפרטיות';

  // ─── Create / Join Family ──────────────────────────────────
  @override String get createYourFamilySquad => '!צרו את\nצוות המשפחה';
  @override String get createFamilySubtitle => 'זה הצוות שלכם. בחרו שם שגורם\nלכולם לחייך 😊';
  @override String get familyNameHint => 'משפחת האלופים';
  @override String get createFamily => '🎉 !צור משפחה';
  @override String get alreadyHaveCode => 'יש לכם קוד? ';
  @override String get joinFamily => 'הצטרפו למשפחה';
  @override String get joinAFamily => 'הצטרפות למשפחה';
  @override String get joinFamilySubtitle => 'בקשו מהמנהל את קוד\nההזמנה והזינו אותו כאן';
  @override String get inviteCodeHint => 'ABC123';
  @override String get lookUpCode => '🔍 חפשו קוד';
  @override String get joinThisFamily => '🎉 !הצטרפו למשפחה';
  @override String get wantToStartFresh => 'רוצים להתחיל מחדש? ';
  @override String get funTip => '💡 !טיפ מגניב';
  @override String get funTipContent => 'שמות יצירתיים למשפחה זה הרבה יותר כיף! נסו דברים כמו "כוח המשימות" או "גיבורי הבית" 🦸';
  @override String get photoComingSoon => '📸 !העלאת תמונה בקרוב';
  @override String get giveFamilyName => '🏠 !תנו למשפחה שלכם שם';
  @override String get nameMinChars => 'השם צריך להיות לפחות 2 תווים';
  @override String get enterFullCode => 'הזינו את הקוד המלא בן 6 תווים';
  @override String familyPreviewMembers(int count) => '$count ${count == 1 ? 'חבר' : 'חברים'}';
  @override String get readyForYou => '!מחכים לך';

  // ─── Invite Members ────────────────────────────────────────
  @override String familyIsReady(String familyName) => '$familyName\n!מוכנה';
  @override String get inviteFamilyMembers => 'עכשיו הזמינו את בני המשפחה\nלהצטרף לצוות!';
  @override String get yourInviteCode => 'קוד ההזמנה שלכם';
  @override String get copy => 'העתק';
  @override String get copied => '!הועתק';
  @override String get share => 'שתפו';
  @override String get inviteByPhone => 'הזמנה לפי מספר טלפון';
  @override String get invitePending => 'הזמנה ממתינה';
  @override String get inviteCodeCopied => '!קוד ההזמנה הועתק';
  @override String get inviteMessageCopied => '!הודעת ההזמנה הועתקה — הדביקו ב-SMS או בוואטסאפ';
  @override String sendInvites(int count) => 'שלחו $count ${count == 1 ? 'הזמנה' : 'הזמנות'}';
  @override String get doneLetGo => '🚀 !סיימנו — יאללה';
  @override String get allSetLetGo => '🚀 !הכל מוכן — יאללה';
  @override String get skipForNow => 'דלגו בינתיים';
  @override String get inviteNewMember => 'הזמינו חבר חדש';

  // ─── Home / Dashboard ──────────────────────────────────────
  @override String get dailyQuests => '⚔️ משימות היום';
  @override String get noQuestsToday => '!אין משימות היום';
  @override String get noQuestsSubtitle => 'בידקו שוב מאוחר יותר או בקשו ממנהל\nהמשפחה להוסיף משימות.';
  @override String get allQuestsComplete => '🎉 !כל המשימות הושלמו';
  @override String get familyLeaderboard => '🏆 טבלת המשפחה';
  @override String get viewAll => '← ראו הכל';
  @override String pts(int points) => '$points נק׳';
  @override String get questComplete => '🎉 !המשימה הושלמה ';
  @override String questCompletePoints(int points) => '+$points נק׳';
  @override String get failedToClaimQuest => 'לא הצלחנו לתפוס את המשימה';
  @override String get failedToCompleteQuest => 'לא הצלחנו להשלים את המשימה';

  // ─── Quest Sections (Time Slots) ───────────────────────────
  @override String get morningQuests => 'משימות בוקר';
  @override String get afternoonQuests => 'משימות צהריים';
  @override String get eveningQuests => 'משימות ערב';
  @override String get anytimeQuests => 'משימות פתוחות';

  // ─── Task Board / Quest Log ────────────────────────────────
  @override String get questLog => '📜 לוח משימות';
  @override String get available => 'זמינות';
  @override String get myQuests => 'המשימות שלי';
  @override String get completed => 'הושלמו';
  @override String get activeFilter => 'הכל';
  @override String activeFilters(int count) => '$count פעילים';
  @override String get noQuestsAvailable => '!אין משימות זמינות';
  @override String get noQuestsAvailableSubtitle => 'כל המשימות נתפסו או הושלמו.\n!חזרו מאוחר יותר, הרפתקן';
  @override String get noActiveQuests => 'אין משימות פעילות';
  @override String get noActiveQuestsSubtitle => 'עברו ללשונית הזמינות\n!ותפסו כמה משימות';
  @override String get noCompletedQuests => 'עדיין אין משימות שהושלמו';
  @override String get noCompletedQuestsSubtitle => 'השלימו כמה משימות כדי לראות\n!את הניצחונות שלכם כאן';
  @override String get questLogError => 'שגיאה בלוח המשימות';
  @override String get questAccepted => '⚔️ !המשימה התקבלה';

  // ─── Time Slots ────────────────────────────────────────────
  @override String get morning => 'בוקר';
  @override String get afternoon => 'צהריים';
  @override String get evening => 'ערב';
  @override String get anytime => 'בכל זמן';

  // ─── Categories ────────────────────────────────────────────
  @override String get kitchen => 'מטבח';
  @override String get bathroom => 'חדר אמבטיה';
  @override String get bedroom => 'חדר שינה';
  @override String get laundry => 'כביסה';
  @override String get yardAndOutdoor => 'חצר וחוץ';
  @override String get pets => 'חיות מחמד';
  @override String get general => 'כללי';

  // ─── Task Detail ───────────────────────────────────────────
  @override String get questDetails => 'פרטי המשימה';
  @override String get questDescription => '📝 תיאור המשימה';
  @override String get noDescription => 'אין תיאור. פשוט תעשו את המשימה, הרפתקנים! 🗡️';
  @override String get photoProofRequired => 'נדרשת הוכחת תמונה';
  @override String get questChampion => '🛡️ אלוף המשימה';
  @override String get questCompleted => '!המשימה הושלמה';
  @override String get inProgress => '...בתהליך';
  @override String get assigned => 'שויך';
  @override String get openQuest => 'משימה פתוחה';
  @override String get anyoneCanClaim => '!כל אחד יכול לתפוס את המשימה';
  @override String get questSchedule => '📅 לוח זמנים';
  @override String get photoProof => '📸 הוכחת תמונה';
  @override String get noPhotoUploaded => 'עדיין לא הועלתה תמונה';
  @override String get questHistory => '📖 יומן המשימה';
  @override String get questCreated => 'המשימה נוצרה';
  @override String claimedQuest(String name) => '$name תפס/ה את המשימה';
  @override String get questCompletedLog => '!המשימה הושלמה';
  @override String get editQuest => 'עריכת משימה';
  @override String get deleteQuest => 'מחיקה';
  @override String get acceptQuest => '⚔️ !קבלתי';
  @override String get completeQuest => '✅ !סיימתי';
  @override String get questTaken => 'המשימה תפוסה';
  @override String ptsEarned(int points) => '!נצברו +$points נק׳';

  // ─── Delete Dialog ─────────────────────────────────────────
  @override String get deleteQuestTitle => '🗑️ למחוק את המשימה?';
  @override String deleteQuestConfirm(String title) => 'בטוחים שרוצים למחוק את "$title"?\nפעולה זו לא ניתנת לביטול.';
  @override String get questDeleted => '🗑️ המשימה נמחקה';

  // ─── Difficulty ────────────────────────────────────────────
  @override String get easy => 'קלה';
  @override String get medium => 'בינונית';
  @override String get hard => 'קשה';
  @override String get epic => 'אפית';

  // ─── Schedule ──────────────────────────────────────────────
  @override String get oneTime => '📌 חד-פעמי';
  @override String get daily => '🔄 יומי';
  @override String get weekly => '📅 שבועי';
  @override String get custom => '⚙️ מותאם';

  // ─── Create/Edit Task ──────────────────────────────────────
  @override String get forgeNewQuest => '⚒️ יצירת משימה חדשה';
  @override String get editQuestTitle => '✏️ עריכת משימה';
  @override String get questName => '📝 שם המשימה';
  @override String get questNameHint => 'למשל, להוריד את הזבל';
  @override String get descriptionOptional => '📖 תיאור (אופציונלי)';
  @override String get descriptionHint => 'הוראות או פרטים נוספים...';
  @override String get category => '🏷️ קטגוריה';
  @override String get difficulty => '⭐ רמת קושי';
  @override String get schedule => '📅 תזמון';
  @override String get timeSlot => '🕐 זמן ביצוע';
  @override String get assignTo => '👤 שיוך ל';
  @override String get anyone => 'כל אחד';
  @override String get requirePhotoProof => 'דרשו הוכחת תמונה';
  @override String get deadlineOptional => 'דדליין (אופציונלי)';
  @override String get minimumAge => 'גיל מינימלי (אופציונלי)';
  @override String get questPreview => '👁️ תצוגה מקדימה';
  @override String get createQuestButton => '⚔️ !צרו משימה';
  @override String get saveChanges => '✅ שמירת שינויים';
  @override String get questNeedsName => '!כל משימה צריכה שם';
  @override String get nameMinThreeChars => '!לפחות 3 תווים, גיבור';
  @override String points(int pts) => '$pts נקודות';
  @override String get questUpdated => '!✅ המשימה עודכנה';
  @override String get questCreatedSuccess => '!⚔️ המשימה נוצרה';
  @override String get failedToSaveQuest => 'לא הצלחנו לשמור את המשימה';

  // ─── Profile ───────────────────────────────────────────────
  @override String get heroProfile => '🛡️ פרופיל הגיבור';
  @override String get editProfileComingSoon => '!✏️ עריכת פרופיל בקרוב';
  @override String adventurerSince(String date) => 'הרפתקן/ית מאז $date';
  @override String get experiencePoints => '⚡ נקודות ניסיון';
  @override String get xpTotal => 'XP סה"כ';
  @override String get heroStats => '📊 סטטיסטיקות הגיבור';
  @override String get totalXp => 'סה"כ XP';
  @override String get level => 'שלב';
  @override String get questsDone => 'משימות שהושלמו';
  @override String get streak => 'רצף';
  @override String get bestStreak => 'רצף שיא';
  @override String get badges => 'תגים';
  @override String get thisWeek => '📈 השבוע';
  @override String get tipHistory => '🎁 היסטוריית טיפים';
  @override String get noTipsYet => '!עדיין אין טיפים';
  @override String get sendTipFromLeaderboard => '🏆 שלחו טיפ מטבלת התוצאות';
  @override String get achievementShowcase => '🏅 ויטרינת ההישגים';
  @override String get recentActivity => '📜 פעילות אחרונה';
  @override String get noQuestsCompletedYet => '!עדיין לא השלמתם משימות';
  @override String get goClaimSomeQuests => '!לכו תתפסו כמה משימות, הרפתקנים';
  @override String sentTo(String name) => 'נשלח ל-$name';
  @override String receivedFrom(String name) => 'התקבל מ-$name';
  @override String days(int count) => '$count ימים';

  // ─── Leaderboard ───────────────────────────────────────────
  @override String get hallOfFame => '🏆 היכל התהילה';
  @override String get family => 'משפחה';
  @override String get weeklyTab => '📅 שבועי';
  @override String get allTimeTab => '⭐ כל הזמנים';
  @override String get categoryTab => '🏷️ קטגוריה';
  @override String get youreTheChampion => '!אתם האלופים';
  @override String get inviteMoreMembers => 'הזמינו עוד בני משפחה כדי\n!שהתחרות תהיה יותר מרגשת';
  @override String get noQuestsCompletedInCategory => '!עדיין לא הושלמו משימות';
  @override String get beFirstToConquer => '!היו הראשונים לכבוש את הקטגוריה הזו';
  @override String get tip => 'טיפ';

  // ─── Reward Store ──────────────────────────────────────────
  @override String get questShop => '🎁 חנות הפרסים';
  @override String get shop => '🛒 חנות';
  @override String get history => '📜 היסטוריה';
  @override String get noRewardsYet => '!עדיין אין פרסים';
  @override String get stockTheShop => 'מלאו את החנות בפרסים\n!שהמשפחה תוכל להרוויח';
  @override String get askParentToStock => '🏪 בקשו מהורה למלא את החנות';
  @override String get addFirstReward => 'הוסיפו פרס ראשון';
  @override String get addNewReward => 'הוסיפו פרס חדש';
  @override String get buy => 'קנו';
  @override String get noPurchasesYet => '!עדיין אין רכישות';
  @override String get noPurchasesSubtitle => 'השלימו משימות, צברו מטבעות,\n!🛍️ וקנו פרסים';
  @override String get rewardName => 'שם הפרס';
  @override String get rewardNameHint => 'למשל, 30 דק׳ מסך';
  @override String get rewardDescOptional => 'תיאור (אופציונלי)';
  @override String get costCoins => 'מחיר (מטבעות)';
  @override String get addReward => 'הוסיפו פרס';
  @override String get icon => 'אייקון';
  @override String buyConfirm(String title) => 'לקנות את "$title"?';
  @override String get cost => ':מחיר';
  @override String balanceAfter(int amount) => 'יתרה אחרי: 🪙 $amount';
  @override String purchasedReward(String title) => '!"$title" נרכש';
  @override String get purchaseFailed => 'הרכישה נכשלה';
  @override String rewardAdded(String name) => '!הפרס "$name" נוסף';
  @override String get failedToAddReward => 'לא הצלחנו להוסיף פרס';
  @override String get pleaseEnterNameAndCost => 'נא להזין שם ומחיר תקין';
  @override String get unknownReward => 'פרס לא ידוע';

  // ─── Redemption Status ─────────────────────────────────────
  @override String get pending => '⏳ ממתין';
  @override String get approved => '✅ אושר';
  @override String get rejected => '❌ נדחה';

  // ─── Family Settings ───────────────────────────────────────
  @override String get familyHQ => '⚙️ מטה המשפחה';
  @override String get familyInviteCode => '🔑 קוד הזמנה למשפחה';
  @override String get shareCodeSubtitle => 'שתפו את הקוד כדי להזמין חברים חדשים';
  @override String get codeCopied => '!📋 הקוד הועתק';
  @override String get members => '👥 חברי משפחה';
  @override String get notifications => '🔔 התראות';
  @override String get taskUpdates => '🎯 עדכוני משימות';
  @override String get taskUpdatesDesc => 'כשמשימות נתפסות או מושלמות';
  @override String get streakReminders => '🔥 תזכורות רצף';
  @override String get streakRemindersDesc => '!אל תפסידו את הרצף';
  @override String get achievements => '🏅 הישגים';
  @override String get achievementsDesc => 'כשפותחים משהו חדש';
  @override String get weeklySummary => '📊 סיכום שבועי';
  @override String get weeklySummaryDesc => 'סיכום ערב יום ראשון';
  @override String get leaveFamily => 'עזיבת משפחה';
  @override String get leaveFamilyTitle => '👋 לעזוב את המשפחה?';
  @override String get leaveFamilyBody => 'תאבדו גישה לכל המשימות, הפרסים וטבלאות התוצאות. ההתקדמות שלכם תישמר אם תצטרפו מחדש.';
  @override String get stay => 'להישאר';
  @override String get leave => 'לעזוב';
  @override String get leftFamily => 'עזבתם את המשפחה';
  @override String get dangerZone => '⚠️ אזור מסוכן';
  @override String get dangerZoneDesc => 'פעולה זו לא ניתנת לביטול. כל נתוני המשפחה יימחקו לצמיתות.';
  @override String get deleteFamilyButton => 'מחקו משפחה';
  @override String get deleteFamilyTitle => '⚠️ למחוק את המשפחה?';
  @override String deleteFamilyBody(String name) => 'זה ימחק לצמיתות את "$name" ואת כל הנתונים. כל החברים יאבדו גישה. אי אפשר לבטל!';
  @override String get deleteForever => 'מחקו לצמיתות';
  @override String get familyDeleted => 'המשפחה נמחקה';
  @override String get editFamilyName => '✏️ עריכת שם המשפחה';
  @override String get familyNameLabel => 'שם המשפחה';
  @override String familyNameUpdated(String name) => 'שם המשפחה עודכן ל-"$name"';
  @override String memberRoleChanged(String name, String role) => '$name הוא עכשיו $role';
  @override String get admin => 'מנהל';
  @override String get member => 'חבר';
  @override String get junior => 'ג׳וניור';
  @override String get language => '🌐 שפה';

  // ─── Notifications / Activity Feed ─────────────────────────
  @override String get activityFeed => '📢 עדכונים';
  @override String newNotifications(int count) => '$count חדשים';
  @override String get markAllRead => 'סמנו הכל כנקרא';
  @override String get allMarkedRead => '✅ הכל סומן כנקרא';
  @override String get noNotificationsYet => 'עדיין אין התראות';
  @override String get noNotificationsSubtitle => 'התחילו להשלים משימות כדי לראות\n!⚔️ את העדכונים פה';
  @override String get today => 'היום';
  @override String get yesterday => 'אתמול';
  @override String get thisWeekLabel => 'השבוע';
  @override String get older => 'ישן יותר';
  @override String get justNow => 'עכשיו';
  @override String minutesAgo(int minutes) => 'לפני $minutes דק׳';
  @override String hoursAgo(int hours) => 'לפני $hours שע׳';
  @override String daysAgo(int d) => 'לפני $d ימים';

  // ─── Weekly Report ─────────────────────────────────────────
  @override String get battleReport => '📊 דוח שבועי';
  @override String get thisWeekReport => 'השבוע';
  @override String get lastWeekReport => 'שבוע שעבר';
  @override String get familyOverview => '🏰 סקירת המשפחה';
  @override String get questsDoneReport => 'משימות שהושלמו';
  @override String get pointsEarned => 'נקודות שנצברו';
  @override String get activeMembers => 'חברים פעילים';
  @override String get topPerformer => '⭐ מצטיין/ת השבוע';
  @override String get memberBreakdown => '👥 פירוט לפי חבר';
  @override String questsAndPoints(int quests, int points, int target) => '$quests משימות · $points/$target נק׳';
  @override String get categoryBreakdown => '🏷️ פירוט לפי קטגוריה';
  @override String get dailyBreakdown => '📅 פירוט יומי';
  @override String get shareReport => 'שתפו דוח';
  @override String get shareComingSoon => '!📤 שיתוף בקרוב';

  // ─── Streak Banner ─────────────────────────────────────────
  @override String get firstQuestBonus => '!בונוס משימה ראשונה';
  @override String get firstQuestBonusSubtitle => '+1 נקודה על המשימה הראשונה היום';
  @override String dayStreak(int count) => '!רצף של $count ימים';
  @override String daysForBonus(int count) => 'עוד $count ${count > 1 ? 'ימים' : 'יום'} לבונוס +10!';
  @override String get keepTheFireGoing => '!שמרו על האש';
  @override String dayStreakMilestone(int count) => '!שיא רצף — $count ימים';
  @override String get streakBonusEarned => '!+10 נקודות בונוס נצברו! אתם על אש';

  // ─── Tip Dialog ────────────────────────────────────────────
  @override String get sendATip => '🎁 שלחו טיפ';
  @override String sentPointsTo(int amount, String name) => '!שלחתם $amount נקודות ל-$name';
  @override String get generosityReward => '✨ נדיבות זה הפרס הכי טוב';
  @override String get minimumTipError => 'מינימום טיפ הוא נקודה אחת';
  @override String notEnoughCoins(int balance) => 'אין מספיק מטבעות! יש לכם $balance 🪙';
  @override String yourBalance(int balance) => 'היתרה שלכם: $balance מטבעות';
  @override String get sendTip => '🎁 שלחו טיפ';

  // ─── Proof Picker ──────────────────────────────────────────
  @override String get addProof => '📸 הוסיפו הוכחה';
  @override String get showQuestComplete => '!הראו שהשלמתם את המשימה';
  @override String get takePhoto => 'צלמו תמונה';
  @override String get recordVideo => 'צלמו סרטון';
  @override String get chooseFromGallery => 'בחרו מהגלריה';
  @override String get removePhoto => 'הסרת תמונה';
  @override String get proofUploaded => '✅ ההוכחה הועלתה';
  @override String get replace => 'החליפו';
  @override String get upload => 'העלאה';
  @override String get tapToAddProof => 'לחצו להוספת הוכחת תמונה/סרטון';
  @override String uploading(int percent) => '...$percent% מעלה';
  @override String get proofUploadedSuccess => '!📸 ההוכחה הועלתה';
  @override String get uploadFailed => 'ההעלאה נכשלה';

  // ─── Quest Card ────────────────────────────────────────────
  @override String get completedStatus => '✓ הושלמה';
  @override String get inProgressStatus => 'בתהליך';
  @override String get takenStatus => 'תפוסה';
  @override String get availableStatus => 'זמינה';
  @override String get doneButton => '!✓ סיימתי';
  @override String get acceptButton => '!קבלתי';
  @override String get acceptQuestButton => '⚔️ !קבלתי';

  // ─── Player HUD ────────────────────────────────────────────
  @override String dayStreakLabel(int count) => 'רצף של $count ימים';
  @override String get thisWeekPoints => 'השבוע';

  // ─── Main Shell / Nav ──────────────────────────────────────
  @override String get navHome => 'בית';
  @override String get navQuests => 'משימות';
  @override String get navBoard => 'טבלה';
  @override String get navShop => 'חנות';
  @override String get navProfile => 'פרופיל';

  // ─── Level Titles ──────────────────────────────────────────
  @override String get levelRookieHelper => 'עוזר מתחיל';
  @override String get levelTaskApprentice => 'חניך משימות';
  @override String get levelChoreChampion => 'אלוף המשימות';
  @override String get levelHouseHero => 'גיבור הבית';
  @override String get levelDomesticLegend => 'אגדת הבית';
  @override String get levelMasterOfHouse => 'אדון/ת הבית';
  @override String get levelSupremeOverlord => 'שליט/ת עליון/ה';
  @override String get levelHouseholdDeity => 'אלוהות ביתית';
  @override List<String> get levelTitles => [
    levelRookieHelper, levelTaskApprentice, levelChoreChampion, levelHouseHero,
    levelDomesticLegend, levelMasterOfHouse, levelSupremeOverlord, levelHouseholdDeity,
  ];

  // ─── Time Slot Labels ──────────────────────────────────────
  @override String get morningLabel => '🌅 בוקר';
  @override String get afternoonLabel => '☀️ צהריים';
  @override String get eveningLabel => '🌙 ערב';
  @override String get anytimeLabel => '🕐 בכל זמן';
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
    'Load Dishwasher': 'מלאו את מדיח הכלים',
    'Unload Dishwasher': 'רוקנו את מדיח הכלים',
    'Set the Table': 'ערכו את השולחן',
    'Clear the Table': 'פנו את השולחן',
    'Wash Dishes': 'שטפו כלים',
    'Wipe Kitchen Counters': 'נקו את השיש במטבח',
    'Take Out Garbage': 'הוציאו את הזבל',
    'Take Out Recycling': 'הוציאו את המיחזור',
    'Put Laundry In Washer': 'הכניסו כביסה למכונה',
    'Move Laundry to Dryer': 'העבירו כביסה למייבש',
    'Fold Laundry': 'קפלו כביסה',
    'Put Away Clothes': 'סדרו בגדים בארון',
    'Iron Clothes': 'גהצו בגדים',
    'Hang Laundry to Dry': 'תלו כביסה לייבוש',
    'Make Your Bed': 'הציעו את המיטה',
    'Tidy Your Room': 'סדרו את החדר',
    'Organize Closet': 'סדרו את הארון',
    'Change Bed Sheets': 'החליפו סדינים',
    'Put Away Toys': 'סדרו צעצועים',
    'Clean Bathroom Sink': 'נקו את הכיור באמבטיה',
    'Clean Toilet': 'נקו את השירותים',
    'Clean Shower / Bathtub': 'נקו את המקלחת / אמבטיה',
    'Replace Towels': 'החליפו מגבות',
    'Mop Bathroom Floor': 'ספגו את רצפת האמבטיה',
    'Water Plants': 'השקו את הצמחים',
    'Mow the Lawn': 'כסחו את הדשא',
    'Sweep Porch / Patio': 'טאטאו את המרפסת',
    'Take In Mail / Packages': 'הכניסו דואר / חבילות',
    'Walk the Dog': 'טיילו עם הכלב',
    'Feed the Pet': 'האכילו את חיית המחמד',
    'Clean Litter Box': 'נקו את ארגז החול',
    'Brush the Pet': 'הברישו את חיית המחמד',
    'Refill Water Bowl': 'מלאו קערת מים',
    'Vacuum Living Room': 'שאבו אבק בסלון',
    'Mop Floors': 'ספגו רצפות',
    'Dust Furniture': 'נקו אבק מרהיטים',
    'Organize Bookshelf': 'סדרו את מדף הספרים',
    'Wipe Windows': 'נקו חלונות',
    'Sort Mail': 'מיינו דואר',
    'Do Homework': 'עשו שיעורי בית',
    'Practice Instrument': 'תרגלו כלי נגינה',
    'Pack School Bag': 'ארזו תיק בית ספר',
    'Prepare Lunch Box': 'הכינו קופסת אוכל',
  };

  // ─── Achievement Names & Descriptions ──────────────────────
  @override Map<String, String> get achievementNames => {
    'first_steps': 'צעדים ראשונים',
    'early_riser': 'משכים/ה קום',
    'iron_streak': 'רצף ברזל',
    'diamond_streak': 'רצף יהלום',
    'jack_of_all_trades': 'שבע המלאכות',
    'speed_demon': 'שד המהירות',
    'team_player': 'שחקן/ית קבוצה',
    'perfectionist': 'פרפקציוניסט/ית',
    'overachiever': 'מפליא/ה',
    'night_owl': 'ינשוף הלילה',
  };

  @override Map<String, String> get achievementDescriptions => {
    'first_steps': 'השלימו את המשימה הראשונה',
    'early_riser': 'השלימו 5 משימות בוקר לפני 7:00',
    'iron_streak': 'רצף של 7 ימים על כל משימה',
    'diamond_streak': 'רצף של 30 יום על כל משימה',
    'jack_of_all_trades': 'השלימו משימות בכל קטגוריה',
    'speed_demon': 'הרוויחו 10 בונוסי מהירות',
    'team_player': 'עזרו לאחרים 5 פעמים',
    'perfectionist': 'עמדו ביעד שבועי 4 שבועות ברצף',
    'overachiever': 'הגיעו ל-150% מהיעד השבועי',
    'night_owl': 'השלימו את כל משימות הערב לשבוע',
  };

  // ─── Splash ────────────────────────────────────────────────
  @override String get choresMadeFun => '✨ !משימות בית בכיף';

  // ─── Day Labels ────────────────────────────────────────────
  @override List<String> get dayLabelsShort => ['ב', 'ג', 'ד', 'ה', 'ו', 'ש', 'א'];
  @override List<String> get dayLabelsMedium => ['שני', 'שלי', 'רבי', 'חמי', 'שיש', 'שבת', 'ראש'];

  // ─── Notification Types (sample) ───────────────────────────
  @override String get questCompleteNotif => '!המשימה הושלמה';
  @override String get streakMilestoneNotif => '🔥 !רצף של 5 ימים';
  @override String get questClaimedNotif => 'המשימה נתפסה';
  @override String get achievementUnlockedNotif => '!🏅 הישג חדש';
  @override String get rewardPurchasedNotif => '!פרס נרכש';
  @override String get newFamilyMemberNotif => '!חבר משפחה חדש';
  @override String get weeklyBattleReportNotif => 'דוח קרב שבועי';

  // ─── Age Gate ──────────────────────────────────────────────
  @override String get ageGateTitle => 'לפני שמתחילים';
  @override String get ageGateSubtitle => 'אנחנו צריכים לאמת את הגיל שלכם\nכדי לשמור על כולם בטוחים.';
  @override String get dateOfBirth => 'תאריך לידה';
  @override String get dateHintDD => 'יום';
  @override String get dateHintMM => 'חודש';
  @override String get dateHintYYYY => 'שנה';
  @override String get invalidDateError => 'נא להזין תאריך לידה תקין (DD/MM/YYYY).';
  @override String get tooYoungError => 'צריך להיות בגיל 13 ומעלה כדי ליצור חשבון. הורה או אפוטרופוס יכולים ליצור חשבון משפחתי ולהוסיף אתכם.';
  @override String get underageInviteOnly => 'מתחת ל-18? אין בעיה! אפשר להצטרף למשפחה אם יש לכם קוד הזמנה.';
  @override String get underageJoinFamily => '🎟️ הצטרפות עם קוד הזמנה';
  @override String get confirmParentError => 'נא לאשר שאתם הורה או אפוטרופוס חוקי.';
  @override String get continueButton => 'המשך';
  @override String get orDivider => 'או';
  @override String get imAParent => '👨‍👩‍👧‍👦 אני הורה / אפוטרופוס';
  @override String get parentSetupText => 'מגדירים את Kibbly למשפחה? תוכלו להוסיף את הילדים אחרי יצירת המשפחה.';
  @override String get parentConfirmText => 'אני מאשר/ת שאני הורה או אפוטרופוס חוקי ומסכים/ה ליצירת חשבון זה עבור המשפחה שלי.';
  @override String get continueAsParent => 'המשך כהורה';

  // ─── Account Settings ──────────────────────────────────────
  @override String get accountSettingsTitle => 'הגדרות חשבון';
  @override String get legalSection => '📋 משפטי';
  @override String get privacyPolicyTitle => 'מדיניות פרטיות';
  @override String get termsOfServiceTitle => 'תנאי שימוש';
  @override String get accountActionsSection => '⚠️ פעולות חשבון';
  @override String get deleteAccountLabel => 'מחיקת חשבון';
  @override String get deleteAccountDesc => 'מחיקה לצמיתות של החשבון וכל הנתונים המשויכים';
  @override String get removeSelfFromFamily => 'הסרה מהמשפחה הנוכחית';
  @override String get leaveFamilyDialogBody => 'תאבדו גישה לכל המשימות, הפרסים וטבלאות התוצאות. ההתקדמות שלכם תישמר אם תצטרפו מחדש.\n\nמנהלים לא יכולים לעזוב — העבירו תפקיד מנהל או מחקו את המשפחה קודם.';
  @override String get youHaveLeftFamily => 'עזבתם את המשפחה.';
  @override String failedToLeaveFamily(String error) => 'לא הצלחנו לעזוב את המשפחה: $error';
  @override String get deleteAccountTitle => '⚠️ למחוק את החשבון?';
  @override String get deleteAccountBody => 'זה ימחק לצמיתות:\n\n• פרופיל המשתמש שלכם\n• כל רשומות החברות\n• התמונות והאווטרים שהעלתם\n• חשבון ה-Firebase Auth\n\nפעולה זו לא ניתנת לביטול!';
  @override String failedToDeleteAccount(String error) => 'לא הצלחנו למחוק את החשבון: $error';

  // ─── Shopping List ─────────────────────────────────────────
  @override String get shoppingListTitle => '🛒 רשימת קניות';
  @override String get shoppingListSubtitle => 'הוסיפו מה שצריך — כל אחד יכול לקנות!';
  @override String get pendingTab => 'ממתינים';
  @override String get doneCheckTab => 'בוצע ✓';
  @override String get clearDone => 'נקה בוצעו';
  @override String get noCompletedItemsYet => 'עדיין אין פריטים שהושלמו';
  @override String get shoppingListEmpty => 'רשימת הקניות ריקה!\nלחצו + להוספת פריטים';
  @override String get addItem => 'הוסיפו פריט';
  @override String get whatDoYouNeed => 'מה צריך?';
  @override String get quantityHint => 'כמות (אופציונלי) — למשל, 2 ק״ג, בקבוק 1';
  @override String get categoryLabel => 'קטגוריה';
  @override String get addToList => 'הוסיפו לרשימה 🛒';
  @override String get clearDoneItemsTitle => 'לנקות פריטים שבוצעו?';
  @override String get clearDoneItemsBody => 'זה ימחק את כל הפריטים שהושלמו מהרשימה.';
  @override String get clearButton => 'נקה';
  @override String addedByLabel(String name) => 'נוסף על ידי $name';
  @override String doneByLabel(String name) => '✓ $name';
  @override String get someoneLabel => 'מישהו';
  @override String get noMemberProfileFound => 'לא נמצא פרופיל חבר';

  // ─── Validation / Misc ──────────────────────────────────────
  @override String get enterValidPhone => 'נא להזין מספר טלפון תקין';
  @override String get alreadyAdded => 'כבר נוסף!';
  @override String get errorLoadingRewards => 'שגיאה בטעינת הפרסים';
  @override String get couldNotLoadTipHistory => 'לא ניתן לטעון היסטוריית טיפים';
  @override String get couldNotLoadActivity => 'לא ניתן לטעון פעילות';
  @override String get couldNotLoadMembers => 'לא ניתן לטעון חברי משפחה';
  @override String get noFamilyFound => 'לא נמצאה משפחה';
  @override String get buyEmoji => '🛒 !קנו';

  // ─── Privacy Policy & Terms ────────────────────────────────
  @override String get lastUpdatedJan2025 => 'עדכון אחרון: ינואר 2025';

  // ─── Sign In (hardcoded bits) ──────────────────────────────
  @override String weSentCodeTo(String phone) => 'שלחנו קוד בן 6 ספרות ל-\n$phone';
  @override String get byContPrefix => 'בהמשך, אתם מסכימים ל';
  @override String get termsOfServiceLink => 'תנאי שימוש';
  @override String get andWord => ' ו';
  @override String get privacyPolicyLink => 'מדיניות פרטיות';

  // ─── Task Detail (hardcoded bits) ──────────────────────────
  @override String get questNotFound => '🗺️ המשימה לא נמצאה';
  @override String get noMemberProfile => 'לא נמצא פרופיל חבר';
  @override String get photoUnavailable => '📷 התמונה לא זמינה';
  @override String get questCompleteLabel => '🎉 המשימה הושלמה';
  @override String failedToClaimQuestError(String error) => 'לא הצלחנו לתפוס את המשימה: $error';
  @override String failedToCompleteQuestError(String error) => 'לא הצלחנו להשלים את המשימה: $error';

  // ─── Off Days ───────────────────────────────────────────────
  @override String get offDays => 'ימי חופש';
  @override String get myOffDays => 'הימים שלי מחוץ לבית';
  @override String get addOffDays => 'הוסף ימי חופש';
  @override String get noOffDaysSet => 'לא נקבעו ימי חופש. לחצו + להוסיף ימים שאתם לא בבית.';
  @override String get offDaysBanner => 'לא בבית';
  @override String get removeOffDays => 'הסרה';
  @override String offDaysRange(String from, String to) => '$from - $to';
  @override String memberAway(String name) => '$name לא בבית';
  @override String get offDaysSaved => 'ימי החופש נשמרו!';
  @override String get pendingApproval => 'ממתין לאישור';
  @override String get approveOffDays => 'אישור';
  @override String get rejectOffDays => 'דחייה';
  @override String get offDaysPending => 'בקשת ימי החופש שלכם ממתינה לאישור';
  @override String get offDaysApproved => 'ימי החופש אושרו!';
  @override String get offDaysRejected => 'ימי החופש נדחו';
  @override String get reason => 'סיבה (אופציונלי)';
  @override String get selectMemberForOffDays => 'בחר משתמש';
  @override String get pendingRequests => 'בקשות ממתינות';
  @override String offDaysFor(String name) => 'ימי חופש של $name';
  @override String get noPendingRequests => 'אין בקשות ממתינות';
  @override String get offDayRequestSent => 'בקשת יום חופש נשלחה לאישור!';

  // ─── Act As / Member Switcher ──────────────────────────────
  @override String get actingAs => 'פועל בשם';
  @override String get switchMember => 'החלף משתמש';
  @override String get actAsMyself => 'חזרה לעצמי';
  @override String get selectMember => 'בחר משתמש';
  @override String actingAsBanner(String name) => 'אתם פועלים בשם $name';
  @override String get onlyAdminsCanSwitch => 'רק מנהלים יכולים להחליף משתמשים';
}
