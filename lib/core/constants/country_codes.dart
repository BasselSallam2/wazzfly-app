/// ISO 3166-1 alpha-2 codes for registration `country` (matches Postman).
class CountryOption {
  const CountryOption({required this.code, required this.name});
  final String code;
  final String name;
}

/// Curated list for signup; extend as needed.
const List<CountryOption> kSignupCountries = [
  CountryOption(code: 'EG', name: 'Egypt'),
  CountryOption(code: 'SA', name: 'Saudi Arabia'),
  CountryOption(code: 'AE', name: 'United Arab Emirates'),
  CountryOption(code: 'KW', name: 'Kuwait'),
  CountryOption(code: 'QA', name: 'Qatar'),
  CountryOption(code: 'BH', name: 'Bahrain'),
  CountryOption(code: 'OM', name: 'Oman'),
  CountryOption(code: 'JO', name: 'Jordan'),
  CountryOption(code: 'LB', name: 'Lebanon'),
  CountryOption(code: 'IQ', name: 'Iraq'),
  CountryOption(code: 'PS', name: 'Palestine'),
  CountryOption(code: 'LY', name: 'Libya'),
  CountryOption(code: 'TN', name: 'Tunisia'),
  CountryOption(code: 'DZ', name: 'Algeria'),
  CountryOption(code: 'MA', name: 'Morocco'),
  CountryOption(code: 'SD', name: 'Sudan'),
  CountryOption(code: 'US', name: 'United States'),
  CountryOption(code: 'GB', name: 'United Kingdom'),
  CountryOption(code: 'DE', name: 'Germany'),
  CountryOption(code: 'FR', name: 'France'),
  CountryOption(code: 'IN', name: 'India'),
  CountryOption(code: 'PK', name: 'Pakistan'),
  CountryOption(code: 'TR', name: 'Turkey'),
];

const String kDefaultCountryCode = 'EG';
