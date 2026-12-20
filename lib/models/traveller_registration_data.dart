class TravellerRegistrationData {
  String fullName;
  String email;
  String password;
  String nationality;
  DateTime? dateOfBirth;
  String phoneNumber;
  String countryCode;
  String gender; // 'Male' | 'Female' | ''
  bool acceptedTerms;

  // Buddy preference fields
  List<String> languagesKnown;
  int preferredAgeMin;
  int preferredAgeMax;
  String preferredGender;
  String buddyBackground;
  List<String> interests;

  // Travel purpose & duration
  String travelPurpose;
  String stayDuration;

  // Passport & verification
  String passportNumber;
  String issuingCountry;
  DateTime? passportExpiryDate;
  bool isPassportVerified;

  // Profile & extra traveller details
  String profileImagePath;
  String homeCity;
  String bio;
  String emergencyContactName;
  String emergencyContactPhone;
  String preferredSeat;
  String mealPreference;
  String membershipTier;
  int rewardPoints;

  TravellerRegistrationData({
    this.fullName = '',
    this.email = '',
    this.password = '',
    this.nationality = '',
    this.dateOfBirth,
    this.phoneNumber = '',
    this.countryCode = '+91',
    this.gender = '',
    this.acceptedTerms = false,
    List<String>? languagesKnown,
    this.preferredAgeMin = 18,
    this.preferredAgeMax = 45,
    this.preferredGender = '',
    this.buddyBackground = '',
    List<String>? interests,
    this.travelPurpose = 'Leisure / Tourism',
    this.stayDuration = 'Customizable',
    this.passportNumber = 'ESP-9844210-A',
    this.issuingCountry = 'India',
    this.passportExpiryDate,
    this.isPassportVerified = true,
    this.profileImagePath = '',
    this.homeCity = 'Visakhapatnam',
    this.bio = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.preferredSeat = 'Window',
    this.mealPreference = 'No Preference',
    this.membershipTier = 'Silver Explorer',
    this.rewardPoints = 1240,
  })  : languagesKnown = languagesKnown ?? [],
        interests = interests ?? [];
}

