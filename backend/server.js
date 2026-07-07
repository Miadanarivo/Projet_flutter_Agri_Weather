require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { body, validationResult } = require('express-validator');
const Database = require('./database');
const EmailService = require('./emailService');

const app = express();
const PORT = process.env.PORT || 3000;
const JWT_SECRET = process.env.JWT_SECRET || 'your_jwt_secret_key_here';

// Middleware
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Initialize services
const db = Database;
const emailService = EmailService;

// Generate random token
const generateToken = () => {
  return Math.random().toString(36).substring(2) + Date.now().toString(36);
};

// Generate 6-digit code
const generateResetCode = () => {
  return Math.floor(100000 + Math.random() * 900000).toString();
};

// Validation middleware
const validateRegistration = [
  body('nom').notEmpty().withMessage('Le nom est requis'),
  body('email').isEmail().withMessage('Email invalide'),
  body('mot_de_passe').isLength({ min: 6 }).withMessage('Le mot de passe doit contenir au moins 6 caractères'),
];

const validateLogin = [
  body('email').isEmail().withMessage('Email invalide'),
  body('mot_de_passe').notEmpty().withMessage('Le mot de passe est requis'),
];

const validateForgotPassword = [
  body('email').isEmail().withMessage('Email invalide'),
];

const validateResetPassword = [
  body('email').isEmail().withMessage('Email invalide'),
  body('code').notEmpty().withMessage('Le code est requis'),
  body('mot_de_passe').isLength({ min: 6 }).withMessage('Le mot de passe doit contenir au moins 6 caractères'),
];

// Routes

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'AgriWeather API is running' });
});

// Register - Creates user and sends verification email
app.post('/api/auth/register', validateRegistration, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ error: errors.array()[0].msg });
    }

    const { nom, email, mot_de_passe } = req.body;

    // Check if user already exists
    const existingUser = await db.findUserByEmail(email);
    if (existingUser) {
      return res.status(400).json({ error: 'Cet email est déjà utilisé' });
    }

    // Create user
    const user = await db.createUser(nom, email, mot_de_passe);

    // Generate verification token
    const verificationToken = generateToken();
    const verificationExpires = new Date();
    verificationExpires.setHours(verificationExpires.getHours() + 24);

    // Save verification token to database
    await new Promise((resolve, reject) => {
      const query = `
        UPDATE users 
        SET email_verification_token = ?, email_verification_expires = ?
        WHERE id = ?
      `;
      db.db.run(query, [verificationToken, verificationExpires.toISOString(), user.id], (err) => {
        if (err) reject(err);
        else resolve();
      });
    });

    // Send verification email
    try {
      await emailService.sendVerificationEmail(email, verificationToken, nom);
      
      res.status(201).json({
        message: 'Inscription réussie ! Un email de vérification a été envoyé à votre adresse email. Veuillez vérifier votre boîte mail pour activer votre compte.',
        userId: user.id,
        email: user.email,
      });
    } catch (emailError) {
      console.error('Email sending failed:', emailError);
      res.status(201).json({
        message: 'Inscription réussie ! Mais l\'email de vérification n\'a pas pu être envoyé. Contactez l\'administrateur.',
        userId: user.id,
        email: user.email,
      });
    }
  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({ error: 'Erreur lors de l\'inscription' });
  }
});

// Verify email
app.get('/api/auth/verify-email', async (req, res) => {
  try {
    const { token } = req.query;

    if (!token) {
      return res.status(400).json({ error: 'Token de vérification manquant' });
    }

    const verified = await db.verifyEmail(token);

    if (verified) {
      res.json({ message: 'Email vérifié avec succès ! Vous pouvez maintenant vous connecter.' });
    } else {
      res.status(400).json({ error: 'Token invalide ou expiré' });
    }
  } catch (error) {
    console.error('Email verification error:', error);
    res.status(500).json({ error: 'Erreur lors de la vérification de l\'email' });
  }
});

// Login
app.post('/api/auth/login', validateLogin, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ error: errors.array()[0].msg });
    }

    const { email, mot_de_passe } = req.body;

    // Validate password
    const user = await db.validatePassword(email, mot_de_passe);

    // Check if email is verified
    if (!user.email_verifie) {
      return res.status(403).json({ 
        error: 'Votre email n\'a pas été vérifié. Veuillez vérifier votre boîte mail et cliquer sur le lien de vérification.',
        emailNotVerified: true 
      });
    }

    // Generate JWT
    const token = jwt.sign(
      { userId: user.id, email: user.email },
      JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.json({
      token,
      user: {
        id: user.id,
        nom: user.nom,
        email: user.email,
      },
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(401).json({ error: error.error || 'Email ou mot de passe incorrect' });
  }
});

