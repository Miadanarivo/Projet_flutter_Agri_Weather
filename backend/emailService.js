const nodemailer = require('nodemailer');
require('dotenv').config();

class EmailService {
  constructor() {
    this.transporter = null;
    this.init();
  }

  init() {
    // Gmail configuration avec fallback SMTP
    try {
      this.transporter = nodemailer.createTransport({
        service: 'gmail',
        auth: {
          user: process.env.EMAIL_USER,
          pass: process.env.EMAIL_PASS,
        },
        tls: {
          rejectUnauthorized: false,
        },
      });
      console.log('Email service initialized with Gmail');
    } catch (error) {
      console.error('Failed to initialize Gmail service, trying generic SMTP:', error.message);
      // Fallback configuration
      this.transporter = nodemailer.createTransport({
        host: process.env.SMTP_HOST || 'smtp.gmail.com',
        port: process.env.SMTP_PORT || 587,
        secure: false,
        auth: {
          user: process.env.EMAIL_USER,
          pass: process.env.EMAIL_PASS,
        },
        tls: {
          rejectUnauthorized: false,
        },
      });
    }
  }

  async sendVerificationEmail(email, token, userName) {
    const verificationUrl = `${process.env.FRONTEND_URL}/verify-email?token=${token}`;

    const mailOptions = {
      from: `"AgriWeather" <${process.env.EMAIL_USER}>`,
      to: email,
      subject: 'Vérifiez votre adresse email - AgriWeather',
      html: `
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="UTF-8">
          <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
            .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }
            .button { display: inline-block; background: #667eea; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; margin: 20px 0; }
            .footer { text-align: center; margin-top: 20px; font-size: 12px; color: #777; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <h1>AgriWeather</h1>
              <p>Bienvenue dans votre application de gestion agricole</p>
            </div>
            <div class="content">
              <h2>Bonjour ${userName} !</h2>
              <p>Merci de vous être inscrit sur AgriWeather. Pour activer votre compte, veuillez vérifier votre adresse email en cliquant sur le bouton ci-dessous :</p>
              
              <div style="text-align: center;">
                <a href="${verificationUrl}" class="button">Vérifier mon email</a>
              </div>
              
              <p>Si le bouton ne fonctionne pas, copiez et collez ce lien dans votre navigateur :</p>
              <p style="word-break: break-all; color: #667eea;">${verificationUrl}</p>
              
              <p><strong>Ce lien expirera dans 24 heures.</strong></p>
              
              <p>Si vous n'avez pas créé de compte sur AgriWeather, vous pouvez ignorer cet email.</p>
            </div>
            <div class="footer">
              <p>© 2024 AgriWeather. Tous droits réservés.</p>
            </div>
          </div>
        </body>
        </html>
      `,
    };

    try {
      await this.transporter.sendMail(mailOptions);
      console.log(`Verification email sent to ${email}`);
      return true;
    } catch (error) {
      console.error('Error sending verification email:', error);
      throw new Error('Erreur lors de l\'envoi de l\'email de vérification');
    }
  }

  async sendVerificationCode(email, code, userName) {
    const mailOptions = {
      from: `"AgriWeather" <${process.env.EMAIL_USER}>`,
      to: email,
      subject: 'Code de vérification - AgriWeather',
      html: `
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="UTF-8">
          <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
            .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }
            .code-box { background: white; border: 2px dashed #667eea; padding: 20px; text-align: center; margin: 20px 0; border-radius: 5px; }
            .code { font-size: 32px; font-weight: bold; color: #667eea; letter-spacing: 5px; }
            .footer { text-align: center; margin-top: 20px; font-size: 12px; color: #777; }
            .warning { background: #fff3cd; border-left: 4px solid #ffc107; padding: 10px; margin: 15px 0; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <h1>AgriWeather</h1>
              <p>Vérification de votre adresse email</p>
            </div>
            <div class="content">
              <h2>Bonjour ${userName} !</h2>
              <p>Vous avez demandé la création d'un compte sur AgriWeather. Voici votre code de vérification :</p>
              
              <div class="code-box">
                <div class="code">${code}</div>
              </div>
              
              <div class="warning">
                <strong>⚠️ Important :</strong>
                <ul>
                  <li>Ce code expirera dans <strong>15 minutes</strong></li>
                  <li>Ne partagez ce code avec personne</li>
                  <li>Si vous n'avez pas demandé cette inscription, ignorez cet email</li>
                </ul>
              </div>
              
              <p>Utilisez ce code dans l'application pour finaliser votre inscription.</p>
            </div>
            <div class="footer">
              <p>© 2024 AgriWeather. Tous droits réservés.</p>
              <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
            </div>
          </div>
        </body>
        </html>
      `,
    };

    try {
      await this.transporter.sendMail(mailOptions);
      console.log(`Verification code sent to ${email}`);
      return true;
    } catch (error) {
      console.error('Error sending verification code email:', error);
      throw new Error('Erreur lors de l\'envoi du code de vérification');
    }
  }

  async sendPasswordResetCode(email, code, userName) {
    const mailOptions = {
      from: `"AgriWeather" <${process.env.EMAIL_USER}>`,
      to: email,
      subject: 'Code de réinitialisation de mot de passe - AgriWeather',
      html: `
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="UTF-8">
          <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
            .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }
            .code-box { background: white; border: 2px dashed #667eea; padding: 20px; text-align: center; margin: 20px 0; border-radius: 5px; }
            .code { font-size: 32px; font-weight: bold; color: #667eea; letter-spacing: 5px; }
            .footer { text-align: center; margin-top: 20px; font-size: 12px; color: #777; }
            .warning { background: #fff3cd; border-left: 4px solid #ffc107; padding: 10px; margin: 15px 0; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <h1>AgriWeather</h1>
              <p>Réinitialisation de mot de passe</p>
            </div>
            <div class="content">
              <h2>Bonjour ${userName} !</h2>
              <p>Vous avez demandé la réinitialisation de votre mot de passe. Voici votre code de vérification :</p>
              
              <div class="code-box">
                <div class="code">${code}</div>
              </div>
              
              <div class="warning">
                <strong>⚠️ Important :</strong>
                <ul>
                  <li>Ce code expirera dans <strong>15 minutes</strong></li>
                  <li>Ne partagez ce code avec personne</li>
                  <li>Si vous n'avez pas demandé cette réinitialisation, ignorez cet email</li>
                </ul>
              </div>
              
              <p>Utilisez ce code dans l'application pour créer un nouveau mot de passe.</p>
            </div>
            <div class="footer">
              <p>© 2024 AgriWeather. Tous droits réservés.</p>
              <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
            </div>
          </div>
        </body>
        </html>
      `,
    };

    try {
      await this.transporter.sendMail(mailOptions);
      console.log(`Password reset code sent to ${email}`);
      return true;
    } catch (error) {
      console.error('Error sending password reset email:', error);
      throw new Error('Erreur lors de l\'envoi du code de réinitialisation');
    }
  }

  async verifyConnection() {
    try {
      await this.transporter.verify();
      console.log('Email service is ready');
      return true;
    } catch (error) {
      console.error('Email service error:', error);
      return false;
    }
  }
}

module.exports = new EmailService();