# 🔑 iPasscoder: The Ultimate iOS Security Vault

iPasscoder is a powerful, modern, and privacy-focused iOS application built with **SwiftUI**, designed to secure your entire digital life. It combines a state-of-the-art password generator, a biometrically locked vault, a seamless Two-Factor Authentication (2FA) tool, and a proactive security auditing system.

---

## ✨ Features at a Glance

| Feature Category | Icon | Feature | Description |
| :--- | :---: | :--- | :--- |
| **FREE** | 🔐 | **Secure Vault** | Biometric protection (Face ID/Touch ID) for all saved credentials. |
| **FREE** | 💪 | **Strong Passcodes** | Generate unbreakable, customizable passcodes instantly. |
| **PREMIUM** | 🛡️ | **Security Audit** | Proactively checks your vault for weak, reused, or leaked passcodes. |
| **PREMIUM** | 📱 | **2FA Authenticator** | Scan QR codes to manage all your TOTP accounts securely. |
| **PREMIUM** | ☁️ | **Encrypted Backup** | Securely export and import your entire vault using AES-GCM encryption. |

---

## 🔒 Comprehensive Security & Vault Management

iPasscoder uses a **multi-layered security approach**, ensuring your sensitive data remains protected exclusively on your device.

* **Biometric Locking:** The entire vault is protected by Face ID or Touch ID authentication, ensuring only you can access your saved secrets.
* **Keychain Storage:** Passwords and 2FA secrets are persistently stored using **Apple's secure Keychain services** for maximum security.
* **Password Generator:** Create highly complex, customizable passwords with options for length (up to 32 characters), symbols, and uppercase letters, guaranteeing minimum requirements are met.
* **Smart Icon Matching:** Saved entries display intuitive icons (e.g., Apple, Google, GitHub, PayPal) for quick identification.
* **Vault Tools:** Easily locate credentials with fast search and flexible sorting options (Favorites, A-Z, Z-A, Recently Added).

## 🛡️ Proactive Security Audit (Premium)

Stay ahead of threats with iPasscoder's **Security Audit Tab**:

* **Vault Security Score:** Receive a percentile score reflecting the overall health of your vault.
* **Leaked Passcode Detection:** Securely checks your passcodes against known compromised databases using the Have I Been Pwned API (via SHA-1) without ever transmitting your full password.
* **Vulnerability Checks:** Automatically flags entries for critical risks: **Weak**, **Reused**, and **Old Passcodes** (unmodified for over one year).

## 🔐 Built-in Two-Factor Authenticator (Premium)

Integrate your time-based one-time passwords (TOTP) directly into your vault:

* **Quick Setup:** Easily add new 2FA accounts by scanning a QR code (`otpauth://` URLs) with the built-in camera scanner.
* **Full Algorithm Support:** Supports standard hashing algorithms, including **SHA1, SHA256, and SHA512**.
* **Live Codes:** Displays a rotating 30-second passcode with a visual countdown timer for seamless login.

## ☁️ Secure Data Management (Premium)

* **Encrypted Export/Import:** Create secure, encrypted backup files of your entire vault, secured with a passphrase using **AES-GCM encryption** and **HKDF key derivation**, ensuring no one can access it without your secret key.

---

## 🛠️ Technical Stack

| Category | Details |
| :--- | :--- |
| **Language** | Swift |
| **UI Framework** | SwiftUI |
| **Platform** | iOS (Deployment Target: 17.6 minimum) |
| **Security** | CryptoKit, LocalAuthentication, Apple Keychain Services. |
| **Version** | 3.0.1 |
| **Developer** | Youssef Keram |

---

## 🤝 Contribution
For any issues, feature requests, or contributions, please feel free to contact the developer or open an issue on the repository.

---

## 🖼️ App Icon Preview
The minimalist design reflects the app's focus on essential security.

---

## 💰 Premium Subscription Model
The app follows a modern subscription model for premium features, providing clear value options.

---

## 🚀 Setup & Installation

This project is configured for Xcode, targeting iOS devices.


```bash
# Clone the Repository:
git clone [Your-Repo-URL]
cd youssefkairum/ipasscoder-ios/iPasscoder-iOS

# Open in Xcode:
open iPasscoder.xcodeproj

# Configure Signing:
# Go to the iPasscoder target settings > Signing & Capabilities tab. 
# Change the Bundle Identifier (youssefkairum.iPasscoder) and select a valid Development Team.

# Run:
# Select the iPasscoder scheme and build the project on a simulator or device.