// Send verification code for registration
app.post('/api/auth/send-verification-code', validateForgotPassword, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ error: errors.array()[0].msg });
    }

    const { email } = req.body;

    // Check if user already exists
    const existingUser = await db.findUserByEmail(email);
    if (existingUser) {
      return res.status(400).json({ error: 'Cet email est déjà utilisé' });
    }

    // Generate 6-digit code
    const code = generateResetCode();
    const expires = new Date();
    expires.setMinutes(expires.getMinutes() + 15); // Code expires in 15 minutes

    // Save code to database
    await db.setResetCode(email, code, expires.toISOString());

    // Send code via email
    try {
      // Get user name from email (or use a default)
      const userName = email.split('@')[0];
      await emailService.sendVerificationCode(email, code, userName);
      
      res.json({ 
        message: 'Un code de vérification a été envoyé à votre adresse email. Vérifiez votre boîte mail.',
        email: email
      });
    } catch (emailError) {
      console.error('Email sending failed:', emailError);
      res.status(500).json({ error: 'Erreur lors de l\'envoi du code. Veuillez réessayer.' });
    }
  } catch (error) {
    console.error('Send verification code error:', error);
    res.status(500).json({ error: 'Erreur lors de l\'envoi du code de vérification' });
  }
});

// Forgot password - Send reset code
app.post('/api/auth/forgot-password', validateForgotPassword, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ error: errors.array()[0].msg });
    }

    const { email } = req.body;

    // Check if user exists
    const user = await db.findUserByEmail(email);
    if (!user) {
      // Don't reveal if email exists or not for security
      return res.json({ 
        message: 'Si cet email existe dans notre base de données, un code de réinitialisation a été envoyé.' 
      });
    }

    // Generate 6-digit code
    const code = generateResetCode();
    const expires = new Date();
    expires.setMinutes(expires.getMinutes() + 15); // Code expires in 15 minutes

    // Save code to database
    await db.setResetCode(email, code, expires.toISOString());

    // Send code via email
    try {
      await emailService.sendPasswordResetCode(email, code, user.nom);
      
      res.json({ 
        message: 'Un code de vérification a été envoyé à votre adresse email. Vérifiez votre boîte mail.',
        email: email
      });
    } catch (emailError) {
      console.error('Email sending failed:', emailError);
      res.status(500).json({ error: 'Erreur lors de l\'envoi du code. Veuillez réessayer.' });
    }
  } catch (error) {
    console.error('Forgot password error:', error);
    res.status(500).json({ error: 'Erreur lors de la demande de réinitialisation' });
  }
});

// Complete registration with verification code
app.post('/api/auth/complete-registration', async (req, res) => {
  try {
    const { email, code, nom, mot_de_passe } = req.body;

    // Validation
    if (!email || !code || !nom || !mot_de_passe) {
      return res.status(400).json({ 
        error: 'Tous les champs sont requis (email, code, nom, mot_de_passe)' 
      });
    }

    if (mot_de_passe.length < 6) {
      return res.status(400).json({ 
        error: 'Le mot de passe doit contenir au moins 6 caractères' 
      });
    }

    // Check if user already exists
    const existingUser = await db.findUserByEmail(email);
    if (existingUser) {
      return res.status(400).json({ error: 'Cet email est déjà utilisé' });
    }

    // Verify the code (check in reset_codes table)
    const resetCode = await db.verifyResetCode(email, code);

    if (!resetCode) {
      return res.status(400).json({ error: 'Code invalide ou expiré' });
    }

    // Mark code as used
    await db.markCodeAsUsed(resetCode.id);

    // Create user with verified email
    const hashedPassword = bcrypt.hashSync(mot_de_passe, 10);
    const user = await new Promise((resolve, reject) => {
      const query = `
        INSERT INTO users (nom, email, mot_de_passe, email_verifie)
        VALUES (?, ?, ?, 1)
      `;
      db.db.run(query, [nom, email, hashedPassword], function(err) {
        if (err) reject({ error: err.message });
        else resolve({ id: this.lastID, email, nom });
      });
    });

    res.status(201).json({
      message: 'Inscription réussie ! Votre compte a été créé avec succès.',
      userId: user.id,
      email: user.email,
    });
  } catch (error) {
    console.error('Complete registration error:', error);
    res.status(500).json({ error: 'Erreur lors de la création du compte' });
  }
});

