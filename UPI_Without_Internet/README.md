# UPI Without Internet - Backend

This project demonstrates a backend system for a simulated UPI (Unified Payments Interface) application designed to work even without a constant internet connection, leveraging a mesh network concept. It focuses on robust transaction handling, idempotency, and secure communication.

## Key Features & Technical Concepts

*   **Spring Boot 3.3.5**: The core framework for building the backend application.
*   **PostgreSQL Database**: Used for persistent storage of account and transaction data.
    *   **JPA (Java Persistence API)**: For object-relational mapping.
    *   **Optimistic Locking**: Implemented on the `Account` entity using `@Version` to prevent concurrent update issues.
    *   **Unique Indexes**: `Transaction` entity uses a unique `packetHash` index to ensure idempotency.
*   **Redis**: Utilized for idempotency caching to prevent duplicate transaction processing.
    *   **`SET NX EX`**: Redis command used for atomic compare-and-set operations to ensure idempotency.
*   **Hybrid Encryption**: Payment packets are secured using a combination of RSA-OAEP and AES-256-GCM.
*   **Idempotency**: Achieved through ciphertext SHA-256 hashing and atomic compare-and-set operations with Redis.
*   **Offline UPI Mesh Routing**: Simulates a Bluetooth gossip protocol for transaction propagation in an offline environment.

## Technologies Used

*   **Backend**: Java 17, Spring Boot, Spring Data JPA
*   **Database**: PostgreSQL (Supabase pooler connectivity)
*   **Caching/Idempotency**: Redis
*   **Build Tool**: Maven

## Setup and Prerequisites

To run this application, you will need:

*   **Java Development Kit (JDK) 17 or higher**
*   **Maven 3.6.0 or higher**
*   **PostgreSQL Database**:
    *   The application connects to a PostgreSQL database. Ensure you have a running PostgreSQL instance.
    *   The `application.properties` file is configured to connect to a Supabase PostgreSQL pooler.
    *   **Database URL**: `jdbc:postgresql://aws-1-ap-southeast-1.pooler.supabase.com:5432/postgres?sslmode=require`
    *   **Username**: `postgres.trzbvvftjnqmpipqusew`
    *   **Password**: `password45363737vxzaw` (This is currently hardcoded in `application.properties` for demonstration purposes).
*   **Redis Server**:
    *   The application uses Redis for idempotency. Ensure a Redis server is running.
    *   **Redis Host**: `localhost` (default, configurable via `REDIS_HOST` environment variable)
    *   **Redis Port**: `6379` (default, configurable via `REDIS_PORT` environment variable)

## Code Structure (Key Files)

*   `src/main/java/com/demo/upimesh/UpiMeshApplication.java`: Main Spring Boot application entry point.
*   `src/main/java/com/demo/upimesh/config/AppConfig.java`: Application configuration.
*   `src/main/java/com/demo/upimesh/controller/ApiController.java`: REST API endpoints for transactions.
*   `src/main/java/com/demo/upimesh/controller/DashboardController.java`: Controller for the web dashboard.
*   `src/main/java/com/demo/upimesh/crypto/HybridCryptoService.java`: Handles hybrid encryption/decryption.
*   `src/main/java/com/demo/upimesh/crypto/ServerKeyHolder.java`: Manages server-side cryptographic keys.
*   `src/main/java/com/demo/upimesh/model/Account.java`: JPA Entity for user accounts with optimistic locking.
*   `src/main/java/com/demo/upimesh/model/Transaction.java`: JPA Entity for transactions with unique `packetHash` for idempotency.
*   `src/main/java/com/demo/upimesh/model/AccountRepository.java`: Spring Data JPA repository for `Account`.
*   `src/main/java/com/demo/upimesh/model/TransactionRepository.java`: Spring Data JPA repository for `Transaction`.
*   `src/main/java/com/demo/upimesh/service/IdempotencyService.java`: Service for handling idempotency checks using Redis.
*   `src/main/java/com/demo/upimesh/service/MeshSimulatorService.java`: Simulates the offline mesh network.
*   `src/main/resources/application.properties`: Configuration file for database and Redis connections.

## What's NOT real (Simulated Aspects)

| Aspect                                | Real-world Equivalent                               |
| :------------------------------------ | :-------------------------------------------------- |
| H2 in-memory DB                       | PostgreSQL / MySQL with replicas                    |
| `ConcurrentHashMap` for idempotency   | Redis with `SET NX EX`                              |
| Bluetooth mesh network simulation     | Actual Bluetooth/Wi-Fi Direct mesh networking       |
| Simple VPA (Virtual Payment Address)  | Full-fledged UPI VPA resolution and bank integration|
| Basic transaction status              | Comprehensive transaction lifecycle management      |
