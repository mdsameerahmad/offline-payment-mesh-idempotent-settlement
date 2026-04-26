# UPI Offline Mesh Payment System

A complete end-to-end demonstration of a UPI (Unified Payments Interface) system that operates without an active internet connection on the sender's device. It leverages a Peer-to-Peer (P2P) mesh network for transaction propagation and a bridge-node architecture for final settlement.

---

## 🏗️ System Architecture

```mermaid
graph TD
    subgraph "Sender (Offline)"
        A[Mobile App] -->|1. Encrypt| B[Payment Instruction]
        B -->|2. Inject| C[Mesh Packet]
    end

    subgraph "Mesh Network (P2P)"
        C <-->|Gossip Protocol| D[Node A]
        D <-->|Gossip Protocol| E[Node B]
        E <-->|Gossip Protocol| F[Bridge Node]
    end

    subgraph "Backend (Online)"
        F -->|3. Ingest| G[Spring Boot Server]
        G -->|4. Decrypt| H[Crypto Service]
        H -->|5. Validate| I[Idempotency Check]
        I -->|6. Settle| J[(PostgreSQL DB)]
        I -.->|Cache| K[(Redis)]
    end
```

### 🗝️ Core Technical Concepts
1.  **Hybrid Encryption**: Payment instructions are encrypted using RSA-OAEP for the session key and AES-256-GCM for the payload, ensuring only the central server can read the data.
2.  **Idempotency**: The server uses SHA-256 hashing of the ciphertext combined with Redis `SET NX` to ensure that even if a packet is uploaded multiple times by different bridge nodes, it is processed exactly once.
3.  **Mesh Routing**: A simulated gossip protocol where devices exchange packets with their neighbors until a device with internet access (Bridge Node) is reached.

---

## 📁 Project Structure

```text
.
├── UPI_Without_Internet/    # Backend (Spring Boot)
│   ├── src/main/java/       # Core Logic (Crypto, Mesh Sim, Controllers)
│   ├── src/main/resources/  # Config (application.properties)
│   └── pom.xml              # Dependencies (Spring Boot, JPA, Redis)
├── frontend/                # Frontend (Flutter)
│   ├── lib/features/        # Feature-based BLoC modules
│   ├── lib/data/            # Repositories & API Services
│   └── pubspec.yaml         # Dependencies (Flutter Bloc, WebSocket)
└── README.md                # This overall guide
```

---

## 🚀 Getting Started

### 1. Backend Setup (Spring Boot)
- **Prerequisites**: JDK 17+, Maven, PostgreSQL, Redis.
- **Config**: Update `UPI_Without_Internet/src/main/resources/application.properties` with your DB and Redis credentials.
- **Run**:
  ```bash
  cd UPI_Without_Internet
  ./mvnw spring-boot:run
  ```
- **Dashboard**: Access the web debugger at `http://localhost:8080/dashboard`.

### 2. Frontend Setup (Flutter)
- **Prerequisites**: Flutter SDK.
- **Config**: Update `frontend/lib/core/constants/api_config.dart` with your server's IP.
- **Run**:
  ```bash
  cd frontend
  flutter pub get
  flutter run
  ```

---

## 🔌 API Documentation (Key Endpoints)

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/server-key` | Fetches the RSA Public Key for client-side encryption. |
| `POST` | `/api/demo/send` | Simulates a sender phone injecting a packet into the mesh. |
| `POST` | `/api/bridge/ingest`| **Production Endpoint**: Bridge nodes upload mesh packets here. |
| `GET` | `/api/mesh/state` | Returns the current state of all devices in the simulation. |
| `POST` | `/api/mesh/flush` | Simulates all bridge nodes uploading their held packets. |
| `GET` | `/api/accounts` | Lists all user accounts and balances. |

---

## 🛠️ Feature Highlights

### Frontend
- **Mesh Debugger**: A specialized view to visualize the simulated mesh network, showing packet distribution across virtual devices.
- **Offline UI**: Optimized flows for initiating payments even when the app detects no internet.
- **BLoC State Management**: Clean separation of UI and business logic for predictable state transitions.

### Backend
- **Idempotency Guard**: Prevents "double spend" during bridge node "packet storms".
- **Optimistic Locking**: Uses JPA `@Version` to handle concurrent balance updates safely.
- **Mesh Simulator**: A built-in engine to simulate Bluetooth gossip behavior for testing purposes.
