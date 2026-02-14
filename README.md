# Data-Basis
A comprehensive SQL Server database system for a Medieval City management, featuring dynamic versioning, schema evolution, and complex relational restructuring.

Medieval City Database Management System
Project Overview
This repository contains a relational database system designed to manage the infrastructure and social hierarchy of a Medieval City. The project focuses on schema evolution, data integrity, and the implementation of a custom versioning engine to handle complex database migrations.

Technical Features
Dynamic Schema Versioning
The system implements a robust versioning mechanism through stored procedures. It allows for seamless transitions (upgrades and downgrades) between different schema states while maintaining a history of all modifications in a dedicated metadata table.

Relational Restructuring and Data Integrity
A core component of the project is the restructuring engine, which automates the transformation of relationship multiplicities. Key implementations include:

One-to-Many to Many-to-Many: Transitioning direct foreign keys to bridge tables.

Many-to-Many to One-to-One/One-to-Many: Consolidating relationships based on specific business rules (e.g., preserving the record with the maximum ID value).

Automated Logging: Any data that is decoupled during restructuring is automatically archived in a Legaturi_Eliminate (Eliminated Links) log table to prevent data loss.

Database Schema Entities
Castel (Castle): The primary administrative entity.

Persoana (Person): The base entity for the population, utilizing role-based classification.

Cneaz & Sfetnic: High-level administrative and advisory roles.

Militar & Misiune: Coordination of military assets and mission assignments via many-to-many associations.

Piata & Taraba: Commercial infrastructure management.

Installation and Usage
Environment Setup: Execute the initialization script to create the database and the base tables.

Versioning Control: Use the SetVersiune stored procedure to navigate through schema versions:

SQL
EXEC SetVersiune @VersiuneTintita = [Version_Number];
Data Monitoring: After any structural transformation, consult the Legaturi_Eliminate table to review archived relationship data.

Technologies Used
RDBMS: Microsoft SQL Server

Language: T-SQL (Stored Procedures, Common Table Expressions (CTE), Dynamic SQL, MERGE statements)
