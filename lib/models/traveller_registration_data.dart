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
    this.travelPurpose = '',
    this.stayDuration = '',
    this.passportNumber = '',
    this.issuingCountry = '',
    this.passportExpiryDate,
    this.isPassportVerified = false,
    this.profileImagePath = '',
    this.homeCity = '',
    this.bio = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.preferredSeat = '',
    this.mealPreference = '',
    this.membershipTier = '',
    this.rewardPoints = 0,
  })  : languagesKnown = languagesKnown ?? [],
        interests = interests ?? [];
}

