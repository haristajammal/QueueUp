# QueueUp – Smart Queue Management System

QueueUp is a Flutter-based mobile application designed to simplify queue management for organizations such as hospitals, banks, and service centers.

The system allows service providers to create and manage queues while customers can join queues, receive tokens, and monitor their waiting status in real time.

## Features

### Customer
- Customer registration and login.
- View available service queues.
- Join a queue and receive a token.
- View current serving token and waiting count.
- Cancel a waiting ticket.
- Submit feedback after receiving service.
- Logout securely.

### Service Provider
- Provider registration and login.
- Create and manage service queues.
- Call the next customer.
- Mark tickets as served or skipped.
- Reset queues.
- Delete queues.
- View customer feedback.
- Logout securely.

## Technology Stack

- **Frontend:** Flutter and Dart
- **Backend:** Firebase
- **Authentication:** Firebase Authentication
- **Database:** Cloud Firestore
- **Version Control:** Git and GitHub
- **Platform:** Android

## Project Architecture

The application follows a modular structure with separate folders for screens, models, services, and theme components.

- `lib/` – Main application source code.
- `android/` – Android platform configuration.
- `assets/` – Application assets.
- `test/` – Test files.

## Installation and Setup

1. Install Flutter and Android Studio.
2. Clone this repository:

   ```bash
   git clone https://github.com/haristajammal/QueueUp.git
   ```

3. Open the project directory:

   ```bash
   cd QueueUp
   ```

4. Install dependencies:

   ```bash
   flutter pub get
   ```

5. Configure your own Firebase project using FlutterFire.
6. Run the application:

   ```bash
   flutter run
   ```

## Database

QueueUp uses Cloud Firestore to store user profiles, queues, tickets, queue counters, queue controls, and feedback.

## Repository

https://github.com/haristajammal/QueueUp

## Developer

Haris Tajammal
