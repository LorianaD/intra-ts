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
import jakarta.persistence.Table;

/**
 * Represents a student cohort within a training programme
 * for a defined academic period.
 *
 * Stores the cohort name, title, academic year,
 * and start and end dates.
 *
 * Each cohort must be associated with a campus
 * and a training programme.
 *
 * Maps to the "cohorts" table in the PostgreSQL database.
 */
@Entity
@Table(name = "cohorts")
public class Cohort {

    // Primary key

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Attributes

    @Column(name = "name", nullable = false, length = 50)
    private String name;

    @Column(name = "label", nullable = false, length = 150)
    private String label;

    // Academic year within the training programme.

    @Column(name = "year_num")
    private Short yearNum;

    // Academic period

    @Column(name = "start_at", nullable = false)
    private LocalDate startAt;

    @Column(name = "end_at", nullable = false)
    private LocalDate endAt;

    // Relationships

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "campus_id", nullable = false)
    private Campus campus;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "school_program_id", nullable = false)
    private SchoolProgram schoolProgram;

    // Constructors

    /**
     * Default constructor required by JPA.
     */
    protected Cohort() {}

    /**
     * Creates a new student cohort with its academic
     * information and organisational relationships.
     *
     * The academic year, when specified, must be at least one.
     * The end date must be strictly after the start date.
     *
     * @param name the short cohort name
     * @param label the full cohort title
     * @param yearNum the academic year within the programme
     * @param startAt the cohort start date
     * @param endAt the cohort end date
     * @param campus the associated campus
     * @param schoolProgram the associated training programme
     */
    public Cohort(
        String name,
        String label,
        Short yearNum,
        LocalDate startAt,
        LocalDate endAt,
        Campus campus,
        SchoolProgram schoolProgram
    ) {
        this.name = name;
        this.label = label;
        this.yearNum = yearNum;
        this.startAt = startAt;
        this.endAt = endAt;
        this.campus = campus;
        this.schoolProgram = schoolProgram;
    }

    // Getters and setters

    public Integer getId() {
        return this.id;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getLabel() {
        return this.label;
    }

    public void setLabel(String label) {
        this.label = label;
    }

    public Short getYearNum() {
        return this.yearNum;
    }

    public void setYearNum(Short yearNum) {
        this.yearNum = yearNum;
    }

    public LocalDate getStartAt() {
        return this.startAt;
    }

    public void setStartAt(LocalDate startAt) {
        this.startAt = startAt;
    }

    public LocalDate getEndAt() {
        return this.endAt;
    }

    public void setEndAt(LocalDate endAt) {
        this.endAt = endAt;
    }

    public Campus getCampus() {
        return this.campus;
    }

    public void setCampus(Campus campus) {
        this.campus = campus;
    }

    public SchoolProgram getSchoolProgram() {
        return this.schoolProgram;
    }

    public void setSchoolProgram(SchoolProgram schoolProgram) {
        this.schoolProgram = schoolProgram;
    }
}
