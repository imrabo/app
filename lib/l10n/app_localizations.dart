import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  /// The name of the application
  ///
  /// In en, this message translates to:
  /// **'Imrabo'**
  String get appName;

  /// Title for the login screen
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authLoginTitle;

  /// Welcome message on login screen
  ///
  /// In en, this message translates to:
  /// **'Hello, welcome!\nImrabo'**
  String get authWelcomeMessage;

  /// Label for phone number input field
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get authPhoneNumberLabel;

  /// Hint for phone number input field
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get authPhoneNumberHint;

  /// Continue button text
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinue;

  /// Privacy policy text on login screen
  ///
  /// In en, this message translates to:
  /// **'By logging in, you agree to the Privacy Policy of\nImrabo.'**
  String get authPrivacyPolicy;

  /// Terms of use link text
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get authTermsOfUse;

  /// Privacy policy link text
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicyLink;

  /// Title for OTP verification screen
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get authVerifyOtpTitle;

  /// Instruction text for OTP input
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {phoneNumber}'**
  String authOtpInstruction(String phoneNumber);

  /// Verify OTP button text
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get authVerifyOtp;

  /// Error message for invalid OTP
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit OTP'**
  String get authOtpValidationError;

  /// Error message for missing phone number
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get authPhoneRequired;

  /// Error message for invalid phone number format
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 10-digit phone number'**
  String get authPhoneInvalid;

  /// Success message when OTP is sent
  ///
  /// In en, this message translates to:
  /// **'OTP sent successfully'**
  String get authOtpSentMessage;

  /// Error message when authentication succeeds but user data is missing
  ///
  /// In en, this message translates to:
  /// **'Authentication succeeded but user data is missing. Please try again.'**
  String get authAuthenticationSuccess;

  /// Error message when user is not found
  ///
  /// In en, this message translates to:
  /// **'User not found. Please contact support.'**
  String get authUserNotFound;

  /// Retry button text
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Back button text
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// Loading indicator text
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get commonError;

  /// Message when no data is available
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get commonNoData;

  /// Title for homeSchooling details screen
  ///
  /// In en, this message translates to:
  /// **'HomeSchooling Details'**
  String get homeSchoolingDetailsTitle;

  /// Message when homeSchooling data is not available
  ///
  /// In en, this message translates to:
  /// **'No homeSchooling data'**
  String get homeSchoolingNoData;

  /// Error title on splash screen
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get splashErrorTitle;

  /// Title for authentication error screen
  ///
  /// In en, this message translates to:
  /// **'Authentication Error'**
  String get authErrorTitle;

  /// Title for user not found screen
  ///
  /// In en, this message translates to:
  /// **'User Not Found'**
  String get userNotFoundTitle;

  /// Description text for user not found screen
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your account. This might happen if your account was deleted or there was an issue with the authentication process.'**
  String get userNotFoundDescription;

  /// Logout button text on user not found screen
  ///
  /// In en, this message translates to:
  /// **'Logout & Try Again'**
  String get userNotFoundLogoutButton;

  /// Contact support button text
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get userNotFoundContactSupport;

  /// Message when support feature is not available
  ///
  /// In en, this message translates to:
  /// **'Support contact feature coming soon'**
  String get userNotFoundSupportComingSoon;

  /// Title for familys screen
  ///
  /// In en, this message translates to:
  /// **'Communitys'**
  String get familysTitle;

  /// Title for homeSchoolings screen
  ///
  /// In en, this message translates to:
  /// **'HomeSchoolings'**
  String get homeSchoolingsTitle;

  /// Title for payments screen
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// Title for dashboard screen
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// Title for home screen
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// Title for experts screen
  ///
  /// In en, this message translates to:
  /// **'Experts'**
  String get expertsTitle;

  /// Title for create family screen
  ///
  /// In en, this message translates to:
  /// **'Create Community'**
  String get createCommunityTitle;

  /// Title for family detail screen
  ///
  /// In en, this message translates to:
  /// **'Community Details'**
  String get familyDetailTitle;

  /// Title for update family screen
  ///
  /// In en, this message translates to:
  /// **'Update Community'**
  String get updateCommunityTitle;

  /// Title for homeSchooling detail screen
  ///
  /// In en, this message translates to:
  /// **'HomeSchooling Details'**
  String get homeSchoolingDetailTitle;

  /// Title for payments detail screen
  ///
  /// In en, this message translates to:
  /// **'Payments Details'**
  String get paymentsDetailTitle;

  /// Powered by text on splash screen
  ///
  /// In en, this message translates to:
  /// **'Powered by\nCompuent Technologies (OPC) Pvt Ltd.'**
  String get poweredBy;

  /// Title for user details screen
  ///
  /// In en, this message translates to:
  /// **'User Details'**
  String get userDetailsTitle;

  /// Continue button text on user details screen
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get userDetailsContinue;

  /// Success message when user details are updated
  ///
  /// In en, this message translates to:
  /// **'Details updated successfully'**
  String get userDetailsUpdated;

  /// Create button text
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get commonCreate;

  /// Continue button text
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// Update button text
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get commonUpdate;

  /// Delete button text
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Save button text
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Edit button text
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// Search placeholder text
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// Filter button text
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get commonFilter;

  /// Refresh button text
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No internet connection message
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get commonNoInternet;

  /// Try again button text
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get commonTryAgain;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonSomethingWentWrong;

  /// OK button text
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// Submit button text
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// Add admin button text
  ///
  /// In en, this message translates to:
  /// **'Add Admin'**
  String get commonAddAdmin;

  /// Add delegate button text
  ///
  /// In en, this message translates to:
  /// **'Add Expert'**
  String get commonAddExpert;

  /// Add homeSchooling button text
  ///
  /// In en, this message translates to:
  /// **'Add HomeSchooling'**
  String get commonAddHomeSchooling;

  /// Address label text
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get commonAddress;

  /// Community name label text
  ///
  /// In en, this message translates to:
  /// **'Community Name'**
  String get commonCommunityName;

  /// City label text
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get commonCity;

  /// Pin code label text
  ///
  /// In en, this message translates to:
  /// **'Pin Code'**
  String get commonPinCode;

  /// Email label text
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get commonEmail;

  /// Name label text
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get commonName;

  /// Phone number label text
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get commonPhoneNumber;

  /// Upload image button text
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get commonUploadImage;

  /// Capture image button text
  ///
  /// In en, this message translates to:
  /// **'Capture Image'**
  String get commonCaptureImage;

  /// Image selected label text
  ///
  /// In en, this message translates to:
  /// **'Image Selected'**
  String get commonImageSelected;

  /// Reading value label text
  ///
  /// In en, this message translates to:
  /// **'Reading value'**
  String get commonReadingValue;

  /// Validation message for invalid reading
  ///
  /// In en, this message translates to:
  /// **'Enter a valid reading'**
  String get commonEnterValidReading;

  /// Approve button text
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get commonApprove;

  /// Reject button text
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get commonReject;

  /// Paid label text
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get commonPaid;

  /// Help screen title
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get commonHelp;

  /// Settings section title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// Profile section title
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get commonProfile;

  /// Notifications section title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get commonNotifications;

  /// Privacy section title
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get commonPrivacy;

  /// Sign out button text
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get commonSignOut;

  /// Terms and conditions text
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get commonTermsAndConditions;

  /// Biometric login option text
  ///
  /// In en, this message translates to:
  /// **'Use biometrics for login'**
  String get commonUseBiometricsForLogin;

  /// Biometric section title
  ///
  /// In en, this message translates to:
  /// **'Biometric'**
  String get commonBiometric;

  /// Biometric settings screen title
  ///
  /// In en, this message translates to:
  /// **'Biometric Settings'**
  String get commonBiometricSettings;

  /// Error when user session cannot be found
  ///
  /// In en, this message translates to:
  /// **'User session not found'**
  String get commonUserSessionNotFound;

  /// Validation message when a reading image is missing
  ///
  /// In en, this message translates to:
  /// **'Please upload a reading image'**
  String get commonPleaseUploadReadingImage;

  /// Validation message when homeSchooling type is not selected
  ///
  /// In en, this message translates to:
  /// **'Please select homeSchooling type'**
  String get commonPleaseSelectHomeSchoolingType;

  /// Empty state when there are no payments this month
  ///
  /// In en, this message translates to:
  /// **'No payments for this month'**
  String get commonNoPaymentsThisMonth;

  /// Empty state when no payments are found
  ///
  /// In en, this message translates to:
  /// **'No payments found'**
  String get commonNoPaymentsFound;

  /// Empty state when no homeSchoolings are available
  ///
  /// In en, this message translates to:
  /// **'No homeSchoolings available'**
  String get commonNoHomeSchoolingsAvailable;

  /// Empty state when no homeSchoolings are found
  ///
  /// In en, this message translates to:
  /// **'No homeSchoolings found'**
  String get commonNoHomeSchoolingsFound;

  /// Empty state when no familys are available
  ///
  /// In en, this message translates to:
  /// **'No familys available'**
  String get commonNoCommunitysAvailable;

  /// Empty state when no familys are found
  ///
  /// In en, this message translates to:
  /// **'No familys found'**
  String get commonNoCommunitysFound;

  /// Empty state when no experts are found
  ///
  /// In en, this message translates to:
  /// **'No experts found'**
  String get commonNoExpertsFound;

  /// Empty state when there are no pending requests
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get commonNoPendingRequests;

  /// Empty state when there are no pending submissions
  ///
  /// In en, this message translates to:
  /// **'No pending submissions'**
  String get commonNoPendingSubmissions;

  /// Error shown when user has no family scope
  ///
  /// In en, this message translates to:
  /// **'Missing family scope for current user'**
  String get commonMissingCommunityScopeForUser;

  /// Error shown when client profile cannot be found
  ///
  /// In en, this message translates to:
  /// **'Client profile not found'**
  String get commonClientProfileNotFound;

  /// Message shown when approval is pending
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get commonWaitingForApproval;

  /// Placeholder text for missing phone number
  ///
  /// In en, this message translates to:
  /// **'your phone'**
  String get commonYourPhone;

  /// Success message shown after submitting a reading
  ///
  /// In en, this message translates to:
  /// **'Reading submitted for review'**
  String get commonReadingSubmittedForReview;

  /// Resend OTP button text
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get commonResendOtp;

  /// View details button text
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get commonViewDetails;

  /// Save changes button text
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get commonSaveChanges;

  /// Save family button text
  ///
  /// In en, this message translates to:
  /// **'Save Community'**
  String get commonSaveCommunity;

  /// Success message shown after adding an admin
  ///
  /// In en, this message translates to:
  /// **'Admin added successfully.'**
  String get commonAdminAddedSuccessfully;

  /// Success message shown after creating a delegate
  ///
  /// In en, this message translates to:
  /// **'Expert created'**
  String get commonExpertCreated;

  /// HomeSchooling type label text
  ///
  /// In en, this message translates to:
  /// **'HomeSchooling Type'**
  String get commonHomeSchoolingType;

  /// Title for submit reading screen
  ///
  /// In en, this message translates to:
  /// **'Submit Reading'**
  String get submitReadingTitle;

  /// Validation message when required fields are missing
  ///
  /// In en, this message translates to:
  /// **'Required fields are missing.'**
  String get commonRequiredFieldsMissing;

  /// Label for homeSchooling ID field
  ///
  /// In en, this message translates to:
  /// **'HomeSchooling ID:'**
  String get commonHomeSchoolingIdLabel;

  /// Label for access request homeSchooling id field
  ///
  /// In en, this message translates to:
  /// **'HomeSchooling ID / Code'**
  String get accessRequestHomeSchoolingIdLabel;

  /// Validation message shown when family is required before approval
  ///
  /// In en, this message translates to:
  /// **'Community is required before approval'**
  String get commonCommunityIsRequiredBeforeApproval;

  /// Label showing the family id
  ///
  /// In en, this message translates to:
  /// **'Community: {familyId}'**
  String commonCommunityLabel(String familyId);

  /// Title for pending approval screen
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get pendingApprovalTitle;

  /// Success message when OTP is resent
  ///
  /// In en, this message translates to:
  /// **'OTP resent successfully'**
  String get authOtpResentMessage;

  /// Message when homeSchooling data is unavailable
  ///
  /// In en, this message translates to:
  /// **'HomeSchooling unavailable'**
  String get homeSchoolingUnavailable;

  /// Message when family is not found
  ///
  /// In en, this message translates to:
  /// **'Community not found'**
  String get familyNotFound;

  /// Message when family is unavailable
  ///
  /// In en, this message translates to:
  /// **'Community unavailable'**
  String get familyUnavailable;

  /// Empty state text for no payments in month and year
  ///
  /// In en, this message translates to:
  /// **'No payments for {month} {year}'**
  String noPaymentsForMonthYear(String month, String year);

  /// Label for payment number
  ///
  /// In en, this message translates to:
  /// **'Payment {paymentId}'**
  String paymentNumber(String paymentId);

  /// Label for a homeSchooling item
  ///
  /// In en, this message translates to:
  /// **'HomeSchooling {homeSchoolingLabel}'**
  String homeSchoolingLabel(String homeSchoolingLabel);

  /// Label for a date field
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String dateLabel(String date);

  /// Label for submission author
  ///
  /// In en, this message translates to:
  /// **'Submitted by {submittedBy}'**
  String submittedByLabel(String submittedBy);

  /// Label showing the reading value
  ///
  /// In en, this message translates to:
  /// **'Reading: {reading}'**
  String readingValueLabel(String reading);

  /// Label showing a value
  ///
  /// In en, this message translates to:
  /// **'Value: {value}'**
  String valueLabel(String value);

  /// Error shown when payments fail to load
  ///
  /// In en, this message translates to:
  /// **'Error loading payments'**
  String get commonErrorLoadingPayments;

  /// Error shown when familys fail to load
  ///
  /// In en, this message translates to:
  /// **'Failed to load familys'**
  String get commonFailedToLoadCommunitys;

  /// Error shown when payments fail to load
  ///
  /// In en, this message translates to:
  /// **'Failed to load payments'**
  String get commonFailedToLoadPayments;

  /// Error shown when experts fail to load
  ///
  /// In en, this message translates to:
  /// **'Failed to load experts'**
  String get commonFailedToLoadExperts;

  /// Error shown when homeSchoolings fail to load
  ///
  /// In en, this message translates to:
  /// **'Failed to load homeSchoolings'**
  String get commonFailedToLoadHomeSchoolings;

  /// Filter option for searching by name
  ///
  /// In en, this message translates to:
  /// **'By Name'**
  String get commonFilterByName;

  /// Filter option for searching by email
  ///
  /// In en, this message translates to:
  /// **'By Email'**
  String get commonFilterByEmail;

  /// Filter option for searching by role
  ///
  /// In en, this message translates to:
  /// **'By Role'**
  String get commonFilterByRole;

  /// Message for unknown routes
  ///
  /// In en, this message translates to:
  /// **'Route not found'**
  String get routeNotFound;

  /// No description provided for @commonGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get commonGender;

  /// No description provided for @commonMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get commonMale;

  /// No description provided for @commonFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get commonFemale;

  /// No description provided for @commonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get commonOther;

  /// No description provided for @userFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get userFirstName;

  /// No description provided for @userLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get userLastName;

  /// No description provided for @userDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get userDateOfBirth;

  /// No description provided for @userFirstNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter first name'**
  String get userFirstNameRequired;

  /// No description provided for @userLastNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter last name'**
  String get userLastNameRequired;

  /// No description provided for @userDateOfBirthRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select date of birth'**
  String get userDateOfBirthRequired;

  /// No description provided for @userChildAdded.
  ///
  /// In en, this message translates to:
  /// **'Child added successfully!'**
  String get userChildAdded;

  /// No description provided for @userChildDetails.
  ///
  /// In en, this message translates to:
  /// **'Child Details'**
  String get userChildDetails;

  /// No description provided for @userAddChildProfile.
  ///
  /// In en, this message translates to:
  /// **'Add Child Profile'**
  String get userAddChildProfile;

  /// No description provided for @userSaveChildProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Child Profile'**
  String get userSaveChildProfile;

  /// No description provided for @userUpdateChildProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Child Profile'**
  String get userUpdateChildProfile;

  /// No description provided for @userDeleteChildProfile.
  ///
  /// In en, this message translates to:
  /// **'Delete Profile'**
  String get userDeleteChildProfile;

  /// Confirmation before deleting a child profile
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {childName}\'s profile?'**
  String userDeleteChildProfileConfirmation(String childName);

  /// No description provided for @userProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get userProfileUpdated;

  /// No description provided for @feedAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get feedAnonymous;

  /// No description provided for @feedPostingAnonymously.
  ///
  /// In en, this message translates to:
  /// **'Posting anonymously'**
  String get feedPostingAnonymously;

  /// No description provided for @feedPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get feedPublic;

  /// No description provided for @feedShareThoughtsHint.
  ///
  /// In en, this message translates to:
  /// **'Share your thoughts...'**
  String get feedShareThoughtsHint;

  /// No description provided for @feedContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter some content'**
  String get feedContentRequired;

  /// No description provided for @feedPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get feedPost;

  /// No description provided for @feedShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get feedShowLess;

  /// No description provided for @feedReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get feedReadMore;

  /// No description provided for @feedReportPost.
  ///
  /// In en, this message translates to:
  /// **'Report Post'**
  String get feedReportPost;

  /// No description provided for @feedSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get feedSubmitReport;

  /// No description provided for @feedReportReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason.'**
  String get feedReportReasonRequired;

  /// No description provided for @feedReportReasonTooLong.
  ///
  /// In en, this message translates to:
  /// **'Reason cannot exceed 500 characters.'**
  String get feedReportReasonTooLong;

  /// No description provided for @feedReportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Report submitted successfully.'**
  String get feedReportSubmitted;

  /// No description provided for @feedDescribeIssueHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue...'**
  String get feedDescribeIssueHint;

  /// No description provided for @feedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get feedJustNow;

  /// Relative post timestamp in minutes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String feedMinutesAgo(int count);

  /// Relative post timestamp in hours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String feedHoursAgo(int count);

  /// Relative post timestamp in days
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String feedDaysAgo(int count);

  /// No description provided for @feedLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get feedLike;

  /// No description provided for @feedShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get feedShare;

  /// No description provided for @feedSavedPosts.
  ///
  /// In en, this message translates to:
  /// **'Saved Posts'**
  String get feedSavedPosts;

  /// No description provided for @feedNoSavedPosts.
  ///
  /// In en, this message translates to:
  /// **'No saved posts'**
  String get feedNoSavedPosts;

  /// No description provided for @feedSavedPostsDescription.
  ///
  /// In en, this message translates to:
  /// **'Posts you save will appear here.'**
  String get feedSavedPostsDescription;

  /// Number of post views
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No views} =1{1 view} other{{count} views}}'**
  String feedViews(int count);

  /// Number of post shares
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No shares} =1{1 share} other{{count} shares}}'**
  String feedShares(int count);

  /// Number of saved posts
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No saves} =1{1 save} other{{count} saves}}'**
  String feedSaves(int count);

  /// No description provided for @feedReportDescription.
  ///
  /// In en, this message translates to:
  /// **'Tell us why you\'re reporting this post. Our moderation team will review your report.'**
  String get feedReportDescription;

  /// Error shown when a post cannot be created
  ///
  /// In en, this message translates to:
  /// **'Error creating post: {message}'**
  String feedCreateError(String message);

  /// Fallback post author label
  ///
  /// In en, this message translates to:
  /// **'User {userId}'**
  String feedUserName(String userId);

  /// No description provided for @feedSaved.
  ///
  /// In en, this message translates to:
  /// **'Post saved successfully!'**
  String get feedSaved;

  /// No description provided for @userAccountStatus.
  ///
  /// In en, this message translates to:
  /// **'Account Status'**
  String get userAccountStatus;

  /// No description provided for @userContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get userContactSupport;

  /// No description provided for @userMyChildren.
  ///
  /// In en, this message translates to:
  /// **'My Children'**
  String get userMyChildren;

  /// No description provided for @userAddChild.
  ///
  /// In en, this message translates to:
  /// **'Add Child'**
  String get userAddChild;

  /// No description provided for @userEditChild.
  ///
  /// In en, this message translates to:
  /// **'Edit Child'**
  String get userEditChild;

  /// No description provided for @userChildrenLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load children.'**
  String get userChildrenLoadFailed;

  /// No description provided for @userNoChildren.
  ///
  /// In en, this message translates to:
  /// **'No children added yet.'**
  String get userNoChildren;

  /// No description provided for @userTellUsAboutYou.
  ///
  /// In en, this message translates to:
  /// **'Tell us about you'**
  String get userTellUsAboutYou;

  /// No description provided for @userFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get userFullName;

  /// No description provided for @userAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get userAge;

  /// No description provided for @userReferralHint.
  ///
  /// In en, this message translates to:
  /// **'How did you hear about us?'**
  String get userReferralHint;

  /// No description provided for @userExpertDetails.
  ///
  /// In en, this message translates to:
  /// **'Expert Details'**
  String get userExpertDetails;

  /// No description provided for @userExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get userExperience;

  /// No description provided for @userSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get userSessions;

  /// No description provided for @userAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get userAbout;

  /// No description provided for @userBookConsultation.
  ///
  /// In en, this message translates to:
  /// **'Book Consultation'**
  String get userBookConsultation;

  /// No description provided for @userFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get userFeedback;

  /// No description provided for @userFeedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you think...'**
  String get userFeedbackHint;

  /// No description provided for @userSubmitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Submit Feedback'**
  String get userSubmitFeedback;

  /// No description provided for @userPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get userPreferences;

  /// No description provided for @userTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get userTheme;

  /// No description provided for @userLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get userLanguage;

  /// No description provided for @userEmailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email Notifications'**
  String get userEmailNotifications;

  /// No description provided for @userSmsNotifications.
  ///
  /// In en, this message translates to:
  /// **'SMS Notifications'**
  String get userSmsNotifications;

  /// No description provided for @userBiometricLogin.
  ///
  /// In en, this message translates to:
  /// **'Biometric Login'**
  String get userBiometricLogin;

  /// No description provided for @userSelectTheme.
  ///
  /// In en, this message translates to:
  /// **'Select Theme'**
  String get userSelectTheme;

  /// No description provided for @userSelectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get userSelectLanguage;

  /// No description provided for @userRelationshipWithChild.
  ///
  /// In en, this message translates to:
  /// **'Your relationship with child'**
  String get userRelationshipWithChild;

  /// No description provided for @userMom.
  ///
  /// In en, this message translates to:
  /// **'Mom'**
  String get userMom;

  /// No description provided for @userDad.
  ///
  /// In en, this message translates to:
  /// **'Dad'**
  String get userDad;

  /// No description provided for @userGrandMom.
  ///
  /// In en, this message translates to:
  /// **'Grand Mom'**
  String get userGrandMom;

  /// No description provided for @userGrandDad.
  ///
  /// In en, this message translates to:
  /// **'Grand Dad'**
  String get userGrandDad;

  /// No description provided for @userNanny.
  ///
  /// In en, this message translates to:
  /// **'Nanny'**
  String get userNanny;

  /// Village
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get village;

  /// Meet
  ///
  /// In en, this message translates to:
  /// **'Meet'**
  String get meet;

  /// No description provided for @authOtpVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get authOtpVerificationTitle;

  /// No description provided for @authOtpLoginInstruction.
  ///
  /// In en, this message translates to:
  /// **'We will send you an OTP to your mobile number'**
  String get authOtpLoginInstruction;

  /// No description provided for @authAcceptTermsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms & Conditions and Privacy Policy.'**
  String get authAcceptTermsPrivacy;

  /// No description provided for @authAgreeToThe.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get authAgreeToThe;

  /// No description provided for @authAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get authAnd;

  /// No description provided for @authGetOtp.
  ///
  /// In en, this message translates to:
  /// **'Get OTP'**
  String get authGetOtp;

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get authResend;

  /// OTP resend cooldown label
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} s'**
  String authResendCountdown(int seconds);

  /// No description provided for @communityNoCommunitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No communities found'**
  String get communityNoCommunitiesFound;

  /// No description provided for @communityNoCommunitiesDescription.
  ///
  /// In en, this message translates to:
  /// **'Join a community to see it here.'**
  String get communityNoCommunitiesDescription;

  /// No description provided for @communityJoinedFamilies.
  ///
  /// In en, this message translates to:
  /// **'Joined Families'**
  String get communityJoinedFamilies;

  /// No description provided for @communityJoinedMilestones.
  ///
  /// In en, this message translates to:
  /// **'Joined Milestones'**
  String get communityJoinedMilestones;

  /// No description provided for @communityRecommendedFamilies.
  ///
  /// In en, this message translates to:
  /// **'Recommended Families'**
  String get communityRecommendedFamilies;

  /// No description provided for @communityRecommendedMilestones.
  ///
  /// In en, this message translates to:
  /// **'Recommended Milestones'**
  String get communityRecommendedMilestones;

  /// Number of members in a community
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No members} =1{1 member} other{{count} members}}'**
  String communityMemberCount(int count);

  /// No description provided for @communityJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get communityJoin;

  /// No description provided for @communityJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Community'**
  String get communityJoinTitle;

  /// No description provided for @communityJoinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Would you like to send a request to join this community?'**
  String get communityJoinPrompt;

  /// No description provided for @communitySendJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Join Request'**
  String get communitySendJoinRequest;

  /// No description provided for @communityJoinRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Join request sent successfully!'**
  String get communityJoinRequestSent;

  /// No description provided for @communityDetailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load community'**
  String get communityDetailLoadFailed;

  /// No description provided for @communityDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Community Not Found'**
  String get communityDetailNotFound;

  /// No description provided for @communityDetailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to load community details.'**
  String get communityDetailUnavailable;

  /// No description provided for @communityDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get communityDetailDescription;

  /// No description provided for @communityDetailNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get communityDetailNoDescription;

  /// No description provided for @communityDetailNoDescriptionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No description available'**
  String get communityDetailNoDescriptionAvailable;

  /// No description provided for @communityDetailType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get communityDetailType;

  /// No description provided for @communityDetailAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get communityDetailAccess;

  /// No description provided for @communityDetailPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get communityDetailPrice;

  /// No description provided for @communityDetailVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get communityDetailVisibility;

  /// No description provided for @communityDetailStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get communityDetailStatus;

  /// No description provided for @communityDetailMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get communityDetailMembers;

  /// No description provided for @communityDetailOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get communityDetailOwner;

  /// No description provided for @communityDetailCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get communityDetailCreated;

  /// No description provided for @communityDetailUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get communityDetailUpdated;

  /// No description provided for @resourceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for resources...'**
  String get resourceSearchHint;

  /// No description provided for @resourceTabWebinar.
  ///
  /// In en, this message translates to:
  /// **'Webinar'**
  String get resourceTabWebinar;

  /// No description provided for @resourceTabExperts.
  ///
  /// In en, this message translates to:
  /// **'Experts'**
  String get resourceTabExperts;

  /// No description provided for @resourceTabResources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resourceTabResources;

  /// No description provided for @resourceNoResourcesFound.
  ///
  /// In en, this message translates to:
  /// **'No resources found'**
  String get resourceNoResourcesFound;

  /// No description provided for @resourceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load resources'**
  String get resourceLoadFailed;

  /// No description provided for @resourceNoResourcesDescription.
  ///
  /// In en, this message translates to:
  /// **'No resources are available at the moment.'**
  String get resourceNoResourcesDescription;

  /// No description provided for @resourceFindResources.
  ///
  /// In en, this message translates to:
  /// **'Find Resources'**
  String get resourceFindResources;

  /// No description provided for @resourceFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Resources'**
  String get resourceFilterTitle;

  /// No description provided for @resourceApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get resourceApplyFilters;

  /// No description provided for @resourceFileType.
  ///
  /// In en, this message translates to:
  /// **'File Type'**
  String get resourceFileType;

  /// No description provided for @resourceCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get resourceCategory;

  /// No description provided for @resourceSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get resourceSelectCategory;

  /// No description provided for @resourcePremiumOnly.
  ///
  /// In en, this message translates to:
  /// **'Premium Only'**
  String get resourcePremiumOnly;

  /// No description provided for @resourceFileTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get resourceFileTypeVideo;

  /// No description provided for @resourceFileTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get resourceFileTypeAudio;

  /// No description provided for @resourceCategoryParenting.
  ///
  /// In en, this message translates to:
  /// **'Parenting'**
  String get resourceCategoryParenting;

  /// No description provided for @resourceCategoryNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get resourceCategoryNutrition;

  /// No description provided for @resourceCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get resourceCategoryHealth;

  /// No description provided for @resourceCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get resourceCategoryEducation;

  /// No description provided for @resourcePremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get resourcePremium;

  /// No description provided for @resourceOpenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This resource is not available.'**
  String get resourceOpenUnavailable;

  /// No description provided for @resourceOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to open the resource.'**
  String get resourceOpenFailed;

  /// No description provided for @resourceDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Resource'**
  String get resourceDetailTitle;

  /// Number of resource downloads
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 download} other{{count} downloads}}'**
  String resourceDownloads(int count);

  /// No description provided for @resourceDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get resourceDetailDescription;

  /// No description provided for @resourceDetailCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created By'**
  String get resourceDetailCreatedBy;

  /// No description provided for @resourceDetailPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get resourceDetailPublished;

  /// No description provided for @resourceOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Resource'**
  String get resourceOpen;

  /// No description provided for @resourceViewMore.
  ///
  /// In en, this message translates to:
  /// **'View More'**
  String get resourceViewMore;

  /// No description provided for @commonFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get commonFree;

  /// No description provided for @webinarFindWebinars.
  ///
  /// In en, this message translates to:
  /// **'Find Webinars'**
  String get webinarFindWebinars;

  /// No description provided for @webinarNoWebinarsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No webinars available'**
  String get webinarNoWebinarsAvailable;

  /// No description provided for @webinarNoWebinarsDescription.
  ///
  /// In en, this message translates to:
  /// **'No webinars match the selected filters.'**
  String get webinarNoWebinarsDescription;

  /// No description provided for @webinarFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Webinars'**
  String get webinarFilterTitle;

  /// No description provided for @webinarApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get webinarApplyFilters;

  /// No description provided for @webinarCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get webinarCategory;

  /// No description provided for @webinarStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get webinarStatus;

  /// No description provided for @webinarCategoryParenting.
  ///
  /// In en, this message translates to:
  /// **'Parenting'**
  String get webinarCategoryParenting;

  /// No description provided for @webinarCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get webinarCategoryHealth;

  /// No description provided for @webinarCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get webinarCategoryEducation;

  /// No description provided for @webinarCategoryNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get webinarCategoryNutrition;

  /// No description provided for @webinarCategoryPsychology.
  ///
  /// In en, this message translates to:
  /// **'Psychology'**
  String get webinarCategoryPsychology;

  /// No description provided for @webinarStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get webinarStatusUpcoming;

  /// No description provided for @webinarStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get webinarStatusLive;

  /// No description provided for @webinarStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get webinarStatusCompleted;

  /// No description provided for @webinarStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get webinarStatusCancelled;

  /// No description provided for @webinarDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Webinar Details'**
  String get webinarDetailTitle;

  /// No description provided for @webinarRegistrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Register for Webinar'**
  String get webinarRegistrationTitle;

  /// Webinar registration dialog speaker label
  ///
  /// In en, this message translates to:
  /// **'With {speaker}'**
  String webinarWithSpeaker(String speaker);

  /// No description provided for @webinarRegistrationPaidPrompt.
  ///
  /// In en, this message translates to:
  /// **'Would you like to register for this webinar? Payment will be required to complete your registration.'**
  String get webinarRegistrationPaidPrompt;

  /// No description provided for @webinarRegistrationPrompt.
  ///
  /// In en, this message translates to:
  /// **'Would you like to register for this webinar?'**
  String get webinarRegistrationPrompt;

  /// Webinar registration button with price
  ///
  /// In en, this message translates to:
  /// **'Register for {amount}'**
  String webinarRegisterForAmount(String amount);

  /// No description provided for @webinarRegisterForFree.
  ///
  /// In en, this message translates to:
  /// **'Register for Free'**
  String get webinarRegisterForFree;

  /// No description provided for @webinarRegistering.
  ///
  /// In en, this message translates to:
  /// **'Registering for webinar...'**
  String get webinarRegistering;

  /// No description provided for @webinarAbout.
  ///
  /// In en, this message translates to:
  /// **'About this webinar'**
  String get webinarAbout;

  /// No description provided for @webinarSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get webinarSpeaker;

  /// No description provided for @webinarSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get webinarSchedule;

  /// No description provided for @webinarDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get webinarDate;

  /// No description provided for @webinarTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get webinarTime;

  /// No description provided for @webinarParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get webinarParticipants;

  /// No description provided for @webinarRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get webinarRegistered;

  /// No description provided for @webinarMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get webinarMaximum;

  /// No description provided for @webinarRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get webinarRegistration;

  /// No description provided for @webinarEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get webinarEntry;

  /// No description provided for @webinarJoin.
  ///
  /// In en, this message translates to:
  /// **'Join Webinar'**
  String get webinarJoin;

  /// No description provided for @webinarCancelled.
  ///
  /// In en, this message translates to:
  /// **'Webinar Cancelled'**
  String get webinarCancelled;

  /// No description provided for @webinarWatchRecording.
  ///
  /// In en, this message translates to:
  /// **'Watch Recording'**
  String get webinarWatchRecording;

  /// No description provided for @meetupLocationServicesRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enable location services'**
  String get meetupLocationServicesRequired;

  /// No description provided for @meetupLocationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required.'**
  String get meetupLocationPermissionRequired;

  /// No description provided for @meetupLocationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable location permission to:'**
  String get meetupLocationPermissionTitle;

  /// No description provided for @meetupLocationBenefitNearby.
  ///
  /// In en, this message translates to:
  /// **'Find and connect with nearby parents.'**
  String get meetupLocationBenefitNearby;

  /// No description provided for @meetupLocationBenefitMeet.
  ///
  /// In en, this message translates to:
  /// **'Meet local parents and share experiences.'**
  String get meetupLocationBenefitMeet;

  /// No description provided for @meetupLocationBenefitChat.
  ///
  /// In en, this message translates to:
  /// **'Chat about your parenting journey.'**
  String get meetupLocationBenefitChat;

  /// No description provided for @meetupEnableLocation.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get meetupEnableLocation;

  /// No description provided for @meetupContinueWithoutLocation.
  ///
  /// In en, this message translates to:
  /// **'Continue without enabling'**
  String get meetupContinueWithoutLocation;

  /// No description provided for @villageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search communities...'**
  String get villageSearchHint;

  /// No description provided for @villageAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get villageAnnouncement;

  /// No description provided for @villageAnnouncementMessage.
  ///
  /// In en, this message translates to:
  /// **'Parents meetup this Sunday at 10:00 AM.'**
  String get villageAnnouncementMessage;

  /// No description provided for @villageAnnouncementTime.
  ///
  /// In en, this message translates to:
  /// **'Today • 12:36 PM'**
  String get villageAnnouncementTime;

  /// No description provided for @villageFamilyTab.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get villageFamilyTab;

  /// No description provided for @villageMilestonesTab.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get villageMilestonesTab;

  /// No description provided for @moderationBugReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a Bug'**
  String get moderationBugReportTitle;

  /// No description provided for @moderationBugReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Bug report submitted successfully!'**
  String get moderationBugReportSuccess;

  /// No description provided for @moderationBugReportHeading.
  ///
  /// In en, this message translates to:
  /// **'Something not working?'**
  String get moderationBugReportHeading;

  /// No description provided for @moderationBugReportDescription.
  ///
  /// In en, this message translates to:
  /// **'Tell us what went wrong so we can investigate and fix it.'**
  String get moderationBugReportDescription;

  /// No description provided for @moderationBugReportIssueLabel.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get moderationBugReportIssueLabel;

  /// No description provided for @moderationBugReportTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Unable to save my profile'**
  String get moderationBugReportTitleHint;

  /// No description provided for @moderationBugReportTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please describe the issue.'**
  String get moderationBugReportTitleRequired;

  /// No description provided for @moderationBugReportTitleTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please provide a little more detail.'**
  String get moderationBugReportTitleTooShort;

  /// No description provided for @moderationBugReportDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get moderationBugReportDescriptionLabel;

  /// No description provided for @moderationBugReportDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What happened? What did you expect to happen?'**
  String get moderationBugReportDescriptionHint;

  /// No description provided for @moderationBugReportDescriptionTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please provide at least 10 characters.'**
  String get moderationBugReportDescriptionTooShort;

  /// No description provided for @moderationBugReportStepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Steps to reproduce'**
  String get moderationBugReportStepsLabel;

  /// No description provided for @moderationBugReportOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get moderationBugReportOptional;

  /// No description provided for @moderationBugReportStepsHint.
  ///
  /// In en, this message translates to:
  /// **'1. Open...\n2. Tap...\n3. The app...'**
  String get moderationBugReportStepsHint;

  /// No description provided for @moderationSubmitBugReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Bug Report'**
  String get moderationSubmitBugReport;

  /// No description provided for @moderationBugReportPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Please avoid including passwords, payment details, or other sensitive information.'**
  String get moderationBugReportPrivacyNotice;

  /// No description provided for @moderationReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Reports'**
  String get moderationReportsTitle;

  /// No description provided for @moderationNoReportsFound.
  ///
  /// In en, this message translates to:
  /// **'No reports found.'**
  String get moderationNoReportsFound;

  /// Status label for a moderation report
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String moderationReportStatus(String status);

  /// No description provided for @userAddChildDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your child\'s profile information.'**
  String get userAddChildDescription;

  /// No description provided for @userEditChildDescription.
  ///
  /// In en, this message translates to:
  /// **'Edit your child\'s profile information.'**
  String get userEditChildDescription;

  /// No description provided for @userNoChildrenAdded.
  ///
  /// In en, this message translates to:
  /// **'No Children Added'**
  String get userNoChildrenAdded;

  /// No description provided for @userNoChildrenDescription.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any child profiles yet.'**
  String get userNoChildrenDescription;

  /// No description provided for @userSpecialist.
  ///
  /// In en, this message translates to:
  /// **'Specialist'**
  String get userSpecialist;

  /// No description provided for @userBookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book Appointment'**
  String get userBookAppointment;

  /// No description provided for @userExpertRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Your request has been sent successfully.'**
  String get userExpertRequestSent;

  /// No description provided for @userExpertsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load experts'**
  String get userExpertsLoadFailed;

  /// No description provided for @userNoExpertsFound.
  ///
  /// In en, this message translates to:
  /// **'No Experts Found'**
  String get userNoExpertsFound;

  /// No description provided for @userNoExpertsDescription.
  ///
  /// In en, this message translates to:
  /// **'There are no experts available at the moment.'**
  String get userNoExpertsDescription;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'Current user not found'**
  String get userNotFound;

  /// No description provided for @userExperienceValue.
  ///
  /// In en, this message translates to:
  /// **'8+ Years'**
  String get userExperienceValue;

  /// No description provided for @userExpertBio.
  ///
  /// In en, this message translates to:
  /// **'Experienced parenting consultant helping families with child behaviour, emotional wellbeing and early childhood development.'**
  String get userExpertBio;

  /// No description provided for @userExpertise.
  ///
  /// In en, this message translates to:
  /// **'Expertise'**
  String get userExpertise;

  /// No description provided for @userExpertiseParenting.
  ///
  /// In en, this message translates to:
  /// **'Parenting'**
  String get userExpertiseParenting;

  /// No description provided for @userExpertiseChildDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Child Development'**
  String get userExpertiseChildDevelopment;

  /// No description provided for @userExpertiseCounselling.
  ///
  /// In en, this message translates to:
  /// **'Counselling'**
  String get userExpertiseCounselling;

  /// No description provided for @userMaaDescription.
  ///
  /// In en, this message translates to:
  /// **'Maa refers to any gender with Compassion, Love, and full involvement in a child\'s growth.'**
  String get userMaaDescription;

  /// No description provided for @userOccupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get userOccupation;

  /// No description provided for @userOccupationWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get userOccupationWorking;

  /// No description provided for @userOccupationHomemaker.
  ///
  /// In en, this message translates to:
  /// **'Homemaker'**
  String get userOccupationHomemaker;

  /// No description provided for @resourceFileTypePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get resourceFileTypePdf;

  /// No description provided for @feedShareSubject.
  ///
  /// In en, this message translates to:
  /// **'A post from Imrabo'**
  String get feedShareSubject;

  /// No description provided for @paymentCreated.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String paymentCreated(String date);

  /// No description provided for @userMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get userMyProfile;

  /// No description provided for @userProfileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load profile'**
  String get userProfileLoadFailed;

  /// No description provided for @userNoProfileAvailable.
  ///
  /// In en, this message translates to:
  /// **'No profile available'**
  String get userNoProfileAvailable;

  /// No description provided for @commonPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get commonPhone;

  /// No description provided for @userMembership.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get userMembership;

  /// No description provided for @commonNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not Available'**
  String get commonNotAvailable;

  /// No description provided for @userRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get userRelationship;

  /// No description provided for @userDetailsLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Detail last updated: {date}'**
  String userDetailsLastUpdated(String date);

  /// No description provided for @userSelectDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get userSelectDateOfBirth;

  /// No description provided for @userSelectGenderRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select your gender'**
  String get userSelectGenderRequired;

  /// No description provided for @userSelectRelationshipRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select your relationship'**
  String get userSelectRelationshipRequired;

  /// No description provided for @userPersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get userPersonalInformation;

  /// No description provided for @userPersonalInformationHint.
  ///
  /// In en, this message translates to:
  /// **'Update your personal information below.'**
  String get userPersonalInformationHint;

  /// No description provided for @userNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get userNameRequired;

  /// No description provided for @userEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an email'**
  String get userEmailRequired;

  /// No description provided for @userProfileManagement.
  ///
  /// In en, this message translates to:
  /// **'Profile management'**
  String get userProfileManagement;

  /// No description provided for @userChildProfile.
  ///
  /// In en, this message translates to:
  /// **'Child profile'**
  String get userChildProfile;

  /// No description provided for @userMaaProfile.
  ///
  /// In en, this message translates to:
  /// **'Maa profile'**
  String get userMaaProfile;

  /// No description provided for @userPostsAndWisdoms.
  ///
  /// In en, this message translates to:
  /// **'Posts & Wisdoms'**
  String get userPostsAndWisdoms;

  /// No description provided for @userYourPosts.
  ///
  /// In en, this message translates to:
  /// **'Your posts'**
  String get userYourPosts;

  /// No description provided for @userSavedWisdoms.
  ///
  /// In en, this message translates to:
  /// **'Saved wisdoms'**
  String get userSavedWisdoms;

  /// No description provided for @userPreferencesAndPersonalization.
  ///
  /// In en, this message translates to:
  /// **'Preferences & personalization'**
  String get userPreferencesAndPersonalization;

  /// No description provided for @commonSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get commonSupport;

  /// No description provided for @commonPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get commonPrivacyPolicy;

  /// No description provided for @userBiometricNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication is not supported on this device.'**
  String get userBiometricNotSupported;

  /// No description provided for @userNoBiometricsEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No biometrics enrolled. Please set up Fingerprint/Face ID in settings.'**
  String get userNoBiometricsEnrolled;

  /// No description provided for @userBiometricAuthenticationReason.
  ///
  /// In en, this message translates to:
  /// **'Please authenticate to enable Biometric Login'**
  String get userBiometricAuthenticationReason;

  /// No description provided for @userPreferencesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Preferences updated'**
  String get userPreferencesUpdated;

  /// No description provided for @userPreferencesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load preferences.'**
  String get userPreferencesLoadFailed;

  /// No description provided for @userAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get userAppearance;

  /// No description provided for @userNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get userNotifications;

  /// No description provided for @userMasterNotificationSwitch.
  ///
  /// In en, this message translates to:
  /// **'Master notification switch'**
  String get userMasterNotificationSwitch;

  /// No description provided for @commonSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get commonSecurity;

  /// No description provided for @userSelectRatingRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a rating.'**
  String get userSelectRatingRequired;

  /// No description provided for @userFeedbackSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback!'**
  String get userFeedbackSubmitted;

  /// No description provided for @userFeedbackHeading.
  ///
  /// In en, this message translates to:
  /// **'How are we doing?'**
  String get userFeedbackHeading;

  /// No description provided for @userFeedbackDescription.
  ///
  /// In en, this message translates to:
  /// **'Your feedback helps us make Imrabo better for parents.'**
  String get userFeedbackDescription;

  /// No description provided for @userRateExperience.
  ///
  /// In en, this message translates to:
  /// **'Rate your experience'**
  String get userRateExperience;

  /// No description provided for @userYourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get userYourFeedback;

  /// No description provided for @userFeedbackRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your feedback.'**
  String get userFeedbackRequired;

  /// No description provided for @userFeedbackTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least 10 characters.'**
  String get userFeedbackTooShort;

  /// No description provided for @userRelationshipSelectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Your relationship with child allows Imrabo to show relevant information and families'**
  String get userRelationshipSelectionDescription;

  /// No description provided for @userEmailApplicationNotFound.
  ///
  /// In en, this message translates to:
  /// **'No email application found.'**
  String get userEmailApplicationNotFound;

  /// No description provided for @userAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'Account Suspended'**
  String get userAccountSuspended;

  /// No description provided for @userAccountDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Account Deactivated'**
  String get userAccountDeactivated;

  /// No description provided for @userAccountSuspendedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your account has been temporarily suspended. If you believe this is a mistake, please contact our support team.'**
  String get userAccountSuspendedDescription;

  /// No description provided for @userAccountDeactivatedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deactivated. Please contact support if you would like to reactivate your account.'**
  String get userAccountDeactivatedDescription;

  /// No description provided for @userParentingExpert.
  ///
  /// In en, this message translates to:
  /// **'Parenting Expert'**
  String get userParentingExpert;

  /// No description provided for @userExpertDetailBio.
  ///
  /// In en, this message translates to:
  /// **'Experienced parenting expert dedicated to helping parents navigate child behaviour, emotional wellbeing and healthy family relationships.'**
  String get userExpertDetailBio;

  /// No description provided for @userAreasOfExpertise.
  ///
  /// In en, this message translates to:
  /// **'Areas of Expertise'**
  String get userAreasOfExpertise;

  /// No description provided for @userExpertiseChildBehaviour.
  ///
  /// In en, this message translates to:
  /// **'Child Behaviour'**
  String get userExpertiseChildBehaviour;

  /// No description provided for @userExpertiseEmotionalWellbeing.
  ///
  /// In en, this message translates to:
  /// **'Emotional Wellbeing'**
  String get userExpertiseEmotionalWellbeing;

  /// No description provided for @userExpertiseFamilyGuidance.
  ///
  /// In en, this message translates to:
  /// **'Family Guidance'**
  String get userExpertiseFamilyGuidance;

  /// No description provided for @userProfessionalInformation.
  ///
  /// In en, this message translates to:
  /// **'Professional Information'**
  String get userProfessionalInformation;

  /// No description provided for @userSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get userSendRequest;

  /// No description provided for @userSelectDateAndTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select date and time'**
  String get userSelectDateAndTimeRequired;

  /// No description provided for @userConsultationType.
  ///
  /// In en, this message translates to:
  /// **'Consultation Type'**
  String get userConsultationType;

  /// No description provided for @userConsultationVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get userConsultationVideo;

  /// No description provided for @userConsultationVoiceCall.
  ///
  /// In en, this message translates to:
  /// **'Voice Call'**
  String get userConsultationVoiceCall;

  /// No description provided for @userConsultationChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get userConsultationChat;

  /// No description provided for @userPreferredDate.
  ///
  /// In en, this message translates to:
  /// **'Preferred Date'**
  String get userPreferredDate;

  /// No description provided for @userSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get userSelectDate;

  /// No description provided for @userPreferredTime.
  ///
  /// In en, this message translates to:
  /// **'Preferred Time'**
  String get userPreferredTime;

  /// No description provided for @userSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get userSelectTime;

  /// No description provided for @userConsultationTopic.
  ///
  /// In en, this message translates to:
  /// **'Consultation Topic'**
  String get userConsultationTopic;

  /// No description provided for @userConsultationTopicHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Child Behaviour'**
  String get userConsultationTopicHint;

  /// No description provided for @userAdditionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes'**
  String get userAdditionalNotes;

  /// No description provided for @userAdditionalNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your concern or what you would like help with'**
  String get userAdditionalNotesHint;

  /// No description provided for @messageToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get messageToday;

  /// No description provided for @messageYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get messageYesterday;

  /// No description provided for @messageContactInfoHint.
  ///
  /// In en, this message translates to:
  /// **'tap here for contact info'**
  String get messageContactInfoHint;

  /// No description provided for @messageDeleted.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get messageDeleted;

  /// No description provided for @messageNoMessagesFound.
  ///
  /// In en, this message translates to:
  /// **'No messages found.'**
  String get messageNoMessagesFound;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageHint;

  /// No description provided for @commonNoInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get commonNoInternetConnection;

  /// No description provided for @commonPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get commonPending;

  /// No description provided for @commonOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get commonOverdue;

  /// No description provided for @authUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get authUnlock;

  /// No description provided for @authUnlockWithFaceId.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Face ID'**
  String get authUnlockWithFaceId;

  /// No description provided for @authUnlockWithFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Fingerprint'**
  String get authUnlockWithFingerprint;

  /// No description provided for @authUnlockWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Biometrics'**
  String get authUnlockWithBiometrics;

  /// No description provided for @authVerifyIdentity.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get authVerifyIdentity;

  /// No description provided for @authBiometricNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Biometric not available'**
  String get authBiometricNotAvailable;

  /// No description provided for @authNoBiometricsEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No biometrics enrolled'**
  String get authNoBiometricsEnrolled;

  /// No description provided for @authPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get authPermissionDenied;

  /// No description provided for @authAuthenticationFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed'**
  String get authAuthenticationFailed;

  /// No description provided for @authAuthenticating.
  ///
  /// In en, this message translates to:
  /// **'Authenticating...'**
  String get authAuthenticating;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({buildNumber})'**
  String appVersion(String version, String buildNumber);

  /// No description provided for @feed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feed;

  /// No description provided for @guide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get guide;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @commonUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Try again later.'**
  String get commonUnexpectedError;

  /// No description provided for @commonNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not Found'**
  String get commonNotFound;

  /// No description provided for @commonPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'The page you are looking for was not found.'**
  String get commonPageNotFound;

  /// No description provided for @commonGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get commonGoBack;

  /// No description provided for @commonHelpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get commonHelpAndSupport;

  /// No description provided for @commonHelpDescription.
  ///
  /// In en, this message translates to:
  /// **'If you need assistance, please contact support@Imrabo.in or check the documentation.'**
  String get commonHelpDescription;

  /// No description provided for @legalTermsContent.
  ///
  /// In en, this message translates to:
  /// **'Last Updated: 01 July 2026\n\nWelcome to Imrabo.\n\nBy downloading, accessing, or using the Imrabo mobile application, you agree to be bound by these Terms and Conditions.\n\n1. Acceptance of Terms\n\nBy using the application, you confirm that you are at least 18 years of age or are using the application under the supervision of a parent or legal guardian.\n\n2. User Accounts\n\n• You are responsible for maintaining the confidentiality of your account credentials.\n• You must provide accurate and up-to-date information.\n• You are responsible for all activities that occur under your account.\n\n3. User Content\n\nUsers may upload text, images, and other content.\n\nYou retain ownership of your content but grant Imrabo a non-exclusive license to use, store, display, and process the content for providing the service.\n\n4. Prohibited Activities\n\nUsers must not:\n\n• Upload unlawful or offensive content.\n• Violate intellectual property rights.\n• Impersonate another person.\n• Distribute malware or harmful software.\n• Misuse or disrupt the platform.\n\n5. Intellectual Property\n\nAll application content, branding, graphics, logos, and software remain the property of Imrabo unless otherwise stated.\n\n6. Third-Party Services\n\nThe application may integrate third-party services including Firebase, Google services, and payment providers. Their respective terms also apply.\n\n7. Privacy\n\nYour use of the application is also governed by our Privacy Policy.\n\n8. Account Suspension\n\nWe reserve the right to suspend or terminate accounts that violate these Terms.\n\n9. Disclaimer\n\nThe application is provided \"AS IS\" without warranties of any kind.\n\n10. Limitation of Liability\n\nTo the maximum extent permitted by law, Imrabo shall not be liable for indirect, incidental, or consequential damages arising from the use of the application.\n\n11. Changes to Terms\n\nWe may update these Terms periodically. Continued use of the application constitutes acceptance of the revised Terms.\n\n12. Governing Law\n\nThese Terms are governed by the laws of India.\n\n13. Contact\n\nWebsite:\nwww.Imrabo.in\n\nEmail:\nfounders.Imrabo@gmail.com'**
  String get legalTermsContent;

  /// No description provided for @userSupportRequestSubject.
  ///
  /// In en, this message translates to:
  /// **'Support Request'**
  String get userSupportRequestSubject;

  /// No description provided for @userSupportRequestBody.
  ///
  /// In en, this message translates to:
  /// **'Hi Imrabo Support,\n\nPlease describe your issue here.\n'**
  String get userSupportRequestBody;

  /// No description provided for @commonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// No description provided for @webinarMyRegistrations.
  ///
  /// In en, this message translates to:
  /// **'My Registrations'**
  String get webinarMyRegistrations;

  /// No description provided for @webinarRegistrationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load webinar registrations.'**
  String get webinarRegistrationsLoadFailed;

  /// No description provided for @webinarNoRegistrationsFound.
  ///
  /// In en, this message translates to:
  /// **'No registrations found'**
  String get webinarNoRegistrationsFound;

  /// No description provided for @webinarNoRegistrationsDescription.
  ///
  /// In en, this message translates to:
  /// **'You have not registered for any webinars yet.'**
  String get webinarNoRegistrationsDescription;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
