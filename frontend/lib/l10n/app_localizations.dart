import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_te.dart';
import 'app_localizations_tl.dart';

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
    Locale('hi'),
    Locale('ml'),
    Locale('te'),
    Locale('tl'),
  ];

  /// No description provided for @selectTown.
  ///
  /// In en, this message translates to:
  /// **'Select Town'**
  String get selectTown;

  /// No description provided for @searchProperties.
  ///
  /// In en, this message translates to:
  /// **'Search Properties'**
  String get searchProperties;

  /// No description provided for @apartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment'**
  String get apartment;

  /// No description provided for @house.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get house;

  /// No description provided for @studio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get studio;

  /// No description provided for @office.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get office;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @land.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get land;

  /// No description provided for @duplex.
  ///
  /// In en, this message translates to:
  /// **'Duplex'**
  String get duplex;

  /// No description provided for @villa.
  ///
  /// In en, this message translates to:
  /// **'Villa'**
  String get villa;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @access.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get access;

  /// No description provided for @favourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get favourite;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @properties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get properties;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @propertyFilter.
  ///
  /// In en, this message translates to:
  /// **'Property Filters'**
  String get propertyFilter;

  /// No description provided for @towns.
  ///
  /// In en, this message translates to:
  /// **'Towns'**
  String get towns;

  /// No description provided for @selectATown.
  ///
  /// In en, this message translates to:
  /// **'Select a Town'**
  String get selectATown;

  /// No description provided for @maxRent.
  ///
  /// In en, this message translates to:
  /// **'Maximum Rent'**
  String get maxRent;

  /// No description provided for @upTo.
  ///
  /// In en, this message translates to:
  /// **'Up to'**
  String get upTo;

  /// No description provided for @paymentFrequency.
  ///
  /// In en, this message translates to:
  /// **'Payment Frequency'**
  String get paymentFrequency;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @private.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get private;

  /// No description provided for @shared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get shared;

  /// No description provided for @toilet.
  ///
  /// In en, this message translates to:
  /// **'Toilet'**
  String get toilet;

  /// No description provided for @bathrooms.
  ///
  /// In en, this message translates to:
  /// **'Bathrooms'**
  String get bathrooms;

  /// No description provided for @kitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get kitchen;

  /// No description provided for @waterAvailable.
  ///
  /// In en, this message translates to:
  /// **'Water Available'**
  String get waterAvailable;

  /// No description provided for @electricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get electricity;

  /// No description provided for @parking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get parking;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get or;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @dontHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account'**
  String get dontHaveAnAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @noFavouriteYet.
  ///
  /// In en, this message translates to:
  /// **'No favourites yet'**
  String get noFavouriteYet;

  /// No description provided for @amenities.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get amenities;

  /// No description provided for @houseRules.
  ///
  /// In en, this message translates to:
  /// **'House Rules'**
  String get houseRules;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @expiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires At'**
  String get expiresAt;

  /// No description provided for @buyToken.
  ///
  /// In en, this message translates to:
  /// **'Buy Token'**
  String get buyToken;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @availableTokens.
  ///
  /// In en, this message translates to:
  /// **'Available Tokens'**
  String get availableTokens;

  /// No description provided for @tokensBought.
  ///
  /// In en, this message translates to:
  /// **'Tokens Bought'**
  String get tokensBought;

  /// No description provided for @propertiesLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Properties Last Month'**
  String get propertiesLastMonth;

  /// No description provided for @recentActivities.
  ///
  /// In en, this message translates to:
  /// **'Recent Activities'**
  String get recentActivities;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @addProperty.
  ///
  /// In en, this message translates to:
  /// **'Add Property'**
  String get addProperty;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @mySubscriptions.
  ///
  /// In en, this message translates to:
  /// **'My Subscriptions'**
  String get mySubscriptions;

  /// No description provided for @noPropertiesFound.
  ///
  /// In en, this message translates to:
  /// **'No Properties Found'**
  String get noPropertiesFound;

  /// No description provided for @privacyPolicies.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policies'**
  String get privacyPolicies;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get last7Days;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get lastMonth;

  /// No description provided for @last3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 Months'**
  String get last3Months;

  /// No description provided for @basicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInfo;

  /// No description provided for @continu.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continu;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @detail.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get detail;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Security Deposit'**
  String get deposit;

  /// No description provided for @features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get features;

  /// No description provided for @contactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInfo;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get addImage;

  /// No description provided for @addVideo.
  ///
  /// In en, this message translates to:
  /// **'Add Video'**
  String get addVideo;

  /// No description provided for @noMediaAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No media added yet'**
  String get noMediaAddedYet;

  /// No description provided for @addImagesOrVideosToDisplayHere.
  ///
  /// In en, this message translates to:
  /// **'Add images or videos to display here'**
  String get addImagesOrVideosToDisplayHere;

  /// No description provided for @submitMedia.
  ///
  /// In en, this message translates to:
  /// **'Submit Media'**
  String get submitMedia;

  /// No description provided for @addPropertyMedia.
  ///
  /// In en, this message translates to:
  /// **'Add Property Media'**
  String get addPropertyMedia;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter Email'**
  String get enterEmail;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid Email'**
  String get invalidEmail;

  /// No description provided for @minimum6Characters.
  ///
  /// In en, this message translates to:
  /// **'Minimum 6 characters'**
  String get minimum6Characters;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get enterPassword;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter Full Name'**
  String get enterFullName;

  /// No description provided for @invalidName.
  ///
  /// In en, this message translates to:
  /// **'Invalid Name'**
  String get invalidName;

  /// No description provided for @alreadyHaveAnAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get alreadyHaveAnAccountLogin;

  /// No description provided for @whatsTheTitleOfYourListing.
  ///
  /// In en, this message translates to:
  /// **'What’s the title of your listing?'**
  String get whatsTheTitleOfYourListing;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Modern Studio in Moleque'**
  String get titleExample;

  /// No description provided for @enterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Title.'**
  String get enterTitle;

  /// No description provided for @tellUsMoreAboutIt.
  ///
  /// In en, this message translates to:
  /// **'Tell us more about it.'**
  String get tellUsMoreAboutIt;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @descriptionExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Fully tiled studio with great lighting, close to public transport.'**
  String get descriptionExample;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter Description.'**
  String get enterDescription;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @thisImageHasAlreadyBeenAdded.
  ///
  /// In en, this message translates to:
  /// **'This image has already been added.'**
  String get thisImageHasAlreadyBeenAdded;

  /// No description provided for @pleaseSelectAPortraitImageSimilarToMobileScreenRatio.
  ///
  /// In en, this message translates to:
  /// **'Please select a portrait image similar to a mobile screen ratio.'**
  String get pleaseSelectAPortraitImageSimilarToMobileScreenRatio;

  /// No description provided for @pleaseSelectAPortraitImageTallerThanWide.
  ///
  /// In en, this message translates to:
  /// **'Please select a portrait image (taller than wide).'**
  String get pleaseSelectAPortraitImageTallerThanWide;

  /// No description provided for @failedToLoadImagePleaseTryAnotherFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load image. Please try another file.'**
  String get failedToLoadImagePleaseTryAnotherFile;

  /// No description provided for @imageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Image Removed.'**
  String get imageRemoved;

  /// No description provided for @addPropertyImagesMax6.
  ///
  /// In en, this message translates to:
  /// **'Add Property Images (max 6)'**
  String get addPropertyImagesMax6;

  /// No description provided for @selectSomeImages.
  ///
  /// In en, this message translates to:
  /// **'Select Some Images'**
  String get selectSomeImages;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @pleaseSelectAPortraitVideoWithARatioSimilarToAMobileScreen.
  ///
  /// In en, this message translates to:
  /// **'Please select a portrait video with a ratio similar to a mobile screen.'**
  String get pleaseSelectAPortraitVideoWithARatioSimilarToAMobileScreen;

  /// No description provided for @theSelectedVideoIsTooLarge4MB.
  ///
  /// In en, this message translates to:
  /// **'The selected video is too large (>4MB).'**
  String get theSelectedVideoIsTooLarge4MB;

  /// No description provided for @thisVideoHasAlreadyBeenAdded.
  ///
  /// In en, this message translates to:
  /// **'This video has already been added.'**
  String get thisVideoHasAlreadyBeenAdded;

  /// No description provided for @videoAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Video added successfully.'**
  String get videoAddedSuccessfully;

  /// No description provided for @failedToLoadVideoPleaseTryAnotherFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load video. Please try another file.'**
  String get failedToLoadVideoPleaseTryAnotherFile;

  /// No description provided for @videoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Video Removed.'**
  String get videoRemoved;

  /// No description provided for @addPropertyVideos1MinMax.
  ///
  /// In en, this message translates to:
  /// **'Add Property Videos (1 min max)'**
  String get addPropertyVideos1MinMax;

  /// No description provided for @describeToUsWhereThisPropertyIsLocatedWithTheStreet.
  ///
  /// In en, this message translates to:
  /// **'Describe where this property is located with the street name.'**
  String get describeToUsWhereThisPropertyIsLocatedWithTheStreet;

  /// No description provided for @street.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get street;

  /// No description provided for @streetExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Oxford Street'**
  String get streetExample;

  /// No description provided for @enterStreet.
  ///
  /// In en, this message translates to:
  /// **'Enter Street'**
  String get enterStreet;

  /// No description provided for @landmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get landmark;

  /// No description provided for @landmarkExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Opposite Walmart'**
  String get landmarkExample;

  /// No description provided for @enterLandmark.
  ///
  /// In en, this message translates to:
  /// **'Enter Landmark'**
  String get enterLandmark;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @fillInTheDetailsOfTheAgentInChargeOfTheProperty.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details of the agent in charge of the property.'**
  String get fillInTheDetailsOfTheAgentInChargeOfTheProperty;

  /// No description provided for @agentName.
  ///
  /// In en, this message translates to:
  /// **'Agent Name'**
  String get agentName;

  /// No description provided for @agentNameExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Walter White'**
  String get agentNameExample;

  /// No description provided for @enterAgentName.
  ///
  /// In en, this message translates to:
  /// **'Enter Agent Name'**
  String get enterAgentName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @enterPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter Phone Number'**
  String get enterPhone;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'Whatsapp'**
  String get whatsapp;

  /// No description provided for @enterWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Enter Whatsapp Number'**
  String get enterWhatsapp;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @canYouTellUsWhichCountryThePropertyIsLocated.
  ///
  /// In en, this message translates to:
  /// **'Can you tell us which country the property is located in?'**
  String get canYouTellUsWhichCountryThePropertyIsLocated;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @enterCountry.
  ///
  /// In en, this message translates to:
  /// **'Enter Country'**
  String get enterCountry;

  /// No description provided for @selectACountry.
  ///
  /// In en, this message translates to:
  /// **'Select a Country'**
  String get selectACountry;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @cityExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., London'**
  String get cityExample;

  /// No description provided for @enterCity.
  ///
  /// In en, this message translates to:
  /// **'Enter City'**
  String get enterCity;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blockExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Block or Neighborhood'**
  String get blockExample;

  /// No description provided for @enterBlockNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Block Number'**
  String get enterBlockNumber;

  /// No description provided for @tellUsAboutThePropertysKeyDetails.
  ///
  /// In en, this message translates to:
  /// **'Tell us about the property’s key details.'**
  String get tellUsAboutThePropertysKeyDetails;

  /// No description provided for @propertyType.
  ///
  /// In en, this message translates to:
  /// **'Property Type'**
  String get propertyType;

  /// No description provided for @selectPropertyType.
  ///
  /// In en, this message translates to:
  /// **'Select Property Type'**
  String get selectPropertyType;

  /// No description provided for @enterSize.
  ///
  /// In en, this message translates to:
  /// **'Enter Size'**
  String get enterSize;

  /// No description provided for @floorLevel.
  ///
  /// In en, this message translates to:
  /// **'Floor Level'**
  String get floorLevel;

  /// No description provided for @enterFloorLevel.
  ///
  /// In en, this message translates to:
  /// **'Enter Floor Level'**
  String get enterFloorLevel;

  /// No description provided for @tellUsAboutTheBasicAmenitiesOfTheProperty.
  ///
  /// In en, this message translates to:
  /// **'Tell us about the property’s basic amenities.'**
  String get tellUsAboutTheBasicAmenitiesOfTheProperty;

  /// No description provided for @toiletType.
  ///
  /// In en, this message translates to:
  /// **'Toilet Type'**
  String get toiletType;

  /// No description provided for @selectToiletType.
  ///
  /// In en, this message translates to:
  /// **'Select Toilet Type'**
  String get selectToiletType;

  /// No description provided for @bathroomType.
  ///
  /// In en, this message translates to:
  /// **'Bathroom Type'**
  String get bathroomType;

  /// No description provided for @selectBathroomType.
  ///
  /// In en, this message translates to:
  /// **'Select Bathroom Type'**
  String get selectBathroomType;

  /// No description provided for @kitchenType.
  ///
  /// In en, this message translates to:
  /// **'Kitchen Type'**
  String get kitchenType;

  /// No description provided for @selectKitchenType.
  ///
  /// In en, this message translates to:
  /// **'Select Kitchen Type'**
  String get selectKitchenType;

  /// No description provided for @meterType.
  ///
  /// In en, this message translates to:
  /// **'Meter Type'**
  String get meterType;

  /// No description provided for @prepaid.
  ///
  /// In en, this message translates to:
  /// **'Prepaid'**
  String get prepaid;

  /// No description provided for @postpaid.
  ///
  /// In en, this message translates to:
  /// **'Postpaid'**
  String get postpaid;

  /// No description provided for @selectMeterType.
  ///
  /// In en, this message translates to:
  /// **'Select Meter Type'**
  String get selectMeterType;

  /// No description provided for @tellUsMoreAboutTheBasicAmenitiesOfTheProperty.
  ///
  /// In en, this message translates to:
  /// **'Tell us more about the property’s basic amenities. Scroll down and make sure to check what’s available'**
  String get tellUsMoreAboutTheBasicAmenitiesOfTheProperty;

  /// No description provided for @isItFurnished.
  ///
  /// In en, this message translates to:
  /// **'Is it furnished?'**
  String get isItFurnished;

  /// No description provided for @isWaterAvailable.
  ///
  /// In en, this message translates to:
  /// **'Is water available?'**
  String get isWaterAvailable;

  /// No description provided for @isThereElectricity.
  ///
  /// In en, this message translates to:
  /// **'Is there electricity?'**
  String get isThereElectricity;

  /// No description provided for @isThereFreeInternet.
  ///
  /// In en, this message translates to:
  /// **'Is there free Internet?'**
  String get isThereFreeInternet;

  /// No description provided for @isParkingAvailable.
  ///
  /// In en, this message translates to:
  /// **'Is parking available?'**
  String get isParkingAvailable;

  /// No description provided for @isThereABalcony_question.
  ///
  /// In en, this message translates to:
  /// **'Is there a balcony?'**
  String get isThereABalcony_question;

  /// No description provided for @isThereCeilingFanOrAC_question.
  ///
  /// In en, this message translates to:
  /// **'Is there a ceiling fan or AC?'**
  String get isThereCeilingFanOrAC_question;

  /// No description provided for @areTheFloorTiled.
  ///
  /// In en, this message translates to:
  /// **'Are the floors tiled?'**
  String get areTheFloorTiled;

  /// No description provided for @pinTheMarkerToTheExactLocationOfTheProperty.
  ///
  /// In en, this message translates to:
  /// **'Pin the marker to the exact location of the property.'**
  String get pinTheMarkerToTheExactLocationOfTheProperty;

  /// No description provided for @tellUsThePriceOfTheProperty.
  ///
  /// In en, this message translates to:
  /// **'Tell us the price of the property.'**
  String get tellUsThePriceOfTheProperty;

  /// No description provided for @quarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get quarterly;

  /// No description provided for @selectPaymentFrequency.
  ///
  /// In en, this message translates to:
  /// **'Select Payment Frequency'**
  String get selectPaymentFrequency;

  /// No description provided for @enterPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter Price.'**
  String get enterPrice;

  /// No description provided for @securityDeposite.
  ///
  /// In en, this message translates to:
  /// **'Security Deposit'**
  String get securityDeposite;

  /// No description provided for @enterSecurityDeposite.
  ///
  /// In en, this message translates to:
  /// **'Enter Security Deposit.'**
  String get enterSecurityDeposite;

  /// No description provided for @whatAreSomeOfTheRulesOfTheProperty.
  ///
  /// In en, this message translates to:
  /// **'What are some of the rules of the property?'**
  String get whatAreSomeOfTheRulesOfTheProperty;

  /// No description provided for @isSmokingAllowed.
  ///
  /// In en, this message translates to:
  /// **'Is smoking allowed?'**
  String get isSmokingAllowed;

  /// No description provided for @arePetsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Are pets allowed?'**
  String get arePetsAllowed;

  /// No description provided for @areVisitorsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Are visitors allowed?'**
  String get areVisitorsAllowed;

  /// No description provided for @selectQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Select Quiet Hours'**
  String get selectQuietHours;

  /// No description provided for @noQuietHours.
  ///
  /// In en, this message translates to:
  /// **'No Quiet Hours'**
  String get noQuietHours;

  /// No description provided for @addYourReview.
  ///
  /// In en, this message translates to:
  /// **'Add Your Review'**
  String get addYourReview;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @commentExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Nice environment.'**
  String get commentExample;

  /// No description provided for @enterComment.
  ///
  /// In en, this message translates to:
  /// **'Enter Comment.'**
  String get enterComment;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get submitReview;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submitting;

  /// No description provided for @locationDetails.
  ///
  /// In en, this message translates to:
  /// **'Location Details'**
  String get locationDetails;

  /// No description provided for @agent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get agent;

  /// No description provided for @views.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get views;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @pleaseEnterAReason.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason.'**
  String get pleaseEnterAReason;

  /// No description provided for @reasonMustBeMax30Words.
  ///
  /// In en, this message translates to:
  /// **'Reason must be a maximum of 30 words.'**
  String get reasonMustBeMax30Words;

  /// No description provided for @reportProperty.
  ///
  /// In en, this message translates to:
  /// **'Report Property'**
  String get reportProperty;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @reasonExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., This is not a property.'**
  String get reasonExample;

  /// No description provided for @enterReason.
  ///
  /// In en, this message translates to:
  /// **'Enter Reason.'**
  String get enterReason;

  /// No description provided for @anonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anonymous;

  /// No description provided for @noReviewsYetBeTheFirstToAddOne.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Be the first to add one!'**
  String get noReviewsYetBeTheFirstToAddOne;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More...'**
  String get more;

  /// No description provided for @enterWhatsappNumber_generic.
  ///
  /// In en, this message translates to:
  /// **'Enter Whatsapp'**
  String get enterWhatsappNumber_generic;

  /// No description provided for @failedToLoadPropertyData.
  ///
  /// In en, this message translates to:
  /// **'Failed to load property data.'**
  String get failedToLoadPropertyData;

  /// No description provided for @smokingAllowed.
  ///
  /// In en, this message translates to:
  /// **'Smoking Allowed'**
  String get smokingAllowed;

  /// No description provided for @petAllowed.
  ///
  /// In en, this message translates to:
  /// **'Pets Allowed'**
  String get petAllowed;

  /// No description provided for @visitorsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Visitors Allowed'**
  String get visitorsAllowed;

  /// No description provided for @noPropertiesFoundTryAdjustingYourFilters.
  ///
  /// In en, this message translates to:
  /// **'No properties found. Try adjusting your filters.'**
  String get noPropertiesFoundTryAdjustingYourFilters;

  /// No description provided for @expires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expires;

  /// No description provided for @cities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get cities;

  /// No description provided for @selectACity.
  ///
  /// In en, this message translates to:
  /// **'Select a City'**
  String get selectACity;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get selectCity;

  /// No description provided for @editPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Edit Phone Number'**
  String get editPhoneNumber;

  /// No description provided for @pleaseEnterAPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a phone number'**
  String get pleaseEnterAPhoneNumber;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get invalidPhoneNumber;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @changePasswordDrawer.
  ///
  /// In en, this message translates to:
  /// **'Change Password Drawer'**
  String get changePasswordDrawer;

  /// No description provided for @myProperties.
  ///
  /// In en, this message translates to:
  /// **'My Properties'**
  String get myProperties;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Location Required'**
  String get locationRequired;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @pleaseEnterYourCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password.'**
  String get pleaseEnterYourCurrentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @passwordMustBeAtLeast6CharactersLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long.'**
  String get passwordMustBeAtLeast6CharactersLong;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @passwordsDoNotMatch_error.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch_error;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @updatePropertyImagesMax6.
  ///
  /// In en, this message translates to:
  /// **'Update Property Images (max 6)'**
  String get updatePropertyImagesMax6;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @furnished.
  ///
  /// In en, this message translates to:
  /// **'Furnished'**
  String get furnished;

  /// No description provided for @wiFi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get wiFi;

  /// No description provided for @balcony.
  ///
  /// In en, this message translates to:
  /// **'Balcony'**
  String get balcony;

  /// No description provided for @ceilingFan.
  ///
  /// In en, this message translates to:
  /// **'Ceiling Fan'**
  String get ceilingFan;

  /// No description provided for @tiledFloor.
  ///
  /// In en, this message translates to:
  /// **'Tiled Floor'**
  String get tiledFloor;

  /// No description provided for @bathroom.
  ///
  /// In en, this message translates to:
  /// **'Bathroom'**
  String get bathroom;

  /// No description provided for @searchProperty.
  ///
  /// In en, this message translates to:
  /// **'Search property...'**
  String get searchProperty;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @noDescriptionProvided.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get noDescriptionProvided;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @stories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get stories;

  /// No description provided for @reels.
  ///
  /// In en, this message translates to:
  /// **'Reels'**
  String get reels;

  /// No description provided for @selectYourCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Your Country'**
  String get selectYourCountry;

  /// No description provided for @errorFetchingProperty.
  ///
  /// In en, this message translates to:
  /// **'Error fetching property'**
  String get errorFetchingProperty;

  /// No description provided for @errorUpdatingStatus.
  ///
  /// In en, this message translates to:
  /// **'Error updating status'**
  String get errorUpdatingStatus;

  /// No description provided for @invalidDataFormatFromServer.
  ///
  /// In en, this message translates to:
  /// **'Invalid data format from server'**
  String get invalidDataFormatFromServer;

  /// No description provided for @noChangesToSave.
  ///
  /// In en, this message translates to:
  /// **'No changes to save.'**
  String get noChangesToSave;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed'**
  String get updateFailed;

  /// No description provided for @failedToUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile:'**
  String get failedToUpdateProfile;

  /// No description provided for @passwordsDoNotMatch_general.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch_general;

  /// No description provided for @currentPasswordCannotBeSameAsNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password cannot be the same as new password'**
  String get currentPasswordCannotBeSameAsNewPassword;

  /// No description provided for @passwordChangedSuccessfullyLoginAgain.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully. Please log in again.'**
  String get passwordChangedSuccessfullyLoginAgain;

  /// No description provided for @failedToChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password'**
  String get failedToChangePassword;

  /// No description provided for @failedToChangePasswordColon.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password:'**
  String get failedToChangePasswordColon;

  /// No description provided for @errorPropertyIdMissingCannotUpload.
  ///
  /// In en, this message translates to:
  /// **'Error: Property ID is missing. Cannot upload files.'**
  String get errorPropertyIdMissingCannotUpload;

  /// No description provided for @pleaseSelectFilesToUpload.
  ///
  /// In en, this message translates to:
  /// **'Please select files to upload.'**
  String get pleaseSelectFilesToUpload;

  /// No description provided for @filesUploadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Files uploaded successfully.'**
  String get filesUploadedSuccessfully;

  /// No description provided for @unexpectedErrorDuringFileUpload.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error during file upload.'**
  String get unexpectedErrorDuringFileUpload;

  /// No description provided for @propertyDetailsAreMissingCannotSubmit.
  ///
  /// In en, this message translates to:
  /// **'Property details are missing. Cannot submit.'**
  String get propertyDetailsAreMissingCannotSubmit;

  /// No description provided for @propertyDataIsEmptyCannotSubmit.
  ///
  /// In en, this message translates to:
  /// **'Property data is empty. Cannot submit.'**
  String get propertyDataIsEmptyCannotSubmit;

  /// No description provided for @propertySubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Property submitted successfully.'**
  String get propertySubmittedSuccessfully;

  /// No description provided for @unexpectedErrorDuringSubmission.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error during submission.'**
  String get unexpectedErrorDuringSubmission;

  /// No description provided for @cannotUpdatePropertyDataOrIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Cannot update: property data or ID missing.'**
  String get cannotUpdatePropertyDataOrIdMissing;

  /// No description provided for @propertyUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Property updated successfully.'**
  String get propertyUpdatedSuccessfully;

  /// No description provided for @unexpectedErrorDuringPropertyUpdate.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error during property update.'**
  String get unexpectedErrorDuringPropertyUpdate;

  /// No description provided for @propertyIdIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Property ID is required.'**
  String get propertyIdIsRequired;

  /// No description provided for @failedToFetchPropertyDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch property details.'**
  String get failedToFetchPropertyDetails;

  /// No description provided for @propertyNotFound.
  ///
  /// In en, this message translates to:
  /// **'Property not found.'**
  String get propertyNotFound;

  /// No description provided for @errorFetchingProperty_general.
  ///
  /// In en, this message translates to:
  /// **'Error fetching property.'**
  String get errorFetchingProperty_general;

  /// No description provided for @errorFetchingPlaces.
  ///
  /// In en, this message translates to:
  /// **'Error fetching places.'**
  String get errorFetchingPlaces;

  /// No description provided for @failedToLoadComments.
  ///
  /// In en, this message translates to:
  /// **'Failed to load comments.'**
  String get failedToLoadComments;

  /// No description provided for @commentAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Comment added successfully!'**
  String get commentAddedSuccessfully;

  /// No description provided for @failedToAddComment.
  ///
  /// In en, this message translates to:
  /// **'Failed to add comment.'**
  String get failedToAddComment;

  /// No description provided for @youMustBeLoggedInToReact.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to react.'**
  String get youMustBeLoggedInToReact;

  /// No description provided for @serverResponseInvalid.
  ///
  /// In en, this message translates to:
  /// **'Server response invalid.'**
  String get serverResponseInvalid;

  /// No description provided for @failedToUpdateReaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to update reaction.'**
  String get failedToUpdateReaction;

  /// No description provided for @failedToLoadReels.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reels.'**
  String get failedToLoadReels;

  /// No description provided for @serverDidNotReturnUpdatedCounts.
  ///
  /// In en, this message translates to:
  /// **'Server did not return updated counts.'**
  String get serverDidNotReturnUpdatedCounts;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @failedToLoadAuthState.
  ///
  /// In en, this message translates to:
  /// **'Failed to load auth state'**
  String get failedToLoadAuthState;

  /// No description provided for @invalidRegisterResponseFromServer.
  ///
  /// In en, this message translates to:
  /// **'Invalid register response from server'**
  String get invalidRegisterResponseFromServer;

  /// No description provided for @welcomeToSnaprent.
  ///
  /// In en, this message translates to:
  /// **'Welcome to SnapRent!'**
  String get welcomeToSnaprent;

  /// No description provided for @googleIdTokenNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Google ID token not available'**
  String get googleIdTokenNotAvailable;

  /// No description provided for @invalidLoginResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid login response'**
  String get invalidLoginResponse;

  /// No description provided for @failedToLoadCurrencyRatesFromApi.
  ///
  /// In en, this message translates to:
  /// **'Failed to load currency rates from API'**
  String get failedToLoadCurrencyRatesFromApi;

  /// No description provided for @failedToLoadCurrencyRatesFromApiAndCache.
  ///
  /// In en, this message translates to:
  /// **'Failed to load currency rates from API and cache'**
  String get failedToLoadCurrencyRatesFromApiAndCache;

  /// No description provided for @locationServicesAreDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled. Please enable them.'**
  String get locationServicesAreDisabled;

  /// No description provided for @countryNameCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Country name cannot be empty.'**
  String get countryNameCannotBeEmpty;

  /// No description provided for @couldNotFindCoordinatesForCountry.
  ///
  /// In en, this message translates to:
  /// **'Could not find coordinates for the provided country.'**
  String get couldNotFindCoordinatesForCountry;

  /// No description provided for @couldNotDeterminePlaceDetailsForCountry.
  ///
  /// In en, this message translates to:
  /// **'Could not determine place details for the country.'**
  String get couldNotDeterminePlaceDetailsForCountry;

  /// No description provided for @couldNotLaunch.
  ///
  /// In en, this message translates to:
  /// **'Could not launch'**
  String get couldNotLaunch;

  /// No description provided for @propertyNotFound_general.
  ///
  /// In en, this message translates to:
  /// **'Property not found'**
  String get propertyNotFound_general;

  /// No description provided for @couldNotGetLocationEnsureTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'Could not get location. Please ensure your location is turned on.'**
  String get couldNotGetLocationEnsureTurnedOn;

  /// No description provided for @orOpenLocationAndClickCenterButton.
  ///
  /// In en, this message translates to:
  /// **'or open your location and click the center button'**
  String get orOpenLocationAndClickCenterButton;

  /// No description provided for @rentMustBeGreaterThanOrEqualToSecurityDeposit.
  ///
  /// In en, this message translates to:
  /// **'Rent must be greater than or equal to the security deposit'**
  String get rentMustBeGreaterThanOrEqualToSecurityDeposit;

  /// No description provided for @enterAValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get enterAValidNumber;

  /// No description provided for @securityDepositCannotExceedRentAmount.
  ///
  /// In en, this message translates to:
  /// **'Security deposit cannot exceed rent amount'**
  String get securityDepositCannotExceedRentAmount;

  /// No description provided for @errorLoadingPropertyDetails.
  ///
  /// In en, this message translates to:
  /// **'Error loading property details.'**
  String get errorLoadingPropertyDetails;

  /// No description provided for @aboutThisProperty.
  ///
  /// In en, this message translates to:
  /// **'About This Property.'**
  String get aboutThisProperty;

  /// No description provided for @listedOn.
  ///
  /// In en, this message translates to:
  /// **'Listed on:'**
  String get listedOn;

  /// No description provided for @posted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get posted;

  /// No description provided for @nearBy.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearBy;

  /// No description provided for @new_label.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get new_label;

  /// No description provided for @myTokens.
  ///
  /// In en, this message translates to:
  /// **'My Tokens'**
  String get myTokens;

  /// No description provided for @untitledProperty.
  ///
  /// In en, this message translates to:
  /// **'Untitled Property'**
  String get untitledProperty;

  /// No description provided for @updating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get updating;

  /// No description provided for @updateMedia.
  ///
  /// In en, this message translates to:
  /// **'Update Media'**
  String get updateMedia;

  /// No description provided for @replyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to'**
  String get replyingTo;

  /// No description provided for @comment_hint.
  ///
  /// In en, this message translates to:
  /// **'comment...'**
  String get comment_hint;

  /// No description provided for @loginToComment.
  ///
  /// In en, this message translates to:
  /// **'Login to comment...'**
  String get loginToComment;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @moreReplies.
  ///
  /// In en, this message translates to:
  /// **'more replies'**
  String get moreReplies;

  /// No description provided for @stickyHeader.
  ///
  /// In en, this message translates to:
  /// **'Sticky Header'**
  String get stickyHeader;

  /// No description provided for @propertyAccessRestricted.
  ///
  /// In en, this message translates to:
  /// **'Property access restricted.'**
  String get propertyAccessRestricted;

  /// No description provided for @watchShortAdToUnlockReels.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to unlock the next reels.'**
  String get watchShortAdToUnlockReels;

  /// No description provided for @watchAdAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Watch Ad & Continue'**
  String get watchAdAndContinue;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get recommendedForYou;

  /// No description provided for @noReelsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No reels available.'**
  String get noReelsAvailable;

  /// No description provided for @tokenDurationDescription.
  ///
  /// In en, this message translates to:
  /// **'Each token lasts for 6 weeks, so take your time to explore and enjoy your real estate experience.'**
  String get tokenDurationDescription;

  /// No description provided for @oneSnapRentTokenEqualsOneProperty.
  ///
  /// In en, this message translates to:
  /// **'🏡 One SnapRent token equals one property!'**
  String get oneSnapRentTokenEqualsOneProperty;

  /// No description provided for @totalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Price:'**
  String get totalPrice;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @oopsScreenNotFound.
  ///
  /// In en, this message translates to:
  /// **'Oops! Screen Not Found'**
  String get oopsScreenNotFound;

  /// No description provided for @pageDoesNotExistOrHasBeenMoved.
  ///
  /// In en, this message translates to:
  /// **'The page you’re looking for doesn’t exist or has been moved.'**
  String get pageDoesNotExistOrHasBeenMoved;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get goHome;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'fr',
    'hi',
    'ml',
    'te',
    'tl',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'ml':
      return AppLocalizationsMl();
    case 'te':
      return AppLocalizationsTe();
    case 'tl':
      return AppLocalizationsTl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
