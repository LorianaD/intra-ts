package com.intraverse.backend.repository.schoolorganisation;

import org.springframework.data.jpa.repository.JpaRepository;

import com.intraverse.backend.entity.schoolorganisation.Qualification;


/**
 * Repository for managing Qualification entities.
 *
 * Provides database access and standard CRUD operations
 * for qualifications.
 */
public interface QualificationRepository extends JpaRepository<Qualification, Integer> {

}
