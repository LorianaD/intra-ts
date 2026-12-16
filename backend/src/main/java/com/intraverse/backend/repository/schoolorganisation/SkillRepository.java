package com.intraverse.backend.repository.schoolorganisation;

import org.springframework.data.jpa.repository.JpaRepository;

import com.intraverse.backend.entity.schoolorganisation.Skill;


/**
 * Repository for managing Skill entities.
 *
 * Provides database access and standard CRUD operations
 * for skills.
 */
public interface SkillRepository extends JpaRepository<Skill, Integer> {

}
