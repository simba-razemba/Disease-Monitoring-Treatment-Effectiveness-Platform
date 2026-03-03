# Disease-Monitoring-Treatment-Effectiveness-Platform
A scalable healthcare data platform designed to monitor disease prevalence, evaluate treatment effectiveness, and analyze demographic health disparities using modern data architecture principles.

This project demonstrates end-to-end system design including:

OLTP relational modeling (PostgreSQL)

Dimensional data warehousing (Star Schema + SCD Type 2)

Snowflake cloud analytics

NoSQL document modeling (MongoDB)

AWS Lambda Architecture

Role-Based Security (RBAC)

Business Intelligence dashboarding (Tableau)

# Problem Overview
Healthcare systems often struggle with fragmented data across demographics, geography, and treatment records. This limits the ability to:

Monitor disease prevalence trends

Evaluate treatment effectiveness

Identify high-risk populations

Support policy-level health interventions

This platform was designed to address these challenges through an integrated, cloud-native data architecture.

# System Architecture
<img width="1026" height="1368" alt="image" src="https://github.com/user-attachments/assets/5e85a3ec-178a-4fcb-bff4-47adbf27fe8a" />

Architecture Pattern: Lambda Architecture

Speed Layer (Real-Time Processing)
API Gateway → AWS Lambda → MongoDB

Handles:

New diagnoses

Treatment updates

Patient events

Batch Layer (Analytical Processing)
Amazon S3 → AWS Glue → Snowflake

Handles:

Historical data transformation

Large-scale analytical workloads

BI reporting


| Layer          | Technology     | Purpose                         |
| -------------- | -------------- | ------------------------------- |
| Operational DB | PostgreSQL     | Transactional healthcare data   |
| NoSQL          | MongoDB        | Flexible patient document model |
| Streaming      | Amazon Kinesis | Real-time ingestion             |
| Batch Storage  | Amazon S3      | Historical data                 |
| ETL            | AWS Glue       | Transformation & loading        |
| Analytics      | Snowflake      | Large-scale analytics           |
| BI             | Tableau        | Visualization                   |
| Security       | IAM + RBAC     | Access control                  |

# Data Modeling
OLTP (Normalised Relational Model)
<img width="1488" height="433" alt="image" src="https://github.com/user-attachments/assets/3426b54c-39e8-40fe-8d93-9ec4fe9a643d" />
The operational database is fully normalized and enforces referential integrity through foreign keys.

Core Entities

Disease

Disease Type

Person

Treatment

Medicine

Indication

Location

Race

Race-Disease Propensity

Characteristics

ACID-compliant

Referential integrity enforced

Optimized for transactional workloads

Minimizes redundancy


# Dimensional Warehouse Model
<img width="1062" height="533" alt="image" src="https://github.com/user-attachments/assets/fd7b97aa-1dcc-47c1-ab8d-68b52c85667a" />

Facts:

fact_treatment_event

fact_disease_case

fact_medicine_effectiveness

fact_race_disease_propensity

Dimensions:

dim_person (SCD Type 2)

dim_disease (SCD Type 2)

dim_location (SCD Type 2)

dim_date

dim_medicine

# Example Analytical Use Cases

Disease prevalence by geography

Treatment effectiveness by race

Severity trends over time

Propensity modeling by demographic group

Chronic vs infectious disease comparison

# Snowflake as the Analytical Platform
Snowflake was selected as the centralized data warehouse due to:

Separation of compute and storage

Elastic scaling for concurrent workloads

Time Travel & zero-copy cloning

Native support for semi-structured data (JSON, Parquet)

Secure data sharing capabilities

No infrastructure maintenance

Snowflake enables high-performance analytics across large healthcare datasets with minimal operational overhead.

# NoSQL Data Modeling (MongoDB)
The project also redesigns the relational schema into a document-oriented model.

Document Collections

Patients (embedded disease & treatment history)

Diseases

Medicines

Race-Disease Propensity

Rationale

Eliminates multi-table joins

Optimized for retrieving full patient history

Supports horizontal scaling

Improves real-time performance

# ELT & Data Processing
Real-Time Layer

API Gateway receives requests

Lambda processes events

MongoDB stores operational data

Batch Layer

S3 stores raw historical data

AWS Glue performs transformations

Snowflake loads structured analytical data

This hybrid model ensures:

Low-latency operational insights

Accurate large-scale historical analysis

# Security & Governance
The platform implements Role-Based Access Control (RBAC):
| Role           | Access Level                   |
| -------------- | ------------------------------ |
| Admin          | Full schema + ETL access       |
| Health Analyst | Read-only warehouse access     |
| Clinical User  | Limited operational read/write |

Security Measures:

IAM least-privilege enforcement

Encryption at rest and in transit

VPC isolation

Multi-AZ deployments

Snowflake failover

# Analytics & BI

A Tableau dashboard enables:

Disease prevalence analysis by region

Severity comparisons across disease types

Treatment effectiveness by demographic group

Race-based disease propensity analysis

Geographic healthcare disparity insights

The dashboard integrates directly with Snowflake for scalable querying.
