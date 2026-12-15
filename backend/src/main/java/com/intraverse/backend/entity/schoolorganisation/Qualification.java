package com.intraverse.backend.entity.schoolorganisation;

import java.time.LocalDate;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/**
 * Represents an RNCP qualification or a school-specific certification.
 *
 * Stores qualification identifiers, descriptive information,
 * availability dates and qualification level.
 *
 * Exactly one qualification code must be provided:
 * either an RNCP code or a custom certification code.
 *
 * Maps to the "qualifications" table in the PostgreSQL database.
 */
@Entity
@Table(name = "qualifications")
public class Qualification {

    // Primary key

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Attributes

    @Column(name = "type", nullable = false, length = 50)
    private String type;

    // Exactly one qualification code must be provided.
    // This constraint is enforced by the database.

    @Column(name = "rncp_code", length = 20, unique = true)
    private String rncpCode;

    @Column(name = "custom_code", length = 20, unique = true)
    private String customCode;

    @Column(name = "label", nullable = false, length = 150)
    private String label;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    // Availability and integration dates

    @Column(name = "avail_since")
    private LocalDate availSince;

    @Column(name = "avail_until")
    private LocalDate availUntil;

    @Column(name = "integrated_at")
    private LocalDate integratedAt;

    // Qualification level

    @Column(name = "level")
    private Short level;

    // Constructors

    /**
     * No-argument constructor required by JPA.
     */
    protected Qualification() {}

    /**
     * Creates a new qualification with its descriptive
     * and administrative information.
     *
     * Exactly one qualification code must be provided.
     * When both availability dates are specified,
     * the end date must not precede the start date.
     *
     * These constraints are enforced by the database.
     *
     * @param type the qualification type
     * @param rncpCode the official RNCP registration code
     * @param customCode the school-specific certification code
     * @param label the qualification title
     * @param description the qualification description
     * @param availSince the availability start date
     * @param availUntil the availability end date
     * @param integratedAt the date of integration into the school
     * @param level the qualification level
     */
    public Qualification(
        String type,
        String rncpCode,
        String customCode,
        String label,
        String description,
        LocalDate availSince,
        LocalDate availUntil,
        LocalDate integratedAt,
        Short level
    ) {
        this.type = type;
        this.rncpCode = rncpCode;
        this.customCode = customCode;
        this.label = label;
        this.description = description;
        this.availSince = availSince;
        this.availUntil = availUntil;
        this.integratedAt = integratedAt;
        this.level = level;
    }

    // Getters and setters

    public Integer getId() {
        return this.id;
    }

    public String getType() {
        return this.type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getRncpCode() {
        return this.rncpCode;
    }

    public void setRncpCode(String rncpCode) {
        this.rncpCode = rncpCode;
    }

    public String getCustomCode() {
        return this.customCode;
    }

    public void setCustomCode(String customCode) {
        this.customCode = customCode;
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

    public LocalDate getAvailSince() {
        return this.availSince;
    }

    public void setAvailSince(LocalDate availSince) {
        this.availSince = availSince;
    }

    public LocalDate getAvailUntil() {
        return this.availUntil;
    }

    public void setAvailUntil(LocalDate availUntil) {
        this.availUntil = availUntil;
    }

    public LocalDate getIntegratedAt() {
        return this.integratedAt;
    }

    public void setIntegratedAt(LocalDate integratedAt) {
        this.integratedAt = integratedAt;
    }

    public Short getLevel() {
        return this.level;
    }

    public void setLevel(Short level) {
        this.level = level;
    }
}
