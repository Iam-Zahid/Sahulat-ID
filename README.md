# 🆘 Sahulat ID
### Emergency Information. One Scan Away.

<p align="center">
  <strong>A Flutter-powered emergency assistance application that makes essential personal and medical information accessible through a QR code.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.41.6-02569B?logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Language-Dart-0175C2?logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" />
  <img src="https://img.shields.io/badge/Status-Developed-success" />
</p>

---

## 📌 Overview

**Sahulat ID** is a mobile application developed using Flutter and Dart to make emergency information easier to access when someone needs assistance.

Users can create an emergency profile, generate a personalized QR code, and save or set that QR code as their phone's lock screen wallpaper.

In an emergency, another person can scan the QR code to view the available information and help the user accordingly.

The goal is simple: make important emergency information accessible through a quick scan.

## ✨ Key Features

- **Welcome & Onboarding:** A guided introduction to the application.
- **Emergency Profile Setup:** Add essential personal and emergency information.
- **QR Code Generation:** Generate a personalized QR code using the emergency profile.
- **Lock Screen QR:** Save the QR code and set it as a phone wallpaper for quick accessibility.
- **QR Code Scanning:** Scan an emergency QR code using the application's scanner.
- **Scan Result Display:** View the information retrieved from a successfully scanned QR code.
- **Application Menu:** Access the application's additional sections and features.
- **Local-First Design:** No account registration, login, or remote database required.

## 📱 Application Screenshots

Here is a look at the actual Sahulat ID application interface and its main features.

### 1. Welcome Screen & Profile Setup

| Welcome Screen | Profile Setup |
|:---:|:---:|
| ![Welcome Screen](screenshots/welcome.jpg) | ![Profile Setup](screenshots/profile-setup.jpg) |
| *Application introduction* | *Emergency information setup* |

### 2. QR Code Generation & Lock Screen

| QR Code Generation | Set Lock Screen |
|:---:|:---:|
| ![QR Code Generation](screenshots/qr-generation.jpg) | ![Lock Screen](screenshots/lock-screen.jpg) |
| *Personalized emergency QR code* | *QR code on phone lock screen* |

### 3. QR Scan Result & Application Menu

| QR Scan Result | Application Menu |
|:---:|:---:|
| ![QR Scan Result](screenshots/scan-result.jpg) | ![Application Menu](screenshots/app-menu.jpg) |
| *Information displayed after scanning* | *Application navigation and options* |

## 🔄 How It Works

1. Open the Sahulat ID application.
2. Complete the welcome and onboarding experience.
3. Set up your emergency profile.
4. Generate your personalized QR code.
5. Save the QR code or set it as your lock screen wallpaper.
6. In an emergency, a helper scans the QR code.
7. The helper can view the available emergency information through the scan result screen.

## 🛠️ Technology Stack

| Technology | Purpose |
|:---|:---|
| Flutter | Mobile application development |
| Dart | Application programming language |
| QR Code Generation | Generating personalized QR codes |
| Mobile Scanner | QR code scanning |
| Local Storage | Saving profile information and preferences |
| Android | Primary application platform |

## 📂 Project Structure

```text
Sahulat-ID/
│
├── android/              # Android platform configuration
├── assets/               # Application assets
├── ios/                  # iOS platform configuration
├── lib/
│   ├── screens/          # Application screens
│   ├── services/         # Application services
│   └── widgets/          # Reusable UI components
│
├── test/                 # Application tests
├── web/                  # Web platform configuration
├── windows/              # Windows platform configuration
├── pubspec.yaml          # Project dependencies
├── pubspec.lock          # Dependency versions
├── analysis_options.yaml # Dart analysis configuration
└── README.md             # Project documentation
```

## 🚀 Getting Started

Follow these steps to run Sahulat ID locally.

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android device or emulator

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/Iam-Zahid/Sahulat-ID.git
```

**2. Navigate to the project directory**

```bash
cd Sahulat-ID
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Connect an Android device or start an emulator.**

**5. Run the application**

```bash
flutter run
```

## 🎯 Project Objectives

Sahulat ID was developed to explore how mobile technology and QR codes can help improve access to emergency information.

The project demonstrates practical experience with:

- Flutter application development.
- Dart programming.
- Mobile UI development.
- QR code generation and scanning.
- Local data management.
- Android application functionality.

## 🔮 Future Improvements

- Further improve the emergency profile experience.
- Enhance QR code accessibility and scanning.
- Improve compatibility across Android devices.
- Expand emergency assistance functionality.

## 👨‍💻 Developer

**Zahid Hussain**

Software Engineering & Technology Student

- **GitHub:** [@Iam-Zahid](https://github.com/Iam-Zahid)
- **LinkedIn:** [Zahid Hussain](https://www.linkedin.com/in/zahid-hussain-a4125339b/)
- **Repository:** [Sahulat ID](https://github.com/Iam-Zahid/Sahulat-ID)

---

<p align="center">
  <strong>Built with Flutter & Dart ❤️</strong>
  <br/>
  <sub>A student software engineering project focused on practical emergency assistance.</sub>
</p>