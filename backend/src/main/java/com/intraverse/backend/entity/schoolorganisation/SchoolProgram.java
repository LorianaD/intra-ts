package com.intraverse.backend.entity.schoolorganisation;

import java.time.LocalDate;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;

/**
 * Represents a training programme leading to a qualification.
 *
 * Stores programme information, duration, study mode,
 * and opening and closing dates.
 *
 * Each programme must be associated with a qualification.
 *
 * Maps to the "school_programs" table in the PostgreSQL database.
 */
@Entity
@Table(name = "school_programs")
public class SchoolProgram {

    // Primary key

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Attributes

    @Column(name = "label", nullable = false, length = 150)
    private String label;

    @Column(name = "speciality", length = 100)
    private String speciality;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    // Programme duration

    @Column(name = "duration_value", nullable = false)
    private Short durationValue;

    @Column(name = "duration_unit", nullable = false, length = 5)
    private String durationUnit;

    // Study mode

    @Column(name = "study_mode", length = 15)
    private String studyMode;

    // Opening and closing dates

    @Column(name = "created_at", nullable = false)
    private LocalDate createdAt;

    @Column(name = "closed_at")
    private LocalDate closedAt;

    // Relationships

    // Mandatory relationship to the associated qualification.

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "qualification_id", nullable = false)
    private Qualification qualification;

    // Constructors

    /**
     * Default constructor required by JPA.
     */
    protected SchoolProgram() {}

    /**
     * Creates a new training programme with its academic
     * and administrative information.
     *
     * @param label the programme title
     * @param speciality the programme speciality
     * @param description the programme description
     * @param durationValue the positive duration value
     * @param durationUnit the duration unit
     * @param studyMode the available study mode
     * @param createdAt the programme opening date
     * @param closedAt the programme closing date, if applicable
     * @param qualification the associated qualification
     */
    public SchoolProgram(
        String label,
        String speciality,
        String description,
        Short durationValue,
        String durationUnit,
        String studyMode,
        LocalDate createdAt,
        LocalDate closedAt,
        Qualification qualification
    ) {
        this.label = label;
        this.speciality = speciality;
        this.description = description;
        this.durationValue = durationValue;
        this.durationUnit = durationUnit;
        this.studyMode = studyMode;
        this.createdAt = createdAt;
        this.closedAt = closedAt;
        this.qualification = qualification;
    }

    // Lifecycle callbacks

    /**
     * Initialises the opening date before persistence
     * when no date has been explicitly provided.
     */
    @PrePersist
    private void initialiseCreatedAt() {
        if (this.createdAt == null) {
            this.createdAt = LocalDate.now();
        }
    }

    // Getters and setters

    public Integer getId() {
        return this.id;
    }

    public String getLabel() {
        return this.label;
    }

    public void setLabel(String label) {
        this.label = label;
    }

    public String getSpeciality() {
        return this.speciality;
    }

    public void setSpeciality(String speciality) {
        this.speciality = speciality;
    }

    public String getDescription() {
        return this.description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Short getDurationValue() {
        return this.durationValue;
    }

    public void setDurationValue(Short durationValue) {
        this.durationValue = durationValue;
    }

    public String getDurationUnit() {
        return this.durationUnit;
    }

    public void setDurationUnit(String durationUnit) {
        this.durationUnit = durationUnit;
    }

    public String getStudyMode() {
        return this.studyMode;
    }

    public void setStudyMode(String studyMode) {
        this.studyMode = studyMode;
    }

    public LocalDate getCreatedAt() {
        return this.createdAt;
    }

    public void setCreatedAt(LocalDate createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDate getClosedAt() {
        return this.closedAt;
    }

    public void setClosedAt(LocalDate closedAt) {
        this.closedAt = closedAt;
    }

    public Qualification getQualification() {
        return this.qualification;
    }

    public void setQualification(Qualification qualification) {
        this.qualification = qualification;
    }
}
