package com.icbank.icbank.audit;


import jakarta.persistence.*;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.OffsetDateTime;

@Entity
@Table(name = "audit_logs")
public class AuditLog {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;


    @Column(name = "actor_id", nullable = false)
    private String actorId;


    @Column(name = "action", nullable = false)
    private String action;

    @Column(name = "entity_type", nullable = false)
    private String entityType;

    @Column(name = "entity_id", nullable = true)
    private Long entityId;
    @Enumerated(EnumType.STRING)
    @Column(name = "outcome", nullable = false)
    private Outcome outcome;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "details", nullable = false)
    private String details;

    @Column(name = "created_at", nullable = false,updatable = false)
    private OffsetDateTime createdAt;

    protected AuditLog() {
    }


    public AuditLog(String actorId, String action, String entityType, Long entityId, Outcome outcome, String details) {


        if (actorId == null || actorId.isBlank()) {
            throw new IllegalArgumentException("Actor ID cannot be blank.");
        }
        if (action == null || action.isBlank()) {
            throw new IllegalArgumentException("Action cannot be blank.");
        }
        if (entityType == null || entityType.isBlank()) {
            throw new IllegalArgumentException("Entity type cannot be blank.");
        }
        if (outcome == null) {
            throw new IllegalArgumentException("Outcome cannot be blank.");
        }
        if (details == null || details.isBlank()) {
            throw new IllegalArgumentException("Details cannot be null.");
        }


        this.actorId = actorId;
        this.action = action;
        this.entityType = entityType;
        this.entityId = entityId;
        this.outcome = outcome;
        this.details =  details;
        this.createdAt = OffsetDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public String getActorId() {
        return actorId;
    }

    public String getAction() {
        return action;
    }

    public String getEntityType() {
        return entityType;
    }

    public Outcome getOutcome() {
        return outcome;
    }

    public Long getEntityId() {
        return entityId;
    }


    public String getDetails() {
        return details;
    }

    public OffsetDateTime getCreatedAt() {
        return createdAt;
    }
}
