package com.intraverse.backend.entity.schoolorganisation;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

/**
 * Represents a skill within the school's competency framework.
 *
 * A skill may reference a parent skill, allowing competencies
 * to be organised into a hierarchical structure.
 *
 * A skill cannot reference itself as its parent.
 *
 * Maps to the "skills" table in the PostgreSQL database.
 */
@Entity
@Table(name = "skills")
public class Skill {

    // Primary key

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Attributes

    @Column(name = "code", nullable = false, length = 50, unique = true)
    private String code;

    @Column(name = "label", nullable = false, length = 150)
    private String label;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    @Column(name = "type", nullable = false, length = 50)
    private String type;

    // Relationships

    // Optional self-referencing relationship to a parent skill.

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private Skill parent;

    // Constructors

    /**
     * Default constructor required by JPA.
     */
    protected Skill() {}

    /**
     * Creates a new skill with its descriptive information
     * and optional parent skill.
     *
     * @param code the unique skill code
     * @param label the skill title
     * @param description the skill description
     * @param type the hierarchical classification of the skill
     * @param parent the parent skill, if applicable
     */
    public Skill(
        String code,
        String label,
        String description,
        String type,
        Skill parent
    ) {
        this.code = code;
        this.label = label;
        this.description = description;
        this.type = type;
        this.parent = parent;
    }

    // Getters and setters

    public Integer getId() {
        return this.id;
    }

    public String getCode() {
        return this.code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public String getLabel() {
        return this.label;
    }

    public void setLabel(String label) {
        this.label = label;
    }

    public String getDescription() {
        return this.description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getType() {
        return this.type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public Skill getParent() {
        return this.parent;
    }

    public void setParent(Skill parent) {
        this.parent = parent;
    }
}
