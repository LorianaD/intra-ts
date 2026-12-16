package com.intraverse.backend.repository.schoolorganisation;

import org.springframework.data.jpa.repository.JpaRepository;

import com.intraverse.backend.entity.schoolorganisation.SchoolProgramSkill;

/**
 * Repository for managing SchoolProgramSkill entities.
 *
 * Provides database access and standard CRUD operations
 * for associations between school programs and skills.
 */
public interface SchoolProgramSkillRepository extends JpaRepository<SchoolProgramSkill, Integer> {

}
