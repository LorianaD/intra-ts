package com.intraverse.backend.repository.schoolorganisation;

import org.springframework.data.jpa.repository.JpaRepository;

import com.intraverse.backend.entity.schoolorganisation.SchoolProgram;

/**
 * Repository for managing SchoolProgram entities.
 *
 * Provides database access and standard CRUD operations
 * for school programs.
 */
public interface SchoolProgramRepository extends JpaRepository<SchoolProgram, Integer> {

}
