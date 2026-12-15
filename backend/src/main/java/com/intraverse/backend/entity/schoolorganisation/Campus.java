package com.intraverse.backend.entity.schoolorganisation;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/**
 * Represents a physical campus of the school.
 *
 * Stores the campus name and geographical location.
 * Maps to the "campuses" table in the PostgreSQL database.
 */
@Entity
@Table(name = "campuses")
public class Campus {

    // Primary key

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Attributes

    @Column(name = "name", nullable = false, length = 100)
    private String name;

    @Column(name = "city", nullable = false, length = 100)
    private String city;

    @Column(name = "postal_code", nullable = false, length = 10)
    private String postalCode;

    @Column(name = "address", nullable = false, length = 255)
    private String address;

    // Constructors

    /**
     * Default constructor required by JPA.
     */
    protected Campus() {}

    /**
     * Creates a new campus with its geographical information.
     *
     * @param name the campus name
     * @param city the city where the campus is located
     * @param postalCode the campus postal code
     * @param address the campus street address
     */
    public Campus(
        String name,
        String city,
        String postalCode,
        String address
    ) {
        this.name = name;
        this.city = city;
        this.postalCode = postalCode;
        this.address = address;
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

    public String getCity() {
        return this.city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getPostalCode() {
        return this.postalCode;
    }

    public void setPostalCode(String postalCode) {
        this.postalCode = postalCode;
    }

    public String getAddress() {
        return this.address;
    }

    public void setAddress(String address) {
        this.address = address;
    }
}
