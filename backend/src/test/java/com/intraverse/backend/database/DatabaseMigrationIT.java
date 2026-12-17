package com.intraverse.backend.database;

import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertEquals;

class DatabaseMigrationIT {

    @Test
    void shouldApplyAllMigrationsSuccessfully() {

        // Configure the isolated PostgreSQL test database.
        Flyway flyway = Flyway.configure()
                .dataSource(
                        "jdbc:postgresql://127.0.0.1:5434/intraverse_test",
                        "intraverse_test",
                        "intraverse_test"
                )
                .locations("classpath:db/migration")
                .load();

        // Apply and validate database migrations.
        flyway.migrate();
        flyway.validate();

        // Verify that migrations have been applied.
        assertTrue(flyway.info().applied().length > 0);

        // Verify that no migration remains pending.
        assertEquals(0, flyway.info().pending().length);
    }
}
