# 🔐 iPasscoder - Secure Password Manager & Authenticator

![Platform](https://img.shields.io/badge/Platform-iOS_17.0+-blue.svg)
![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)
![UI](https://img.shields.io/badge/UI-SwiftUI-purple.svg)
![Security](https://img.shields.io/badge/Security-CryptoKit%20%7C%20Keychain-green.svg)

**iPasscoder** is a state-of-the-art, privacy-focused iOS application designed to secure your digital identity. It combines a military-grade password vault, a robust 2FA authenticator, and proactive security auditing into a single, intuitive interface built entirely with **SwiftUI**.

---

## ✨ Key Features

### 🛡️ Secure Vault
* **Biometric Locking:** Protects your data using Face ID or Touch ID (`LocalAuthentication`).
* **Keychain Storage:** All credentials are encrypted and stored securely in the iOS Keychain; data never leaves your device in plain text.
* **Organization:** Search, sort by favorites/recent/alphabetical, and categorize your credentials.
* **Smart Logos:** Automatically detects and displays icons for popular services (Google, Amazon, etc.).

### 🔑 Advanced Password Generator
* **Customizable:** Generate passwords with adjustable length (up to 32 chars), symbols, and casing.
* **Strength Analysis:** Real-time strength estimation using entropy logic (Very Weak to Very Strong).
* **Guaranteed Complexity:** Algorithms ensure generated passwords meet specific character type requirements.

### 📱 2FA Authenticator (Premium)
* **Native TOTP:** Generates Time-based One-Time Passwords directly on-device.
* **QR Code Scanner:** Integrated camera scanner (`AVFoundation`) for quick setup via `otpauth://` URLs.
* **Broad Support:** Supports SHA1, SHA256, and SHA512 algorithms with 6 or 8 digits.
* **Visual Countdown:** Circular timer indicators for code expiration.

### 🚨 Proactive Security Audit (Premium)
* **Vault Health Score:** Calculates a security percentage based on your vault's hygiene.
* **Leak Detection:** Checks passwords against known data breaches using the **Have I Been Pwned** API (via k-anonymity SHA-1 hashing) without exposing your actual password.
* **Vulnerability Scanning:** Automatically flags weak, reused, or stale passwords.

### ☁️ Secure Backup & Restore (Premium)
* **Encrypted Export:** Export your entire vault to a JSON file encrypted with **AES-GCM**.
* **Key Derivation:** Uses **HKDF<SHA256>** to derive encryption keys from a user-provided passphrase.
* **Import:** Securely merge external backups into your current vault.

---

## 🏗️ Technical Architecture

The app follows a clean **MVVM (Model-View-ViewModel)** architecture with a focus on modularity and security.

### Core Frameworks
* **SwiftUI:** Used for 100% of the UI, including complex interactions and animations.
* **CryptoKit:** Powers all encryption operations (AES-GCM, SHA256) and TOTP generation (HMAC).
* **Security Framework:** Manages low-level Keychain operations for persistent, secure storage.
* **StoreKit 2:** Handles In-App Purchases, subscriptions, and trial eligibility.
* **LocalAuthentication:** Manages biometric user verification.
* **AVFoundation:** Powers the QR code scanning capabilities.

### Security Mechanisms
1.  **Jailbreak Detection:** The `SecurityManager` proactively checks for file system anomalies (e.g., Cydia, specific paths) to warn users on compromised devices.
2.  **Zero-Knowledge:** Passwords are stored locally. The only network request made (Audit) uses a partial hash prefix, ensuring the server never sees the password.
3.  **Obfuscation:** Premium status is stored in the Keychain using obfuscated keys to prevent tampering.

---

## 📂 Project Structure

```text
iPasscoder/
├── Core_Generator/
│   ├── PasswordGenerator.swift    // Logic for generating strong passwords
│   ├── TOTPGenerator.swift        // Handling HMAC-based One-Time Passwords
│   ├── OTPURLParser.swift         // Parsing otpauth:// URIs
│   ├── KeychainHelper.swift       // CRUD operations for iOS Keychain
│   └── PasswordStore.swift        // Main ViewModel managing Vault state
├── Core_Misc/
│   ├── SecurityManager.swift      // Jailbreak detection & premium status checks
│   ├── SubscriptionManager.swift  // StoreKit 2 logic handling
│   ├── PasswordStore+Export.swift // AES-GCM Encryption/Decryption logic
│   └── FaceIDLockScreen.swift     // Biometric authentication view
├── Views/
│   ├── ContentView.swift          // Main TabView entry point
│   ├── PasswordsView.swift        // Vault list UI
│   ├── AuthenticatorView.swift    // 2FA list and scanner UI
│   ├── GenerateView.swift         // Generator UI
│   └── SecurityAuditView.swift    // Security dashboard UI
└── Assets.xcassets                // App Icons (Light/Dark) and Colors