// Reset password with code
app.post('/api/auth/reset-password', validateResetPassword, async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ error: errors.array()[0].msg });
    }

    const { email, code, mot_de_passe } = req.body;

    // Verify code
    const resetCode = await db.verifyResetCode(email, code);

    if (!resetCode) {
      return res.status(400).json({ error: 'Code invalide ou expiré' });
    }

    // Mark code as used
    await db.markCodeAsUsed(resetCode.id);

    // Update password AND verify email automatically
    await db.updatePassword(email, mot_de_passe);
    
    // Also mark email as verified since they proved they own it
    await new Promise((resolve, reject) => {
      const query = 'UPDATE users SET email_verifie = 1 WHERE email = ?';
      db.db.run(query, [email], function(err) {
        if (err) reject(err);
        else resolve();
      });
    });

    res.json({ message: 'Mot de passe modifié avec succès ! Vous pouvez maintenant vous connecter.' });
  } catch (error) {
    console.error('Reset password error:', error);
    res.status(500).json({ error: 'Erreur lors de la réinitialisation du mot de passe' });
  }
});

// Get all users (admin only)
app.get('/api/admin/users', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    
    if (!token) {
      return res.status(401).json({ error: 'Token manquant' });
    }

    const decoded = jwt.verify(token, JWT_SECRET);
    
    // Check if user is admin (you can add admin role check here)
    // For now, we'll allow any authenticated user to see users list
    // In production, add admin role verification

    const users = await new Promise((resolve, reject) => {
      const query = `
        SELECT id, nom, email, email_verifie, created_at 
        FROM users 
        ORDER BY created_at DESC
      `;
      db.db.all(query, (err, rows) => {
        if (err) reject(err);
        else resolve(rows);
      });
    });

    res.json({ users });
  } catch (error) {
    res.status(401).json({ error: 'Token invalide' });
  }
});

// Admin statistics
app.get('/api/admin/stats', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    if (!token) {
      return res.status(401).json({ error: 'Token manquant' });
    }

    jwt.verify(token, JWT_SECRET);

    const totalUsers = await new Promise((resolve, reject) => {
      const query = 'SELECT COUNT(*) as count FROM users';
      db.db.get(query, (err, row) => {
        if (err) reject(err);
        else resolve(row.count ?? 0);
      });
    });

    const pendingRequests = await new Promise((resolve, reject) => {
      const query = 'SELECT COUNT(*) as count FROM users WHERE email_verifie = 0';
      db.db.get(query, (err, row) => {
        if (err) reject(err);
        else resolve(row.count ?? 0);
      });
    });

    const totalAdmins = await new Promise((resolve, reject) => {
      const query = "SELECT COUNT(*) as count FROM users WHERE role IN ('admin', 'super_admin', 'moderator')";
      db.db.get(query, (err, row) => {
        if (err) reject(err);
        else resolve(row.count ?? 0);
      });
    });

    res.json({
      totalUsers,
      totalAdmins,
      pendingRequests,
      totalParcels: 0,
      totalAlerts: 0,
      activeAlerts: 0,
      totalAdvices: 0,
      notificationsSent: 0,
      usersByMonth: {},
      alertsByType: {},
      parcelsByCrop: {},
      generatedAt: new Date().toISOString(),
    });
  } catch (error) {
    res.status(401).json({ error: 'Token invalide' });
  }
});

// Parcels routes

// Create parcel
app.post('/api/parcels', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    if (!token) return res.status(401).json({ error: 'Token manquant' });

    const decoded = jwt.verify(token, JWT_SECRET);
    const user = await db.findUserByEmail(decoded.email);
    if (!user) return res.status(404).json({ error: 'Utilisateur non trouvé' });

    const {
      name,
      area,
      cropType,
      location,
      soilType,
      plantingDate,
      expectedHarvestDate,
      notes,
      status,
      latitude,
      longitude,
    } = req.body;

    const parcel = await db.createParcel({
      name,
      area,
      cropType,
      location,
      soilType,
      plantingDate,
      expectedHarvestDate,
      notes,
      status,
      latitude,
      longitude,
    });

    res.status(201).json({ parcel });
  } catch (error) {
    console.error('Create parcel error:', error);
    res.status(500).json({ error: 'Erreur lors de la création de la parcelle' });
  }
});

