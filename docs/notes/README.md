# Engineering notes

Short reference notes on the data-engineering practices applied (or worth
applying) in this project. Each note is self-contained.

- [Orchestration best practices](orchestration-best-practices.md) — designing DAGs that are easy to operate
- [Configuration management](configuration-management.md) — separating code, configuration and secrets
- [CI for data projects](ci-for-data-projects.md) — what to run on every pull request
- [Incident runbook](incident-runbook.md) — steps to follow when the pipeline fails
- [Data retention](data-retention.md) — how long each layer keeps data
- [Handling personal data](pii-handling.md) — minimisation, pseudonymisation and access
- [Naming conventions](naming-conventions.md) — tables, columns and files
- [Data lineage](data-lineage.md) — knowing where each dataset comes from and what it feeds
- [Spark join strategies](spark-join-strategies.md) — broadcast, sort-merge and shuffle hash joins
- [Consumer lag](consumer-lag.md) — the main health signal of a streaming consumer
- [Testing data pipelines](testing-data-pipelines.md) — unit, integration and data tests
- [Surrogate keys](surrogate-keys.md) — why and how to generate warehouse keys
- [Upserts](upserts.md) — insert new rows and update existing ones in one statement
- [Change data capture](change-data-capture.md) — streaming database changes instead of polling
- [Retries and backoff](retries-and-backoff.md) — recovering from transient failures
- [Late-arriving data](late-arriving-data.md) — event time, watermarks and corrections
