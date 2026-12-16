package com.intraverse.backend.repository.schoolorganisation;

import org.springframework.data.jpa.repository.JpaRepository;

import com.intraverse.backend.entity.schoolorganisation.Campus;

/**
 * Repository for managing Campus entities.
 *
 * Provides database access and standard CRUD operations
 * for school campuses.
 */
public interface CampusRepository extends JpaRepository<Campus, Integer> {

}