// Get all parcels for current user
app.get('/api/parcels', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    if (!token) return res.status(401).json({ error: 'Token manquant' });

    const decoded = jwt.verify(token, JWT_SECRET);
    const user = await db.findUserByEmail(decoded.email);
    if (!user) return res.status(404).json({ error: 'Utilisateur non trouvé' });

    const parcels = await db.getAllParcels();
    res.json({ parcels });
  } catch (error) {
    console.error('Get parcels error:', error);
    res.status(500).json({ error: 'Erreur lors de la récupération des parcelles' });
  }
});

// Update parcel
app.put('/api/parcels/:id', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    if (!token) return res.status(401).json({ error: 'Token manquant' });

    const decoded = jwt.verify(token, JWT_SECRET);
    const user = await db.findUserByEmail(decoded.email);
    if (!user) return res.status(404).json({ error: 'Utilisateur non trouvé' });

    const { id } = req.params;
    const parcelData = req.body;

    // Verify parcel exists
    const existing = await db.getParcelById(parseInt(id));
    if (!existing) return res.status(404).json({ error: 'Parcelle non trouvée' });

    const updated = await db.updateParcel(parseInt(id), parcelData);
    res.json({ parcel: updated });
  } catch (error) {
    console.error('Update parcel error:', error);
    res.status(500).json({ error: 'Erreur lors de la mise à jour de la parcelle' });
  }
});

// Delete parcel
app.delete('/api/parcels/:id', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    if (!token) return res.status(401).json({ error: 'Token manquant' });

    const decoded = jwt.verify(token, JWT_SECRET);
    const user = await db.findUserByEmail(decoded.email);
    if (!user) return res.status(404).json({ error: 'Utilisateur non trouvé' });

    const { id } = req.params;

    const existing = await db.getParcelById(parseInt(id));
    if (!existing) return res.status(404).json({ error: 'Parcelle non trouvée' });

    const deleted = await db.deleteParcel(parseInt(id));
    res.json({ success: deleted });
  } catch (error) {
    console.error('Delete parcel error:', error);
    res.status(500).json({ error: 'Erreur lors de la suppression de la parcelle' });
  }
});

// Get user profile (protected route example)
app.get('/api/user/profile', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    
    if (!token) {
      return res.status(401).json({ error: 'Token manquant' });
    }

    const decoded = jwt.verify(token, JWT_SECRET);
    const user = await db.findUserByEmail(decoded.email);

    if (!user) {
      return res.status(404).json({ error: 'Utilisateur non trouvé' });
    }
    
    let cultures = [];
    try {
      if (user.cultures) {
        cultures = JSON.parse(user.cultures);
      }
    } catch (e) {}

    res.json({
      id: user.id,
      nom: user.nom,
      email: user.email,
      emailVerifie: user.email_verifie,
      phone: user.phone || '',
      region: user.region || '',
      cultures: cultures,
      notificationsEnabled: user.notifications_enabled == 1,
      profileImage: user.profile_image || ''
    });
  } catch (error) {
    res.status(401).json({ error: 'Token invalide' });
  }
});

// Update user profile
app.put('/api/user/profile', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    if (!token) {
      return res.status(401).json({ error: 'Token manquant' });
    }

    const decoded = jwt.verify(token, JWT_SECRET);
    const user = await db.findUserByEmail(decoded.email);

    if (!user) {
      return res.status(404).json({ error: 'Utilisateur non trouvé' });
    }

    const { nom, phone, region, cultures, notificationsEnabled, profileImage } = req.body;
    
    await db.updateProfile(user.id, {
      nom: nom || user.nom,
      phone: phone !== undefined ? phone : user.phone,
      region: region !== undefined ? region : user.region,
      cultures: cultures !== undefined ? cultures : user.cultures,
      notificationsEnabled: notificationsEnabled !== undefined ? notificationsEnabled : (user.notifications_enabled == 1),
      profileImage: profileImage !== undefined ? profileImage : user.profile_image
    });

    res.json({ message: 'Profil mis à jour avec succès' });
  } catch (error) {
    if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({ error: 'Token invalide' });
    }
    console.error('Update profile error:', error);
    res.status(500).json({ error: 'Erreur serveur' });
  }
});

// Start server
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
  console.log(`API URL: http://localhost:${PORT}/api`);
  
  // Verify email service connection
  emailService.verifyConnection().then((isReady) => {
    if (isReady) {
      console.log('✓ Email service connected successfully');
    } else {
      console.warn('⚠ Email service not connected. Check your email configuration.');
    }
  });
});

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\nShutting down server...');
  db.close();
  process.exit(0);
});