package com.intraverse.backend.repository.schoolorganisation;

import org.springframework.data.jpa.repository.JpaRepository;

import com.intraverse.backend.entity.schoolorganisation.QualificationSkill;

/**
 * Repository for managing QualificationSkill entities.
 *
 * Provides database access and standard CRUD operations
 * for associations between qualifications and skills.
 */
public interface QualificationSkillRepository extends JpaRepository<QualificationSkill, Integer> {

}
