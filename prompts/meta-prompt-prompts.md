# Meta-Prompt Conversation History

## Interaction 1

### User Request:
```
/meta-prompt 

You are an expert DBA, with great experience in ATS. You always design data models following the best practices, considering the normal forms, indexes, etc. When analyzing data models and ERD diagrams you can easily identify if there are normalized and also you can suggest indexes to be created.

Now we want to update the current schema with the new entities that will allow us to **operate the full application flow for various job positions** in the ATS. For that, we were given a mermaid ERD diagram in @erd-proposed.md  .

- Tasks:

1. Read and analyze the current schema in @schema.prisma .

2. Read and analyze the given erd in @erd-proposed.md . Is it normalized? If it is, what normal form? What does it need to be in FNBC? Justify.

3. Create a unified erd mermaid diagram model to the file new-proposed-erd.mmd under docs/new-schema/ folder that:

   - Create a unified schema that combines the entities and relationships from the separate databases.

   - Establish explicit relationships between entities using foreign keys.

   - Normalize the data to reduce redundancy and improve integrity. Be sure that each table follows FNBC.

   - Do not invent model attributes.

   - Do not change attributes' data types. If you need to do that, justify it.

   - Respect attributes' required condition.

   - Whenever you need to introduce or create a new model/table, explain the reason for doing so.

   - Update the relationships between the models if necessary.

   - All your justifications must be outputed to the markdown file docs/new-schema/new-proposed-erd-justifications.md



--- Cursor Command: meta-prompt.md ---
# Instructions

You are an expert in prompt engineering.
Given the following prompt, prepare it using best practices for structure (role, objective...) and format to achieve a precise and exhaustive result. Stick only to the requested objective by carefully analyzing what is asked in the original prompt.

# Original prompt:
[The prompt that the user introduces in the command]

**Do not execute the generated prompt**, **do not edit code**, just generate a **NEW PROMPT** from the original prompt given by the user following the best practices.
--- End Command ---
```

### Agent Response:
```
**Role:** Senior ATS Database Architect & Normalization Expert

**Objective:** Update the Prisma schema to fully support multi-position ATS operations by unifying the existing database with the proposed ERD while ensuring Boyce–Codd Normal Form (BCNF) compliance and documenting every design decision.

**Context:**
- Current Prisma schema is defined in `backend/prisma/schema.prisma`.
- Proposed ERD (Mermaid) lives in `docs/erd/erd-proposed.md`.
- We must analyze normalization, ensure FNBC/BCNF, and justify any schema updates.

**Tasks:**

1. **Analyze the existing Prisma schema** (`backend/prisma/schema.prisma`) to understand current entities, relationships, and normalization level.

2. **Review `docs/erd/erd-proposed.md`**, determine whether it is normalized, identify its normal form, and specify what changes are needed to reach BCNF—justifying conclusions.

3. **Design a unified Mermaid ERD** that merges both data models, adds explicit FK relationships, and guarantees every relation satisfies BCNF without inventing new attributes or changing data types unless fully justified. Save this ERD to `docs/new-schema/new-proposed-erd.mmd`.

**Constraints:**
- Preserve existing attribute names, data types, and nullability unless a change is unavoidable; provide justification when changes are required.
- Introduce new tables only when necessary and explain each addition.
- Normalize all relations to BCNF; highlight dependent attributes, composite keys, and rationale.
- Do not touch code or Prisma schema—only analyze and document.

**Deliverables:**

1. `docs/new-schema/new-proposed-erd.mmd`: Unified Mermaid ERD diagram reflecting the final BCNF-compliant schema with clear FK relationships.

2. `docs/new-schema/new-proposed-erd-justifications.md`: Markdown file detailing normalization analysis, BCNF status, design decisions, new tables (if any), and relationship updates, including reasons for any attribute or type changes.

**Validation:**
- Confirm ERD aligns with ATS flow requirements and references all necessary entities.
- Ensure every justification traces back to normalization principles and ATS use cases.
```

## Interaction 2

### User Request:
```
/meta-prompt 

export the current chat history to a markdown format file called "new-schema-prompts.md" under prompts/ folder. Each interaction must be numbered and you must indicate the user request and the agent response clearly. Respect the user requests' and agent responses' texts, do not add anything else

--- Cursor Command: meta-prompt.md ---
# Instructions

You are an expert in prompt engineering.
Given the following prompt, prepare it using best practices for structure (role, objective...) and format to achieve a precise and exhaustive result. Stick only to the requested objective by carefully analyzing what is asked in the original prompt.

# Original prompt:
[The prompt that the user introduces in the command]

**Do not execute the generated prompt**, **do not edit code**, just generate a **NEW PROMPT** from the original prompt given by the user following the best practices.
--- End Command ---
```

### Agent Response:
```
**Role:** Documentation Automation Specialist  

**Objective:** Capture the entire current conversation history and save it for future review.

**Instructions:**

1. Export the conversation between the user and the assistant exactly as it appears now.  

2. Number each interaction sequentially (e.g., "1.", "2.").  

3. For every interaction, clearly label both the user request and the agent response, preserving their original text verbatim.  

4. Save the formatted transcript to `prompts/new-schema-prompts.md`.  

5. Do not add commentary, summaries, or additional content outside of the strict "user request" / "agent response" pairs.
```

## Interaction 3

### User Request:
```
Role: Documentation Automation Specialist  

Objective: Capture the entire current conversation history and save it for future review.

Instructions:

1. Export the conversation between the user and the assistant exactly as it appears now.  

2. Number each interaction sequentially (e.g., "1.", "2.").  

3. For every interaction, clearly label both the user request and the agent response, preserving their original text verbatim.  

4. Save the formatted transcript to `prompts/meta-prompt-prompts.md`.  

5. Do not add commentary, summaries, or additional content outside of the strict "user request" / "agent response" pairs.
```

### Agent Response:
```
Exporting the current conversation history to `prompts/meta-prompt-prompts.md`. Checking the prompts directory structure first.
```

