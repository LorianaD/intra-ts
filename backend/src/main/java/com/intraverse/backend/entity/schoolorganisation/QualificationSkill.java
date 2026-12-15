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
 * Represents the association between a qualification and a skill.
 *
 * Defines the skills required to obtain a qualification.
 *
 * Each qualification and skill combination must be unique.
 *
 * Maps to the "qualification_skills" table in the PostgreSQL database.
 */
@Entity
@Table(
    name = "qualification_skills",
    uniqueConstraints = {
        @UniqueConstraint(
            columnNames = {"qualification_id", "skill_id"}
        )
    }
)
public class QualificationSkill {

    // Primary key

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Relationships

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "qualification_id", nullable = false)
    private Qualification qualification;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "skill_id", nullable = false)
    private Skill skill;

    // Constructors

    /**
     * Default constructor required by JPA.
     */
    protected QualificationSkill() {}

    /**
     * Creates an association between a qualification
     * and one of its required skills.
     *
     * @param qualification the associated qualification
     * @param skill the required skill
     */
    public QualificationSkill(
        Qualification qualification,
        Skill skill
    ) {
        this.qualification = qualification;
        this.skill = skill;
    }

    // Getters and setters

    public Integer getId() {
        return this.id;
    }

    public Qualification getQualification() {
        return this.qualification;
    }

    public void setQualification(Qualification qualification) {
        this.qualification = qualification;
    }

    public Skill getSkill() {
        return this.skill;
    }

    public void setSkill(Skill skill) {
        this.skill = skill;
    }
}
