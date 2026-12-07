package com.icbank.icbank.limit;


import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

@Entity
@Table(name = "account_limits")
public class AccountLimit {

    @Id
    @Column(name = "account_id")
    private Long accountId;


    @Column(name = "daily_transfer_limit", nullable = false, precision = 12, scale = 2)
    private BigDecimal dailyLimit;

    @Column(name = "updated_at", nullable = false)
    private OffsetDateTime updatedAt;

    protected AccountLimit() {
    }

    public AccountLimit(Long accountId, BigDecimal dailyLimit) {
        if (accountId == null) {
            throw new IllegalArgumentException("Account id can not be null");

        }

        this.accountId = accountId;
        changeDailyLimit(dailyLimit);
    }

    public void changeDailyLimit(BigDecimal newLimit) {
        if (newLimit == null || newLimit.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Daily limit cannot be null or negative.");
        }

        this.dailyLimit = newLimit;
        this.updatedAt = OffsetDateTime.now();

    }


    public Long getAccountId() {
        return accountId;
    }

    public BigDecimal getDailyLimit() {
        return dailyLimit;
    }

    public OffsetDateTime getUpdatedAt() {
        return updatedAt;
    }
}
