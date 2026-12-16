package com.intraverse.backend.repository.schoolorganisation;

import org.springframework.data.jpa.repository.JpaRepository;

import com.intraverse.backend.entity.schoolorganisation.Cohort;

/**
 * Repository for managing Cohort entities.
 *
 * Provides database access and standard CRUD operations
 * for school cohorts.
 */
public interface CohortRepository extends JpaRepository<Cohort, Integer> {

}
