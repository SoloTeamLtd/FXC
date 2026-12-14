package edu.example.fx_core.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.Objects;
import java.util.UUID;

@Entity
@Table(
        name = "fx_rate",
        uniqueConstraints = @UniqueConstraint(name = "uk_fx_rate_base_quote_fetched", columnNames = {"base", "quote", "fetched_at"})
)
@Getter
@Setter
@NoArgsConstructor
public class FxRate {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id", updatable = false, nullable = false)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "base", referencedColumnName = "code", nullable = false)
    private Currency base;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "quote", referencedColumnName = "code", nullable = false)
    private Currency quote;

    @Column(name = "rate", nullable = false, precision = 19, scale = 8)
    private BigDecimal rate;

    @Column(name = "source", nullable = false, length = 50)
    private String source;

    @Column(name = "provider_ts", nullable = false)
    private Instant providerTs;

    @Column(name = "fetched_at", nullable = false)
    private Instant fetchedAt;

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        FxRate fxRate = (FxRate) o;
        return id != null && Objects.equals(id, fxRate.id);
    }

    @Override
    public int hashCode() {
        return getClass().hashCode();
    }
}
