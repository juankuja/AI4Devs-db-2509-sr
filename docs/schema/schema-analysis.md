## LTI ATS Prisma Schema – BCNF Review

### Approach
- Parsed each model in `backend/prisma/schema.prisma`.
- Identified declared keys, uniqueness constraints, and optional attributes.
- Evaluated all functional dependencies implied by Prisma metadata to confirm Boyce–Codd Normal Form (BCNF). Because every BCNF schema is automatically in Fourth Normal Form for single-valued attributes, 4NF compliance follows once BCNF is satisfied.

### Candidate
- **Keys:** `id` is the primary key; `email` is an alternate key because of the `@unique` constraint.
- **Dependencies:** `id → {firstName, lastName, email, phone, address}` and `email → {firstName, lastName, phone, address, id}`. No other non-trivial dependencies exist because remaining fields are simple attributes.
- **BCNF verdict:** Every determinant (`id` and `email`) is a superkey, so the relation is in BCNF. There are no multivalued attributes, so it also satisfies 4NF.

### Education
- **Keys:** `id` (primary key). Foreign key `candidateId` links to `Candidate`.
- **Dependencies:** `id → {institution, title, startDate, endDate, candidateId}`. No subset of attributes other than `id` functionally determines anything beyond itself, because periods, institutions, and titles are candidate-specific entries.
- **BCNF verdict:** Only the primary key determines other attributes, so BCNF holds. Since every attribute is single-valued, 4NF holds as well.

### WorkExperience
- **Keys:** `id` (primary key) with `candidateId` as a foreign key.
- **Dependencies:** `id → {company, position, description, startDate, endDate, candidateId}`. Companies or positions do not uniquely identify rows, so no additional FDs arise.
- **BCNF verdict:** Determinants are superkeys, so BCNF satisfied; therefore the table is also in 4NF.

### Resume
- **Keys:** `id` (primary key) with `candidateId` referencing `Candidate`.
- **Dependencies:** `id → {filePath, fileType, uploadDate, candidateId}`. Upload timestamps or file names are not guaranteed unique globally, so they cannot be determinants.
- **BCNF verdict:** Only the primary key determines other columns, so BCNF and 4NF both hold.

### Conclusion
- All four relations (`Candidate`, `Education`, `WorkExperience`, `Resume`) comply with BCNF while respecting the existing naming, datatypes, and referential constraints.
- No decomposition or additional constraints are required at this time.

### Recommendations
- Maintain the documented functional dependencies in future changes to avoid introducing partial or transitive dependencies.
- When adding new relations, reuse the same approach: declare alternate keys explicitly (`@unique`) whenever business rules imply deterministic mappings.

