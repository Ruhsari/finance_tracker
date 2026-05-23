class RegistrationState {
  final String email;
  final String pin;
  final bool isSubmitting;

  RegistrationState({this.email = '', this.pin = '', this.isSubmitting = false});

  RegistrationState copyWith({ String? email, String? pin, bool? isSubmitting}) {
    return RegistrationState(
      email: email ?? this.email,
      pin: pin ?? this.pin,
      isSubmitting: isSubmitting ?? this.isSubmitting
    );
  }

  bool get isValid => email.contains('@') && pin.length == 4;
}
