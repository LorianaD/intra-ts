package com.intraverse.backend.entity.schoolorganisation;

import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

/**
 * Represents the association between a training programme
 * and a skill.
 *
 * Defines the skills taught within a training programme.
 *
 * Each programme and skill combination must be unique.
 *
 * Maps to the "school_programs_skills" table
 * in the PostgreSQL database.
 */
@Entity
@Table(
    name = "school_programs_skills",
    uniqueConstraints = {
        @UniqueConstraint(
            columnNames = {"school_program_id", "skill_id"}
        )
    }
)
public class SchoolProgramSkill {

    // Primary key

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Relationships

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "school_program_id", nullable = false)
    private SchoolProgram schoolProgram;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "skill_id", nullable = false)
    private Skill skill;

    // Constructors

    /**
     * Default constructor required by JPA.
     */
    protected SchoolProgramSkill() {}

    /**
     * Creates an association between a training programme
     * and one of its taught skills.
     *
     * @param schoolProgram the associated training programme
     * @param skill the skill taught within the programme
     */
    public SchoolProgramSkill(
        SchoolProgram schoolProgram,
        Skill skill
    ) {
        this.schoolProgram = schoolProgram;
        this.skill = skill;
    }

    // Getters and setters

    public Integer getId() {
        return this.id;
    }

    public SchoolProgram getSchoolProgram() {
        return this.schoolProgram;
    }

    public void setSchoolProgram(SchoolProgram schoolProgram) {
        this.schoolProgram = schoolProgram;
    }

    public Skill getSkill() {
        return this.skill;
    }

    public void setSkill(Skill skill) {
        this.skill = skill;
    }
}
