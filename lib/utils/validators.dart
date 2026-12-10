String? checkRequired(String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required';
  return null;
}

String? checkEmail(String? value) {
  final email = (value ?? '').trim();
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email';
  }
  return null;
}

String? checkMobile(String? value) {
  if (!RegExp(r'^[6-9]\d{9}$').hasMatch((value ?? '').trim())) {
    return 'Enter a valid 10-digit mobile number';
  }
  return null;
}

String? checkPassword(String? value) {
  if ((value ?? '').length < 6) return 'Password needs at least 6 characters';
  return null;
}

String? checkPincode(String? value) {
  if (!RegExp(r'^[1-9]\d{5}$').hasMatch((value ?? '').trim())) {
    return 'Enter a valid 6-digit pincode';
  }
  return null;
}
