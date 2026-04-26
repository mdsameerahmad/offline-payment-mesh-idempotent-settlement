package com.demo.upimesh;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the offline UPI mesh demo.
 *
 * Run from terminal:
 *   ./mvnw spring-boot:run        (Linux/Mac)
 *   mvnw.cmd spring-boot:run      (Windows)
 *
 * Then open http://localhost:8080
 */
@SpringBootApplication
public class UpiMeshApplication {
    private static final Logger log = LoggerFactory.getLogger(UpiMeshApplication.class);

    public static void main(String[] args) {
        String datasourceUrl = System.getenv().getOrDefault(
                "DB_URL",
                "jdbc:postgresql://aws-1-ap-southeast-1.pooler.supabase.com:6543/postgres?sslmode=require"
        );
        String dbType = datasourceUrl.startsWith("jdbc:postgresql:") ? "PostgreSQL" : "Unknown";
        log.info("Configured datasource URL: {}", datasourceUrl);
        log.info("Active database type: {}", dbType);
        SpringApplication.run(UpiMeshApplication.class, args);
    }
}
