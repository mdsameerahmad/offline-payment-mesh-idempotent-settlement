# UPI Without Internet - Frontend (Flutter)

This project is the Flutter-based frontend application for the "UPI Without Internet" system. It provides a user interface for managing accounts, initiating payments, viewing transaction history, and debugging the mesh network simulation.

## Key Features

*   **Home Screen**: Displays account balance and quick actions.
*   **Send Payments**: Allows users to initiate payments to other VPAs.
*   **Transaction History**: Shows a list of past transactions with detailed views.
*   **Profile Management**: User profile information.
*   **Mesh Debug Screen**: Visualizes the simulated mesh network and device connections.
*   **State Management**: Utilizes the BLoC pattern for predictable state management.
*   **API Integration**: Communicates with the backend API for data operations.

## Technologies Used

*   **Framework**: Flutter
*   **Language**: Dart
*   **State Management**: `flutter_bloc`
*   **HTTP Client**: Likely `http` or `dio` (common Flutter packages for network requests)
*   **Routing**: Standard Flutter Navigator or a package like `go_router` (to be confirmed by code analysis if needed)

## Setup and Prerequisites

To run this application, you will need:

*   **Flutter SDK**: [Install Flutter](https://flutter.dev/docs/get-started/install)
*   **Dart SDK**: Included with Flutter.
*   **An IDE**: Visual Studio Code with Flutter extension or Android Studio with Flutter/Dart plugins.
*   **Backend Running**: Ensure the `UPI_Without_Internet` backend application is running and accessible.

### Installation

1.  **Clone the repository**:
    ```bash
    git clone <repository_url>
    cd f:\payment\frontend
    ```
2.  **Get dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Configure API Endpoint**:
    *   Open `lib/core/constants/api_config.dart`.
    *   Update `BASE_URL` to point to your running backend instance (e.g., `http://localhost:8080`).

### Running the Application

```bash
flutter run
```

This will launch the application on your connected device or emulator.

## Code Structure (Key Directories and Files)

*   `lib/main.dart`: Entry point of the Flutter application.
*   `lib/app.dart`: Defines the root widget and theme of the application.
*   `lib/core/constants/api_config.dart`: Contains API base URLs and other configuration constants.
*   `lib/core/theme/app_theme.dart`: Defines the application's visual theme.
*   `lib/data/models/`: Data models (e.g., `account_model.dart`, `transaction_model.dart`, `mesh_models.dart`).
*   `lib/data/repositories/upi_repository.dart`: Abstraction layer for data sources.
*   `lib/data/services/api_service.dart`: Handles API calls to the backend.
*   `lib/features/`: Contains feature-specific modules, each with its own BLoC, views, and related logic.
    *   `home/`: Home screen and its BLoC.
    *   `mesh/`: Mesh debug screen and its BLoC.
    *   `payments/`: Payment flow screens (send, confirm, processing, success) and its BLoC.
    *   `profile/`: Profile screen.
    *   `transactions/`: Transaction history and details screens, and its BLoC.
*   `lib/shared/components/`: Reusable UI widgets (e.g., `app_buttons.dart`, `app_cards.dart`, `mesh_app_bar.dart`).
