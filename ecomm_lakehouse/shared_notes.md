Phase 1:
    Source -> S3 (raw) -> S3 (curated) -> S3 (final)
    ETL: Glue
     Metadata: Glue Catalog for S3 tables
    Two repos: One of Infra, one for code
    CI CD: Git Hub Actions
    IaC: Terraform

Phase 2:
    Source -> S3 (raw) -> S3 (curated) -> Apache iceberg (final)
    Metadata: Glue Catalog for iceberg tables

Phase 3:
    Orchestration: Apache Airflow

Phase 4:
    Data Quality: Deequ
    Data Contracts: Enables
    Update CI/CD for Contracts and DQ

Phase 5:
    Visalization: QuickSight
