// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Imrabo';

  @override
  String get authLoginTitle => 'Log In';

  @override
  String get authWelcomeMessage => 'Hello, welcome!\nImrabo';

  @override
  String get authPhoneNumberLabel => 'Phone Number';

  @override
  String get authPhoneNumberHint => 'Phone Number';

  @override
  String get authContinue => 'Continue';

  @override
  String get authPrivacyPolicy => 'By logging in, you agree to the Privacy Policy of\nImrabo.';

  @override
  String get authTermsOfUse => 'Terms of Use';

  @override
  String get authPrivacyPolicyLink => 'Privacy Policy';

  @override
  String get authVerifyOtpTitle => 'Verify OTP';

  @override
  String authOtpInstruction(String phoneNumber) {
    return 'Enter the 6-digit code sent to $phoneNumber';
  }

  @override
  String get authVerifyOtp => 'Verify OTP';

  @override
  String get authOtpValidationError => 'Enter a valid 6-digit OTP';

  @override
  String get authPhoneRequired => 'Phone number is required';

  @override
  String get authPhoneInvalid => 'Please enter a valid 10-digit phone number';

  @override
  String get authOtpSentMessage => 'OTP sent successfully';

  @override
  String get authAuthenticationSuccess => 'Authentication succeeded but user data is missing. Please try again.';

  @override
  String get authUserNotFound => 'User not found. Please contact support.';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonError => 'An error occurred';

  @override
  String get commonNoData => 'No data available';

  @override
  String get homeSchoolingDetailsTitle => 'HomeSchooling Details';

  @override
  String get homeSchoolingNoData => 'No homeSchooling data';

  @override
  String get splashErrorTitle => 'Something went wrong';

  @override
  String get authErrorTitle => 'Authentication Error';

  @override
  String get userNotFoundTitle => 'User Not Found';

  @override
  String get userNotFoundDescription => 'We couldn\'t find your account. This might happen if your account was deleted or there was an issue with the authentication process.';

  @override
  String get userNotFoundLogoutButton => 'Logout & Try Again';

  @override
  String get userNotFoundContactSupport => 'Contact Support';

  @override
  String get userNotFoundSupportComingSoon => 'Support contact feature coming soon';

  @override
  String get familysTitle => 'Communitys';

  @override
  String get homeSchoolingsTitle => 'HomeSchoolings';

  @override
  String get paymentsTitle => 'Payments';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get homeTitle => 'Home';

  @override
  String get expertsTitle => 'Experts';

  @override
  String get createCommunityTitle => 'Create Community';

  @override
  String get familyDetailTitle => 'Community Details';

  @override
  String get updateCommunityTitle => 'Update Community';

  @override
  String get homeSchoolingDetailTitle => 'HomeSchooling Details';

  @override
  String get paymentsDetailTitle => 'Payments Details';

  @override
  String get poweredBy => 'Powered by\nCompuent Technologies (OPC) Pvt Ltd.';

  @override
  String get userDetailsTitle => 'User Details';

  @override
  String get userDetailsContinue => 'Continue';

  @override
  String get userDetailsUpdated => 'Details updated successfully';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonUpdate => 'Update';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonFilter => 'Filter';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonNoInternet => 'No internet connection';

  @override
  String get commonTryAgain => 'Try Again';

  @override
  String get commonSomethingWentWrong => 'Something went wrong';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSubmit => 'Submit';

  @override
  String get commonAddAdmin => 'Add Admin';

  @override
  String get commonAddExpert => 'Add Expert';

  @override
  String get commonAddHomeSchooling => 'Add HomeSchooling';

  @override
  String get commonAddress => 'Address';

  @override
  String get commonCommunityName => 'Community Name';

  @override
  String get commonCity => 'City';

  @override
  String get commonPinCode => 'Pin Code';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonName => 'Name';

  @override
  String get commonPhoneNumber => 'Phone number';

  @override
  String get commonUploadImage => 'Upload Image';

  @override
  String get commonCaptureImage => 'Capture Image';

  @override
  String get commonImageSelected => 'Image Selected';

  @override
  String get commonReadingValue => 'Reading value';

  @override
  String get commonEnterValidReading => 'Enter a valid reading';

  @override
  String get commonApprove => 'Approve';

  @override
  String get commonReject => 'Reject';

  @override
  String get commonPaid => 'Paid';

  @override
  String get commonHelp => 'Help';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonProfile => 'Profile';

  @override
  String get commonNotifications => 'Notifications';

  @override
  String get commonPrivacy => 'Privacy';

  @override
  String get commonSignOut => 'Sign out';

  @override
  String get commonTermsAndConditions => 'Terms and Conditions';

  @override
  String get commonUseBiometricsForLogin => 'Use biometrics for login';

  @override
  String get commonBiometric => 'Biometric';

  @override
  String get commonBiometricSettings => 'Biometric Settings';

  @override
  String get commonUserSessionNotFound => 'User session not found';

  @override
  String get commonPleaseUploadReadingImage => 'Please upload a reading image';

  @override
  String get commonPleaseSelectHomeSchoolingType => 'Please select homeSchooling type';

  @override
  String get commonNoPaymentsThisMonth => 'No payments for this month';

  @override
  String get commonNoPaymentsFound => 'No payments found';

  @override
  String get commonNoHomeSchoolingsAvailable => 'No homeSchoolings available';

  @override
  String get commonNoHomeSchoolingsFound => 'No homeSchoolings found';

  @override
  String get commonNoCommunitysAvailable => 'No familys available';

  @override
  String get commonNoCommunitysFound => 'No familys found';

  @override
  String get commonNoExpertsFound => 'No experts found';

  @override
  String get commonNoPendingRequests => 'No pending requests';

  @override
  String get commonNoPendingSubmissions => 'No pending submissions';

  @override
  String get commonMissingCommunityScopeForUser => 'Missing family scope for current user';

  @override
  String get commonClientProfileNotFound => 'Client profile not found';

  @override
  String get commonWaitingForApproval => 'Waiting for approval';

  @override
  String get commonYourPhone => 'your phone';

  @override
  String get commonReadingSubmittedForReview => 'Reading submitted for review';

  @override
  String get commonResendOtp => 'Resend OTP';

  @override
  String get commonViewDetails => 'View Details';

  @override
  String get commonSaveChanges => 'Save Changes';

  @override
  String get commonSaveCommunity => 'Save Community';

  @override
  String get commonAdminAddedSuccessfully => 'Admin added successfully.';

  @override
  String get commonExpertCreated => 'Expert created';

  @override
  String get commonHomeSchoolingType => 'HomeSchooling Type';

  @override
  String get submitReadingTitle => 'Submit Reading';

  @override
  String get commonRequiredFieldsMissing => 'Required fields are missing.';

  @override
  String get commonHomeSchoolingIdLabel => 'HomeSchooling ID:';

  @override
  String get accessRequestHomeSchoolingIdLabel => 'HomeSchooling ID / Code';

  @override
  String get commonCommunityIsRequiredBeforeApproval => 'Community is required before approval';

  @override
  String commonCommunityLabel(String familyId) {
    return 'Community: $familyId';
  }

  @override
  String get pendingApprovalTitle => 'Pending Approval';

  @override
  String get authOtpResentMessage => 'OTP resent successfully';

  @override
  String get homeSchoolingUnavailable => 'HomeSchooling unavailable';

  @override
  String get familyNotFound => 'Community not found';

  @override
  String get familyUnavailable => 'Community unavailable';

  @override
  String noPaymentsForMonthYear(String month, String year) {
    return 'No payments for $month $year';
  }

  @override
  String paymentNumber(String paymentId) {
    return 'Payment $paymentId';
  }

  @override
  String homeSchoolingLabel(String homeSchoolingLabel) {
    return 'HomeSchooling $homeSchoolingLabel';
  }

  @override
  String dateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String submittedByLabel(String submittedBy) {
    return 'Submitted by $submittedBy';
  }

  @override
  String readingValueLabel(String reading) {
    return 'Reading: $reading';
  }

  @override
  String valueLabel(String value) {
    return 'Value: $value';
  }

  @override
  String get commonErrorLoadingPayments => 'Error loading payments';

  @override
  String get commonFailedToLoadCommunitys => 'Failed to load familys';

  @override
  String get commonFailedToLoadPayments => 'Failed to load payments';

  @override
  String get commonFailedToLoadExperts => 'Failed to load experts';

  @override
  String get commonFailedToLoadHomeSchoolings => 'Failed to load homeSchoolings';

  @override
  String get commonFilterByName => 'By Name';

  @override
  String get commonFilterByEmail => 'By Email';

  @override
  String get commonFilterByRole => 'By Role';

  @override
  String get routeNotFound => 'Route not found';

  @override
  String get commonGender => 'Gender';

  @override
  String get commonMale => 'Male';

  @override
  String get commonFemale => 'Female';

  @override
  String get commonOther => 'Other';

  @override
  String get userFirstName => 'First Name';

  @override
  String get userLastName => 'Last Name';

  @override
  String get userDateOfBirth => 'Date of Birth';

  @override
  String get userFirstNameRequired => 'Please enter first name';

  @override
  String get userLastNameRequired => 'Please enter last name';

  @override
  String get userDateOfBirthRequired => 'Please select date of birth';

  @override
  String get userChildAdded => 'Child added successfully!';

  @override
  String get userChildDetails => 'Child Details';

  @override
  String get userAddChildProfile => 'Add Child Profile';

  @override
  String get userSaveChildProfile => 'Save Child Profile';

  @override
  String get userUpdateChildProfile => 'Update Child Profile';

  @override
  String get userDeleteChildProfile => 'Delete Profile';

  @override
  String userDeleteChildProfileConfirmation(String childName) {
    return 'Are you sure you want to delete $childName\'s profile?';
  }

  @override
  String get userProfileUpdated => 'Profile updated successfully!';

  @override
  String get feedAnonymous => 'Anonymous';

  @override
  String get feedPostingAnonymously => 'Posting anonymously';

  @override
  String get feedPublic => 'Public';

  @override
  String get feedShareThoughtsHint => 'Share your thoughts...';

  @override
  String get feedContentRequired => 'Please enter some content';

  @override
  String get feedPost => 'Post';

  @override
  String get feedShowLess => 'Show less';

  @override
  String get feedReadMore => 'Read more';

  @override
  String get feedReportPost => 'Report Post';

  @override
  String get feedSubmitReport => 'Submit Report';

  @override
  String get feedReportReasonRequired => 'Please enter a reason.';

  @override
  String get feedReportReasonTooLong => 'Reason cannot exceed 500 characters.';

  @override
  String get feedReportSubmitted => 'Report submitted successfully.';

  @override
  String get feedDescribeIssueHint => 'Describe the issue...';

  @override
  String get feedJustNow => 'Just now';

  @override
  String feedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String feedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String feedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get feedLike => 'Like';

  @override
  String get feedShare => 'Share';

  @override
  String get feedSavedPosts => 'Saved Posts';

  @override
  String get feedNoSavedPosts => 'No saved posts';

  @override
  String get feedSavedPostsDescription => 'Posts you save will appear here.';

  @override
  String feedViews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count views',
      one: '1 view',
      zero: 'No views',
    );
    return '$_temp0';
  }

  @override
  String feedShares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '1 share',
      zero: 'No shares',
    );
    return '$_temp0';
  }

  @override
  String feedSaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saves',
      one: '1 save',
      zero: 'No saves',
    );
    return '$_temp0';
  }

  @override
  String get feedReportDescription => 'Tell us why you\'re reporting this post. Our moderation team will review your report.';

  @override
  String feedCreateError(String message) {
    return 'Error creating post: $message';
  }

  @override
  String feedUserName(String userId) {
    return 'User $userId';
  }

  @override
  String get feedSaved => 'Post saved successfully!';

  @override
  String get userAccountStatus => 'Account Status';

  @override
  String get userContactSupport => 'Contact Support';

  @override
  String get userMyChildren => 'My Children';

  @override
  String get userAddChild => 'Add Child';

  @override
  String get userEditChild => 'Edit Child';

  @override
  String get userChildrenLoadFailed => 'Unable to load children.';

  @override
  String get userNoChildren => 'No children added yet.';

  @override
  String get userTellUsAboutYou => 'Tell us about you';

  @override
  String get userFullName => 'Full Name';

  @override
  String get userAge => 'Age';

  @override
  String get userReferralHint => 'How did you hear about us?';

  @override
  String get userExpertDetails => 'Expert Details';

  @override
  String get userExperience => 'Experience';

  @override
  String get userSessions => 'Sessions';

  @override
  String get userAbout => 'About';

  @override
  String get userBookConsultation => 'Book Consultation';

  @override
  String get userFeedback => 'Feedback';

  @override
  String get userFeedbackHint => 'Tell us what you think...';

  @override
  String get userSubmitFeedback => 'Submit Feedback';

  @override
  String get userPreferences => 'Preferences';

  @override
  String get userTheme => 'Theme';

  @override
  String get userLanguage => 'Language';

  @override
  String get userEmailNotifications => 'Email Notifications';

  @override
  String get userSmsNotifications => 'SMS Notifications';

  @override
  String get userBiometricLogin => 'Biometric Login';

  @override
  String get userSelectTheme => 'Select Theme';

  @override
  String get userSelectLanguage => 'Select Language';

  @override
  String get userRelationshipWithChild => 'Your relationship with child';

  @override
  String get userMom => 'Mom';

  @override
  String get userDad => 'Dad';

  @override
  String get userGrandMom => 'Grand Mom';

  @override
  String get userGrandDad => 'Grand Dad';

  @override
  String get userNanny => 'Nanny';

  @override
  String get village => 'Village';

  @override
  String get meet => 'Meet';

  @override
  String get authOtpVerificationTitle => 'OTP Verification';

  @override
  String get authOtpLoginInstruction => 'We will send you an OTP to your mobile number';

  @override
  String get authAcceptTermsPrivacy => 'Please accept the Terms & Conditions and Privacy Policy.';

  @override
  String get authAgreeToThe => 'I agree to the ';

  @override
  String get authAnd => ' and ';

  @override
  String get authGetOtp => 'Get OTP';

  @override
  String get authResend => 'Resend';

  @override
  String authResendCountdown(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get communityNoCommunitiesFound => 'No communities found';

  @override
  String get communityNoCommunitiesDescription => 'Join a community to see it here.';

  @override
  String get communityJoinedFamilies => 'Joined Families';

  @override
  String get communityJoinedMilestones => 'Joined Milestones';

  @override
  String get communityRecommendedFamilies => 'Recommended Families';

  @override
  String get communityRecommendedMilestones => 'Recommended Milestones';

  @override
  String communityMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
      zero: 'No members',
    );
    return '$_temp0';
  }

  @override
  String get communityJoin => 'Join';

  @override
  String get communityJoinTitle => 'Join Community';

  @override
  String get communityJoinPrompt => 'Would you like to send a request to join this community?';

  @override
  String get communitySendJoinRequest => 'Send Join Request';

  @override
  String get communityJoinRequestSent => 'Join request sent successfully!';

  @override
  String get communityDetailLoadFailed => 'Failed to load community';

  @override
  String get communityDetailNotFound => 'Community Not Found';

  @override
  String get communityDetailUnavailable => 'Unable to load community details.';

  @override
  String get communityDetailDescription => 'Description';

  @override
  String get communityDetailNoDescription => 'No description';

  @override
  String get communityDetailNoDescriptionAvailable => 'No description available';

  @override
  String get communityDetailType => 'Type';

  @override
  String get communityDetailAccess => 'Access';

  @override
  String get communityDetailPrice => 'Price';

  @override
  String get communityDetailVisibility => 'Visibility';

  @override
  String get communityDetailStatus => 'Status';

  @override
  String get communityDetailMembers => 'Members';

  @override
  String get communityDetailOwner => 'Owner';

  @override
  String get communityDetailCreated => 'Created';

  @override
  String get communityDetailUpdated => 'Updated';

  @override
  String get resourceSearchHint => 'Search for resources...';

  @override
  String get resourceTabWebinar => 'Webinar';

  @override
  String get resourceTabExperts => 'Experts';

  @override
  String get resourceTabResources => 'Resources';

  @override
  String get resourceNoResourcesFound => 'No resources found';

  @override
  String get resourceLoadFailed => 'Failed to load resources';

  @override
  String get resourceNoResourcesDescription => 'No resources are available at the moment.';

  @override
  String get resourceFindResources => 'Find Resources';

  @override
  String get resourceFilterTitle => 'Filter Resources';

  @override
  String get resourceApplyFilters => 'Apply Filters';

  @override
  String get resourceFileType => 'File Type';

  @override
  String get resourceCategory => 'Category';

  @override
  String get resourceSelectCategory => 'Select Category';

  @override
  String get resourcePremiumOnly => 'Premium Only';

  @override
  String get resourceFileTypeVideo => 'Video';

  @override
  String get resourceFileTypeAudio => 'Audio';

  @override
  String get resourceCategoryParenting => 'Parenting';

  @override
  String get resourceCategoryNutrition => 'Nutrition';

  @override
  String get resourceCategoryHealth => 'Health';

  @override
  String get resourceCategoryEducation => 'Education';

  @override
  String get resourcePremium => 'Premium';

  @override
  String get resourceOpenUnavailable => 'This resource is not available.';

  @override
  String get resourceOpenFailed => 'Unable to open the resource.';

  @override
  String get resourceDetailTitle => 'Resource';

  @override
  String resourceDownloads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads',
      one: '1 download',
    );
    return '$_temp0';
  }

  @override
  String get resourceDetailDescription => 'Description';

  @override
  String get resourceDetailCreatedBy => 'Created By';

  @override
  String get resourceDetailPublished => 'Published';

  @override
  String get resourceOpen => 'Open Resource';

  @override
  String get resourceViewMore => 'View More';

  @override
  String get commonFree => 'Free';

  @override
  String get webinarFindWebinars => 'Find Webinars';

  @override
  String get webinarNoWebinarsAvailable => 'No webinars available';

  @override
  String get webinarNoWebinarsDescription => 'No webinars match the selected filters.';

  @override
  String get webinarFilterTitle => 'Filter Webinars';

  @override
  String get webinarApplyFilters => 'Apply Filters';

  @override
  String get webinarCategory => 'Category';

  @override
  String get webinarStatus => 'Status';

  @override
  String get webinarCategoryParenting => 'Parenting';

  @override
  String get webinarCategoryHealth => 'Health';

  @override
  String get webinarCategoryEducation => 'Education';

  @override
  String get webinarCategoryNutrition => 'Nutrition';

  @override
  String get webinarCategoryPsychology => 'Psychology';

  @override
  String get webinarStatusUpcoming => 'Upcoming';

  @override
  String get webinarStatusLive => 'Live';

  @override
  String get webinarStatusCompleted => 'Completed';

  @override
  String get webinarStatusCancelled => 'Cancelled';

  @override
  String get webinarDetailTitle => 'Webinar Details';

  @override
  String get webinarRegistrationTitle => 'Register for Webinar';

  @override
  String webinarWithSpeaker(String speaker) {
    return 'With $speaker';
  }

  @override
  String get webinarRegistrationPaidPrompt => 'Would you like to register for this webinar? Payment will be required to complete your registration.';

  @override
  String get webinarRegistrationPrompt => 'Would you like to register for this webinar?';

  @override
  String webinarRegisterForAmount(String amount) {
    return 'Register for $amount';
  }

  @override
  String get webinarRegisterForFree => 'Register for Free';

  @override
  String get webinarRegistering => 'Registering for webinar...';

  @override
  String get webinarAbout => 'About this webinar';

  @override
  String get webinarSpeaker => 'Speaker';

  @override
  String get webinarSchedule => 'Schedule';

  @override
  String get webinarDate => 'Date';

  @override
  String get webinarTime => 'Time';

  @override
  String get webinarParticipants => 'Participants';

  @override
  String get webinarRegistered => 'Registered';

  @override
  String get webinarMaximum => 'Maximum';

  @override
  String get webinarRegistration => 'Registration';

  @override
  String get webinarEntry => 'Entry';

  @override
  String get webinarJoin => 'Join Webinar';

  @override
  String get webinarCancelled => 'Webinar Cancelled';

  @override
  String get webinarWatchRecording => 'Watch Recording';

  @override
  String get meetupLocationServicesRequired => 'Please enable location services';

  @override
  String get meetupLocationPermissionRequired => 'Location permission is required.';

  @override
  String get meetupLocationPermissionTitle => 'Enable location permission to:';

  @override
  String get meetupLocationBenefitNearby => 'Find and connect with nearby parents.';

  @override
  String get meetupLocationBenefitMeet => 'Meet local parents and share experiences.';

  @override
  String get meetupLocationBenefitChat => 'Chat about your parenting journey.';

  @override
  String get meetupEnableLocation => 'Enable';

  @override
  String get meetupContinueWithoutLocation => 'Continue without enabling';

  @override
  String get villageSearchHint => 'Search communities...';

  @override
  String get villageAnnouncement => 'Announcement';

  @override
  String get villageAnnouncementMessage => 'Parents meetup this Sunday at 10:00 AM.';

  @override
  String get villageAnnouncementTime => 'Today • 12:36 PM';

  @override
  String get villageFamilyTab => 'Family';

  @override
  String get villageMilestonesTab => 'Milestones';

  @override
  String get moderationBugReportTitle => 'Report a Bug';

  @override
  String get moderationBugReportSuccess => 'Bug report submitted successfully!';

  @override
  String get moderationBugReportHeading => 'Something not working?';

  @override
  String get moderationBugReportDescription => 'Tell us what went wrong so we can investigate and fix it.';

  @override
  String get moderationBugReportIssueLabel => 'What went wrong?';

  @override
  String get moderationBugReportTitleHint => 'e.g. Unable to save my profile';

  @override
  String get moderationBugReportTitleRequired => 'Please describe the issue.';

  @override
  String get moderationBugReportTitleTooShort => 'Please provide a little more detail.';

  @override
  String get moderationBugReportDescriptionLabel => 'Describe the problem';

  @override
  String get moderationBugReportDescriptionHint => 'What happened? What did you expect to happen?';

  @override
  String get moderationBugReportDescriptionTooShort => 'Please provide at least 10 characters.';

  @override
  String get moderationBugReportStepsLabel => 'Steps to reproduce';

  @override
  String get moderationBugReportOptional => 'Optional';

  @override
  String get moderationBugReportStepsHint => '1. Open...\n2. Tap...\n3. The app...';

  @override
  String get moderationSubmitBugReport => 'Submit Bug Report';

  @override
  String get moderationBugReportPrivacyNotice => 'Please avoid including passwords, payment details, or other sensitive information.';

  @override
  String get moderationReportsTitle => 'My Reports';

  @override
  String get moderationNoReportsFound => 'No reports found.';

  @override
  String moderationReportStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get userAddChildDescription => 'Add your child\'s profile information.';

  @override
  String get userEditChildDescription => 'Edit your child\'s profile information.';

  @override
  String get userNoChildrenAdded => 'No Children Added';

  @override
  String get userNoChildrenDescription => 'You haven\'t added any child profiles yet.';

  @override
  String get userSpecialist => 'Specialist';

  @override
  String get userBookAppointment => 'Book Appointment';

  @override
  String get userExpertRequestSent => 'Your request has been sent successfully.';

  @override
  String get userExpertsLoadFailed => 'Unable to load experts';

  @override
  String get userNoExpertsFound => 'No Experts Found';

  @override
  String get userNoExpertsDescription => 'There are no experts available at the moment.';

  @override
  String get userNotFound => 'Current user not found';

  @override
  String get userExperienceValue => '8+ Years';

  @override
  String get userExpertBio => 'Experienced parenting consultant helping families with child behaviour, emotional wellbeing and early childhood development.';

  @override
  String get userExpertise => 'Expertise';

  @override
  String get userExpertiseParenting => 'Parenting';

  @override
  String get userExpertiseChildDevelopment => 'Child Development';

  @override
  String get userExpertiseCounselling => 'Counselling';

  @override
  String get userMaaDescription => 'Maa refers to any gender with Compassion, Love, and full involvement in a child\'s growth.';

  @override
  String get userOccupation => 'Occupation';

  @override
  String get userOccupationWorking => 'Working';

  @override
  String get userOccupationHomemaker => 'Homemaker';

  @override
  String get resourceFileTypePdf => 'PDF';

  @override
  String get feedShareSubject => 'A post from Imrabo';

  @override
  String paymentCreated(String date) {
    return 'Created: $date';
  }

  @override
  String get userMyProfile => 'My Profile';

  @override
  String get userProfileLoadFailed => 'Unable to load profile';

  @override
  String get userNoProfileAvailable => 'No profile available';

  @override
  String get commonPhone => 'Phone';

  @override
  String get userMembership => 'Membership';

  @override
  String get commonNotAvailable => 'Not Available';

  @override
  String get userRelationship => 'Relationship';

  @override
  String userDetailsLastUpdated(String date) {
    return 'Detail last updated: $date';
  }

  @override
  String get userSelectDateOfBirth => 'Select date of birth';

  @override
  String get userSelectGenderRequired => 'Please select your gender';

  @override
  String get userSelectRelationshipRequired => 'Please select your relationship';

  @override
  String get userPersonalInformation => 'Personal information';

  @override
  String get userPersonalInformationHint => 'Update your personal information below.';

  @override
  String get userNameRequired => 'Please enter a name';

  @override
  String get userEmailRequired => 'Please enter an email';

  @override
  String get userProfileManagement => 'Profile management';

  @override
  String get userChildProfile => 'Child profile';

  @override
  String get userMaaProfile => 'Maa profile';

  @override
  String get userPostsAndWisdoms => 'Posts & Wisdoms';

  @override
  String get userYourPosts => 'Your posts';

  @override
  String get userSavedWisdoms => 'Saved wisdoms';

  @override
  String get userPreferencesAndPersonalization => 'Preferences & personalization';

  @override
  String get commonSupport => 'Support';

  @override
  String get commonPrivacyPolicy => 'Privacy Policy';

  @override
  String get userBiometricNotSupported => 'Biometric authentication is not supported on this device.';

  @override
  String get userNoBiometricsEnrolled => 'No biometrics enrolled. Please set up Fingerprint/Face ID in settings.';

  @override
  String get userBiometricAuthenticationReason => 'Please authenticate to enable Biometric Login';

  @override
  String get userPreferencesUpdated => 'Preferences updated';

  @override
  String get userPreferencesLoadFailed => 'Unable to load preferences.';

  @override
  String get userAppearance => 'Appearance';

  @override
  String get userNotifications => 'Notifications';

  @override
  String get userMasterNotificationSwitch => 'Master notification switch';

  @override
  String get commonSecurity => 'Security';

  @override
  String get userSelectRatingRequired => 'Please select a rating.';

  @override
  String get userFeedbackSubmitted => 'Thank you for your feedback!';

  @override
  String get userFeedbackHeading => 'How are we doing?';

  @override
  String get userFeedbackDescription => 'Your feedback helps us make Imrabo better for parents.';

  @override
  String get userRateExperience => 'Rate your experience';

  @override
  String get userYourFeedback => 'Your feedback';

  @override
  String get userFeedbackRequired => 'Please enter your feedback.';

  @override
  String get userFeedbackTooShort => 'Please enter at least 10 characters.';

  @override
  String get userRelationshipSelectionDescription => 'Your relationship with child allows Imrabo to show relevant information and families';

  @override
  String get userEmailApplicationNotFound => 'No email application found.';

  @override
  String get userAccountSuspended => 'Account Suspended';

  @override
  String get userAccountDeactivated => 'Account Deactivated';

  @override
  String get userAccountSuspendedDescription => 'Your account has been temporarily suspended. If you believe this is a mistake, please contact our support team.';

  @override
  String get userAccountDeactivatedDescription => 'Your account has been deactivated. Please contact support if you would like to reactivate your account.';

  @override
  String get userParentingExpert => 'Parenting Expert';

  @override
  String get userExpertDetailBio => 'Experienced parenting expert dedicated to helping parents navigate child behaviour, emotional wellbeing and healthy family relationships.';

  @override
  String get userAreasOfExpertise => 'Areas of Expertise';

  @override
  String get userExpertiseChildBehaviour => 'Child Behaviour';

  @override
  String get userExpertiseEmotionalWellbeing => 'Emotional Wellbeing';

  @override
  String get userExpertiseFamilyGuidance => 'Family Guidance';

  @override
  String get userProfessionalInformation => 'Professional Information';

  @override
  String get userSendRequest => 'Send Request';

  @override
  String get userSelectDateAndTimeRequired => 'Please select date and time';

  @override
  String get userConsultationType => 'Consultation Type';

  @override
  String get userConsultationVideo => 'Video';

  @override
  String get userConsultationVoiceCall => 'Voice Call';

  @override
  String get userConsultationChat => 'Chat';

  @override
  String get userPreferredDate => 'Preferred Date';

  @override
  String get userSelectDate => 'Select Date';

  @override
  String get userPreferredTime => 'Preferred Time';

  @override
  String get userSelectTime => 'Select Time';

  @override
  String get userConsultationTopic => 'Consultation Topic';

  @override
  String get userConsultationTopicHint => 'e.g. Child Behaviour';

  @override
  String get userAdditionalNotes => 'Additional Notes';

  @override
  String get userAdditionalNotesHint => 'Describe your concern or what you would like help with';

  @override
  String get messageToday => 'Today';

  @override
  String get messageYesterday => 'Yesterday';

  @override
  String get messageContactInfoHint => 'tap here for contact info';

  @override
  String get messageDeleted => 'This message was deleted';

  @override
  String get messageNoMessagesFound => 'No messages found.';

  @override
  String get messageHint => 'Message';

  @override
  String get commonNoInternetConnection => 'No Internet Connection';

  @override
  String get commonPending => 'Pending';

  @override
  String get commonOverdue => 'Overdue';

  @override
  String get authUnlock => 'Unlock';

  @override
  String get authUnlockWithFaceId => 'Unlock with Face ID';

  @override
  String get authUnlockWithFingerprint => 'Unlock with Fingerprint';

  @override
  String get authUnlockWithBiometrics => 'Unlock with Biometrics';

  @override
  String get authVerifyIdentity => 'Verify your identity';

  @override
  String get authBiometricNotAvailable => 'Biometric not available';

  @override
  String get authNoBiometricsEnrolled => 'No biometrics enrolled';

  @override
  String get authPermissionDenied => 'Permission denied';

  @override
  String get authAuthenticationFailed => 'Authentication failed';

  @override
  String get authAuthenticating => 'Authenticating...';

  @override
  String appVersion(String version, String buildNumber) {
    return 'Version $version ($buildNumber)';
  }

  @override
  String get feed => 'Feed';

  @override
  String get guide => 'Guide';

  @override
  String get profile => 'Profile';

  @override
  String get commonUnexpectedError => 'An unexpected error occurred. Try again later.';

  @override
  String get commonNotFound => 'Not Found';

  @override
  String get commonPageNotFound => 'The page you are looking for was not found.';

  @override
  String get commonGoBack => 'Go Back';

  @override
  String get commonHelpAndSupport => 'Help & Support';

  @override
  String get commonHelpDescription => 'If you need assistance, please contact support@Imrabo.in or check the documentation.';

  @override
  String get legalTermsContent => 'Last Updated: 01 July 2026\n\nWelcome to Imrabo.\n\nBy downloading, accessing, or using the Imrabo mobile application, you agree to be bound by these Terms and Conditions.\n\n1. Acceptance of Terms\n\nBy using the application, you confirm that you are at least 18 years of age or are using the application under the supervision of a parent or legal guardian.\n\n2. User Accounts\n\n• You are responsible for maintaining the confidentiality of your account credentials.\n• You must provide accurate and up-to-date information.\n• You are responsible for all activities that occur under your account.\n\n3. User Content\n\nUsers may upload text, images, and other content.\n\nYou retain ownership of your content but grant Imrabo a non-exclusive license to use, store, display, and process the content for providing the service.\n\n4. Prohibited Activities\n\nUsers must not:\n\n• Upload unlawful or offensive content.\n• Violate intellectual property rights.\n• Impersonate another person.\n• Distribute malware or harmful software.\n• Misuse or disrupt the platform.\n\n5. Intellectual Property\n\nAll application content, branding, graphics, logos, and software remain the property of Imrabo unless otherwise stated.\n\n6. Third-Party Services\n\nThe application may integrate third-party services including Firebase, Google services, and payment providers. Their respective terms also apply.\n\n7. Privacy\n\nYour use of the application is also governed by our Privacy Policy.\n\n8. Account Suspension\n\nWe reserve the right to suspend or terminate accounts that violate these Terms.\n\n9. Disclaimer\n\nThe application is provided \"AS IS\" without warranties of any kind.\n\n10. Limitation of Liability\n\nTo the maximum extent permitted by law, Imrabo shall not be liable for indirect, incidental, or consequential damages arising from the use of the application.\n\n11. Changes to Terms\n\nWe may update these Terms periodically. Continued use of the application constitutes acceptance of the revised Terms.\n\n12. Governing Law\n\nThese Terms are governed by the laws of India.\n\n13. Contact\n\nWebsite:\nwww.Imrabo.in\n\nEmail:\nfounders.Imrabo@gmail.com';

  @override
  String get userSupportRequestSubject => 'Support Request';

  @override
  String get userSupportRequestBody => 'Hi Imrabo Support,\n\nPlease describe your issue here.\n';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get webinarMyRegistrations => 'My Registrations';

  @override
  String get webinarRegistrationsLoadFailed => 'Failed to load webinar registrations.';

  @override
  String get webinarNoRegistrationsFound => 'No registrations found';

  @override
  String get webinarNoRegistrationsDescription => 'You have not registered for any webinars yet.';
}
