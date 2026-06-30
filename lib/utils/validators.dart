class Validators {
  // Validation email avec regex plus strict
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir votre email';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Email invalide (ex: exemple@email.com)';
    }
    return null;
  }

  // Validation email Gmail uniquement
  static String? validateGmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir votre email';
    }

    final email = value.trim().toLowerCase();

    // Vérifier le format email
    final emailRegex = RegExp(r'^[\w-\.]+@gmail\.com$');
    if (!emailRegex.hasMatch(email)) {
      return 'Seules les adresses Gmail sont autorisées (@gmail.com)';
    }

    // Vérifier que ce n'est pas un email générique
    final genericEmails = [
      'test@gmail.com',
      'example@gmail.com',
      'demo@gmail.com',
      'admin@gmail.com',
    ];

    if (genericEmails.contains(email)) {
      return 'Cette adresse email n\'est pas autorisée';
    }

    return null;
  }

  // Validation email avec vérification de domaine autorisé
  static String? validateEmailWithDomain(
    String? value, {
    List<String>? allowedDomains,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir votre email';
    }

    final email = value.trim().toLowerCase();

    // Vérifier le format email général
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Email invalide (ex: exemple@email.com)';
    }

    // Si des domaines sont spécifiés, vérifier le domaine
    if (allowedDomains != null && allowedDomains.isNotEmpty) {
      final domain = email.split('@').last;
      if (!allowedDomains.contains(domain)) {
        return 'Domaine non autorisé. Utilisez: ${allowedDomains.join(", ")}';
      }
    }

    return null;
  }

  // Validation mot de passe
  static String? validatePassword(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) {
      return 'Veuillez saisir un mot de passe';
    }
    if (value.length < minLength) {
      return 'Minimum $minLength caractères';
    }
    return null;
  }

  // Validation confirmation mot de passe
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Veuillez confirmer le mot de passe';
    }
    if (value != password) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }

  // Validation nom complet
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir votre nom';
    }
    if (value.trim().length < 2) {
      return 'Nom trop court (minimum 2 caractères)';
    }
    if (value.trim().length > 50) {
      return 'Nom trop long (maximum 50 caractères)';
    }
    // Vérifier que le nom contient au moins un espace (prénom + nom)
    if (!value.trim().contains(' ')) {
      return 'Veuillez saisir votre nom complet (prénom et nom)';
    }
    return null;
  }

  // Validation champ requis générique
  static String? validateRequired(
    String? value, {
    String fieldName = 'Ce champ',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    return null;
  }

  // Validation avec longueur minimum
  static String? validateMinLength(
    String? value,
    int minLength, {
    String fieldName = 'Ce champ',
  }) {
    if (value == null || value.isEmpty) {
      return '$fieldName est requis';
    }
    if (value.length < minLength) {
      return '$fieldName doit contenir au moins $minLength caractères';
    }
    return null;
  }

  // Validation avec longueur maximum
  static String? validateMaxLength(
    String? value,
    int maxLength, {
    String fieldName = 'Ce champ',
  }) {
    if (value != null && value.length > maxLength) {
      return '$fieldName ne doit pas dépasser $maxLength caractères';
    }
    return null;
  }

  // Validation nombre positif
  static String? validatePositiveNumber(
    String? value, {
    String fieldName = 'Ce champ',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    final number = double.tryParse(value.trim());
    if (number == null) {
      return '$fieldName doit être un nombre valide';
    }
    if (number <= 0) {
      return '$fieldName doit être supérieur à 0';
    }
    return null;
  }

  // Validation nombre avec plage
  static String? validateNumberRange(
    String? value,
    double min,
    double max, {
    String fieldName = 'Ce champ',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    final number = double.tryParse(value.trim());
    if (number == null) {
      return '$fieldName doit être un nombre valide';
    }
    if (number < min || number > max) {
      return '$fieldName doit être entre $min et $max';
    }
    return null;
  }

  // Validation code de vérification (6 chiffres)
  static String? validateVerificationCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir le code';
    }
    if (value.trim().length != 6) {
      return 'Le code doit contenir 6 chiffres';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'Le code doit contenir uniquement des chiffres';
    }
    return null;
  }

  // Validation titre (conseil/notification)
  static String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le titre est requis';
    }
    if (value.trim().length < 3) {
      return 'Le titre doit contenir au moins 3 caractères';
    }
    if (value.trim().length > 100) {
      return 'Le titre ne doit pas dépasser 100 caractères';
    }
    return null;
  }

  // Validation message (conseil/notification)
  static String? validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le message est requis';
    }
    if (value.trim().length < 10) {
      return 'Le message doit contenir au moins 10 caractères';
    }
    if (value.trim().length > 1000) {
      return 'Le message ne doit pas dépasser 1000 caractères';
    }
    return null;
  }

  // Validation nom de parcelle
  static String? validateParcelName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir un nom';
    }
    if (value.trim().length < 2) {
      return 'Nom trop court (minimum 2 caractères)';
    }
    if (value.trim().length > 50) {
      return 'Nom trop long (maximum 50 caractères)';
    }
    return null;
  }

  // Validation type de culture
  static String? validateCropType(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le type de culture est requis';
    }
    if (value.trim().length < 2) {
      return 'Type de culture trop court';
    }
    return null;
  }

  // Validation localisation
  static String? validateLocation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir une localisation';
    }
    if (value.trim().length < 3) {
      return 'Localisation trop courte';
    }
    return null;
  }

  // Validation superficie (hectares)
  static String? validateArea(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La superficie est requise';
    }
    final area = double.tryParse(value.trim());
    if (area == null) {
      return 'Superficie invalide';
    }
    if (area <= 0) {
      return 'La superficie doit être supérieure à 0';
    }
    if (area > 10000) {
      return 'La superficie ne peut pas dépasser 10 000 ha';
    }
    return null;
  }

  // Validation téléphone (optionnel mais format valide si fourni)
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optionnel
    }
    final phoneRegex = RegExp(r'^[\d\s\+\-\(\)]{8,20}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Numéro de téléphone invalide';
    }
    return null;
  }

  // Validation URL (optionnel mais format valide si fourni)
  static String? validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optionnel
    }
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );
    if (!urlRegex.hasMatch(value.trim())) {
      return 'URL invalide';
    }
    return null;
  }

  // Validation date (pas dans le passé)
  static String? validateFutureDate(
    DateTime? date, {
    String fieldName = 'La date',
  }) {
    if (date == null) {
      return '$fieldName est requise';
    }
    if (date.isBefore(DateTime.now())) {
      return '$fieldName ne peut pas être dans le passé';
    }
    return null;
  }

  // Validation texte avec caractères autorisés seulement
  static String? validateAlphaNumeric(
    String? value, {
    bool allowSpaces = true,
    bool allowAccents = true,
    String fieldName = 'Ce champ',
  }) {
    if (value == null || value.isEmpty) {
      return '$fieldName est requis';
    }
    String pattern = allowAccents ? r'^[a-zA-ZÀ-ÿ0-9' : r'^[a-zA-Z0-9';
    if (allowSpaces) pattern += r'\s';
    pattern += r']+$';

    if (!RegExp(pattern).hasMatch(value)) {
      return '$fieldName ne peut contenir que des lettres et des chiffres';
    }
    return null;
  }
}
