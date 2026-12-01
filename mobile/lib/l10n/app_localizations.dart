import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en'),
  ];

  String get appTitle;
  String get welcomeTitle;
  String get welcomeSubtitle;
  String get iAmParent;
  String get iAmChild;
  String get language;
  String get spanish;
  String get english;
  String get continueButton;
  String get cancel;
  String get save;
  String get create;
  String get delete;
  String get back;
  String get parentDashboard;
  String get parentDashboardSubtitle;
  String get myChildren;
  String get addChild;
  String get noChildrenYet;
  String get noChildrenHint;
  String get createFirstChild;
  String get createChildTitle;
  String get createChildSubtitle;
  String get childName;
  String get childNameHint;
  String get childPin;
  String get childPinHint;
  String get chooseAvatar;
  String get childCreated;
  String get level;
  String get coins;
  String get xp;
  String get childLoginTitle;
  String get childLoginSubtitle;
  String get enterPin;
  String get wrongPin;
  String get selectProfile;
  String get noProfilesAvailable;
  String get childHomeTitle;
  String get childHomeSubtitle;
  String get questsComingSoon;
  String get questsComingSoonHint;
  String get logout;
  String get settings;
  String get errorGeneric;
  String get nameRequired;
  String get pinRequired;
  String get pinMustBeDigits;

  String get createQuestTitle;
  String get createQuestSubtitle;
  String get createQuestButton;
  String get questTitle;
  String get questTitleHint;
  String get questDescription;
  String get questDescriptionHint;
  String get assignToHero;
  String get selectHeroFirst;
  String get questCategory;
  String get questTitleRequired;
  String get questCreated;
  String get xpReward;
  String get coinReward;
  String get myQuests;
  String get noQuestsYet;
  String get questDetail;
  String get acceptQuest;
  String get submitEvidence;
  String get sendEvidence;
  String get evidenceText;
  String get evidenceTextHint;
  String get evidenceRequired;
  String get evidenceSubmitted;
  String get submitEvidenceTitle;
  String get addPhoto;
  String get evidenceLabel;
  String get waitingParentReview;
  String get questApprovedMsg;
  String get questRejectedMsg;
  String get reviewQueue;
  String get noReviewsPending;
  String get reviewQuest;
  String get reviewComment;
  String get reviewCommentHint;
  String get approveQuest;
  String get rejectQuest;
  String get catSpiritual;
  String get catService;
  String get catFamily;
  String get catHealth;
  String get catStudy;
  String get catResponsibility;
  String get statusPending;
  String get statusAccepted;
  String get statusInReview;
  String get statusApproved;
  String get statusRejected;

  String get rewardsCatalog;
  String get createRewardTitle;
  String get createRewardSubtitle;
  String get createRewardButton;
  String get rewardTitle;
  String get rewardTitleHint;
  String get rewardDescription;
  String get rewardDescriptionHint;
  String get rewardCost;
  String get chooseRewardIcon;
  String get rewardTitleRequired;
  String get rewardCreated;
  String get rewardShop;
  String get availableRewards;
  String get noRewardsYet;
  String get notEnoughCoins;
  String get redemptionRequested;
  String get pendingRedemptions;
  String get noPendingRedemptions;
  String get myRedemptions;
  String get noRedemptionsYet;
  String get redemptionPending;
  String get redemptionFulfilled;
  String get redemptionCancelled;

  String get addAttachment;
  String get evidencePhoto;
  String get evidenceVideo;
  String get evidenceFile;
  String get evidenceAttachment;
  String get evidenceFileTooLarge;
  String get evidencePdf;
  String get viewEvidence;
  String get evidenceVideoUnavailable;

  String get redemptionLedger;
  String get redemptionLedgerParentHint;
  String get redemptionLedgerChildHint;
  String get redemptionRequestedDate;
  String get redemptionResolvedDate;
  String get markDelivered;
  String get openRedemptionLedger;

  String get kingdomMascotName;
  String get kingdomMascotGreeting1;
  String get kingdomMascotGreeting2;
  String get kingdomMascotGreeting3;

  String get demoBannerTitle;
  String get demoBannerHeroes;
  String get demoBannerParent;

  String get dailyQuestToggle;
  String get dailyQuestToggleHint;
  String get dailyQuestBadge;
  String get guildBoardTitle;
  String get guildBoardSubtitle;
  String get guildBoardEmpty;
  String get guildDailyQuests;
  String get guildSpecialQuests;
  String get questHistory;

  String get heroJournalTitle;
  String get experience;
  String get questRequirements;
  String get questDifficulty;
  String get questRank;
  String get availableQuests;
  String get questReward;

  String get visualTheme;
  String get visualThemeHint;

  String get parentManageDailyQuests;
  String get parentActiveQuestsTitle;
  String get parentNoDailyQuests;
  String get parentNoActiveQuests;

  String get questApprovedCelebration;
  String get questAcceptedCelebration;
  String get questAcceptedCelebrationHint;

  String get redemptionRequestedCelebration;
  String get redemptionRequestedCelebrationHint;
  String get redemptionFulfilledCelebration;
  String get achievementUnlockedCelebration;

  String get soundEffects;
  String get soundEffectsHint;

  String get achievementsTitle;
  String get achievementsSubtitle;
  String get myAchievements;
  String get dailyStreak;
  String get streakShield;

  String get achievementFirstQuestTitle;
  String get achievementFirstQuestDesc;
  String get achievementQuests5Title;
  String get achievementQuests5Desc;
  String get achievementQuests10Title;
  String get achievementQuests10Desc;
  String get achievementStreak3Title;
  String get achievementStreak3Desc;
  String get achievementStreak7Title;
  String get achievementStreak7Desc;
  String get achievementFirstFileTitle;
  String get achievementFirstFileDesc;
  String get achievementFirstRedeemTitle;
  String get achievementFirstRedeemDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => true;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }
  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale".',
  );
}
