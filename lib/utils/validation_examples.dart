import 'package:flutter/material.dart';
import 'validators.dart';

/// Exemples d'utilisation des validators dans les formulaires
class ValidationExamples {
  /// Exemple 1: Formulaire d'inscription avec validation complète
  static Widget buildRegistrationForm() {
    return Form(
      child: Column(
        children: [
          // Nom complet avec validation
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Nom complet',
              hintText: 'Jean Dupont',
            ),
            validator: Validators.validateFullName,
          ),

          // Email avec validation
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'exemple@email.com',
            ),
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
          ),

          // Mot de passe avec validation
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Mot de passe',
              hintText: 'Minimum 6 caractères',
            ),
            obscureText: true,
            validator: (value) =>
                Validators.validatePassword(value, minLength: 8),
          ),

          // Confirmation mot de passe
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Confirmer le mot de passe',
            ),
            obscureText: true,
            validator: (value) =>
                Validators.validateConfirmPassword(value, 'password123'),
          ),
        ],
      ),
    );
  }

  /// Exemple 2: Formulaire de parcelle avec validation
  static Widget buildParcelForm() {
    return Form(
      child: Column(
        children: [
          // Nom de parcelle
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Nom de la parcelle',
              hintText: 'Ex: Parcelle Nord',
            ),
            validator: Validators.validateParcelName,
          ),

          // Superficie avec validation de nombre
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Superficie (ha)',
              hintText: 'Ex: 12.5',
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            validator: Validators.validateArea,
          ),

          // Type de culture
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Type de culture',
              hintText: 'Ex: Blé',
            ),
            validator: Validators.validateCropType,
          ),

          // Localisation
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Localisation',
              hintText: 'Ex: Section A - Nord',
            ),
            validator: Validators.validateLocation,
          ),
        ],
      ),
    );
  }

  /// Exemple 3: Formulaire de conseil avec validation
  static Widget buildAdviceForm() {
    return Form(
      child: Column(
        children: [
          // Titre du conseil
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Titre',
              hintText: 'Ex: Prévention du mildiou',
            ),
            validator: Validators.validateTitle,
          ),

          // Message du conseil
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Message',
              hintText: 'Décrivez le conseil...',
            ),
            maxLines: 4,
            validator: Validators.validateMessage,
          ),
        ],
      ),
    );
  }

  /// Exemple 4: Validation personnalisée avec champ requis
  static Widget buildCustomValidationForm() {
    return Form(
      child: Column(
        children: [
          // Champ requis avec nom personnalisé
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Téléphone',
              hintText: 'Ex: +33 6 12 34 56 78',
            ),
            keyboardType: TextInputType.phone,
            validator: Validators.validatePhone,
          ),

          // Champ avec validation de longueur
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Code postal',
              hintText: 'Ex: 75001',
            ),
            validator: (value) => Validators.validateMinLength(
              value,
              5,
              fieldName: 'Code postal',
            ),
          ),

          // Champ avec validation de plage
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Quantité',
              hintText: 'Ex: 50',
            ),
            keyboardType: TextInputType.number,
            validator: (value) => Validators.validateNumberRange(
              value,
              1,
              1000,
              fieldName: 'Quantité',
            ),
          ),
        ],
      ),
    );
  }

  /// Exemple 5: Validation conditionnelle
  static Widget buildConditionalValidationForm() {
    return Form(
      child: Column(
        children: [
          // URL optionnelle mais valide si fournie
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Site web (optionnel)',
              hintText: 'https://exemple.com',
            ),
            keyboardType: TextInputType.url,
            validator: Validators.validateUrl,
          ),

          // Champ optionnel avec validation alpha-numérique
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Code promo (optionnel)',
              hintText: 'Ex: PROMO2024',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return null; // Optionnel
              return Validators.validateAlphaNumeric(
                value,
                allowSpaces: false,
                fieldName: 'Code promo',
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Guide d'utilisation des validators
class ValidationGuide {
  static const Map<String, String> usageExamples = {
    'validateEmail': 'Validates email format (ex: user@example.com)',
    'validatePassword': 'Validates password with minimum length (default: 6)',
    'validateConfirmPassword': 'Validates password confirmation matches',
    'validateFullName': 'Validates full name (first + last name, 2-50 chars)',
    'validateRequired': 'Generic required field validation',
    'validateMinLength': 'Validates minimum string length',
    'validateMaxLength': 'Validates maximum string length',
    'validatePositiveNumber': 'Validates positive decimal number',
    'validateNumberRange': 'Validates number within a range',
    'validateVerificationCode': 'Validates 6-digit verification code',
    'validateTitle': 'Validates title (3-100 chars)',
    'validateMessage': 'Validates message (10-1000 chars)',
    'validateParcelName': 'Validates parcel name (2-50 chars)',
    'validateCropType': 'Validates crop type (min 2 chars)',
    'validateLocation': 'Validates location (min 3 chars)',
    'validateArea': 'Validates area in hectares (0-10000)',
    'validatePhone': 'Validates phone number (optional)',
    'validateUrl': 'Validates URL format (optional)',
    'validateFutureDate': 'Validates date is not in the past',
    'validateAlphaNumeric': 'Validates alphanumeric input',
  };

  static void printUsageGuide() {
    print('=== GUIDE D\'UTILISATION DES VALIDATORS ===\n');
    usageExamples.forEach((validator, description) {
      print('$validator:');
      print('  $description\n');
    });
  }
}
