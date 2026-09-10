# Objective

Perform a comprehensive forensic investigation of this application ecosystem for the purpose of designing a production-grade regression test pack.

DO NOT implement tests yet.

DO NOT modify production code.

DO NOT refactor anything.

DO NOT make assumptions about behaviour that cannot be supported by code, configuration, documentation, existing tests, SQL, logs/examples, or other repository evidence.

The goal of this task is to understand the complete observable behaviour of the system well enough that a later regression pack could detect meaningful behavioural changes across the entire application.

---

# System context

The application is not contained in a single repository.

At minimum:

* The UI is contained in a repository/application called **Carina**.
* Backend/application functionality exists separately.
* There are internal libraries used by the application.
* Some important behaviour may therefore be implemented outside the repository where it is invoked.
* Configuration, SQL, messaging, shared DTOs/models, internal libraries, deployment configuration, scripts, schedulers, APIs, and infrastructure integrations may all contribute to application behaviour.

Treat this as a **multi-repository system**, not as an isolated codebase.

The eventual objective is to build the most comprehensive practical regression pack possible for the whole system.

Your current task is only to investigate and document the system and identify everything that such a regression pack would need to cover.

---

# Core investigation principle

Trace behaviour from the outside in.

For every meaningful capability, try to determine:

**User/system input → entry point → validation → transformations → business rules → internal-library calls → persistence → external dependency calls → state transitions → returned/published output → downstream observable effect**

Do not stop tracing merely because execution enters another internal library or repository.

Where source code for a dependency is available, follow it.

Where source code is unavailable, identify:

* dependency/artifact name,
* version,
* package,
* invoking code,
* methods/interfaces called,
* inputs,
* outputs,
* observable effects,
* configuration,
* and what behaviour cannot currently be inspected.

Clearly distinguish:

1. Verified behaviour
2. Strongly inferred behaviour
3. Unknown behaviour requiring additional repository/access/information

---

# Phase 1 — Build the complete system map

First identify the application topology.

Investigate all accessible repositories and determine:

* repository names
* purpose of each repository
* applications/services contained in each
* shared/internal libraries
* build systems
* dependency relationships
* runtime dependencies
* database dependencies
* external APIs
* messaging systems
* scheduled jobs/pollers
* files/batch interfaces
* caching systems
* locking/concurrency mechanisms
* authentication/authorization integrations
* configuration sources
* environment-specific behaviour
* UI/backend communication mechanisms

Inspect dependency declarations carefully.

Follow internal Maven/Gradle dependencies, package names, modules, imports, clients, shared models and interfaces to identify code that lives outside the initial repository.

Also inspect where relevant:

* pom.xml
* build.gradle / build.gradle.kts
* settings.gradle
* dependency-management files
* WAR/JAR packaging
* application configuration
* XML configuration
* Spring configuration
* deployment descriptors
* Tomcat configuration
* shell/KSH scripts
* Autosys/job definitions
* SQL scripts
* DB schemas/procedures
* JMS/messaging configuration
* REST/JAX-RS endpoints
* shared DTO libraries
* generated API clients
* serialization models
* environment/property files

Produce a diagram of the system and repository dependency graph.

---

# Phase 2 — Identify all externally observable capabilities

Create an inventory of everything the system appears capable of doing.

Do not organize this merely by Java classes.

Organize it primarily by **business/system capability**.

Examples of capability categories might include:

* UI workflows
* data retrieval
* data submission
* calculations
* validations
* optimization
* allocation
* state transitions
* batch processing
* scheduled processing
* administrative operations
* reconciliation
* persistence
* reporting
* messaging
* exception handling
* recovery/retry behaviour
* configuration-dependent behaviour

For every identified capability document:

### Capability ID

Assign a stable ID such as:

`CAP-001`

### Name

Human-readable capability.

### Entry points

Examples:

* UI action
* REST endpoint
* scheduler
* poller
* JMS event
* database event
* command
* startup process

### Inputs

Include:

* request objects
* DB state
* configuration
* message fields
* files
* dates/times
* user/session state
* upstream data

### Processing path

Trace the significant execution path across repositories and internal libraries.

Do not simply dump a call graph. Explain the logical stages.

### Business rules

Identify every conditional rule you can find.

For each rule include source-code evidence.

### State changes

Identify:

* tables modified
* entities modified
* status transitions
* cache updates
* files produced
* messages produced

### Outputs

Identify:

* API responses
* UI-visible outcomes
* DB results
* generated files
* published messages
* calculated values
* optimization results

### Failure behaviour

What happens when something fails?

### Dependencies

Internal and external.

### Existing tests

Tests currently covering this capability.

### Confidence

Classify understanding as:

* VERIFIED
* PARTIAL
* UNKNOWN

---

# Phase 3 — Reconstruct the business-rule catalogue

Search systematically for business logic.

Look beyond methods with obvious names.

Inspect:

* if/else logic
* switch statements
* validation methods
* filters
* comparators
* formulas
* thresholds
* status checks
* SQL predicates
* query conditions
* sorting/prioritization
* eligibility checks
* defaults
* fallback behaviour
* null handling
* rounding
* date logic
* quantity limits
* configuration switches
* special-case identifiers
* exception paths
* retry conditions

Produce a **Business Rule Register**.

For every rule record:

`RULE-ID`

Description

Inputs affecting the rule

Boundary values

Expected behaviour

Exceptions

Source repository

Source file

Relevant method/class

Any SQL/configuration involved

Existing tests covering it

Potential regression scenarios

---

# Phase 4 — Discover the application's state machines

Identify every meaningful state/status field.

Examples include:

* resource state
* processing state
* job status
* lifecycle status
* request status
* allocation status
* transaction status
* workflow status

For each state machine determine:

* possible states
* valid transitions
* invalid transitions
* transition triggers
* persistence mechanism
* concurrency protection
* retry behaviour
* restart behaviour
* terminal states
* error states

Produce state-transition diagrams where possible.

Explicitly identify sequences that should eventually be regression tested, including:

normal path

failure path

retry path

duplicate input

out-of-order input

restart during processing

concurrent execution

invalid transition attempt

---

# Phase 5 — Investigate persistence thoroughly

Identify every table/view/stored procedure/query used by the system where accessible.

Map:

**Capability → code → SQL/repository → tables → expected mutations**

For important workflows identify:

* rows read
* rows inserted
* rows updated
* rows deleted
* transactional boundaries
* commit behaviour
* rollback behaviour
* uniqueness assumptions
* optimistic/pessimistic locking
* ordering assumptions
* isolation/concurrency assumptions

Pay special attention to cases where partial persistence could leave the application in an inconsistent state.

For every important operation determine not only what SHOULD change, but also what MUST NOT change.

---

# Phase 6 — Investigate integration contracts

Catalogue all integrations.

Include at least:

* Carina ↔ backend
* backend ↔ internal libraries
* REST interfaces
* JMS/messaging
* database interfaces
* optimization engine interfaces
* external services
* batch/file interfaces
* schedulers
* caches
* distributed locks

For each interface identify:

* producer
* consumer
* request/schema
* response/schema
* mandatory fields
* optional fields
* defaults
* enum values
* serialization behaviour
* error handling
* versioning
* backward compatibility assumptions
* timeout behaviour
* retry behaviour
* duplicate handling

Identify which interfaces deserve explicit regression/contract tests.

---

# Phase 7 — Investigate Carina end-to-end

Do not treat Carina as merely presentation code.

For each significant UI workflow determine:

**UI control → client-side logic → request → backend endpoint → processing → response → UI result**

Capture:

* validations performed only in Carina
* validations duplicated by backend
* field transformations
* default values
* hidden/disabled controls
* permissions
* conditional screens
* sorting/filtering
* user-facing error handling
* data formatting
* date/time behaviour
* numeric formatting/rounding
* refresh behaviour
* stale data behaviour

Create a list of critical end-to-end user journeys that eventually require regression coverage.

---

# Phase 8 — Investigate internal libraries

Internal libraries must not be treated as black boxes when their source repositories are accessible.

For each internal dependency:

1. Find the source repository if available.
2. Determine which portions of the library this application actually uses.
3. Trace important execution into the library.
4. Identify business logic contained within it.
5. Identify configuration influencing it.
6. Find existing tests.
7. Determine whether library upgrades could silently change application behaviour.

Create a table:

| Library | Version | Used By | Important Classes/APIs | Behaviour Owned | Source Available? | Regression Risk |

If a library source repository is not currently available, explicitly list it as a required dependency for further investigation.

---

# Phase 9 — Investigate concurrency and coordination

Search specifically for:

* locks
* distributed locks
* synchronized code
* transactions
* polling
* scheduled execution
* leader/host selection
* retry loops
* concurrent collections
* atomic operations
* database locking
* job coordination
* duplicate-event protection

For every relevant mechanism document scenarios such as:

* two instances execute simultaneously
* lock acquisition fails
* lock expires
* process crashes while holding/using a resource
* same work is detected twice
* processing takes longer than expected
* DB update succeeds but downstream action fails
* downstream action succeeds but local update fails

Identify which behaviours require regression tests and which require integration/failure-injection tests.

---

# Phase 10 — Investigate restart, recovery and idempotency

Determine what happens when the application terminates during each major workflow.

Look for:

* persistent processing status
* checkpoints
* replay
* retry
* idempotency keys
* duplicate detection
* startup reconciliation
* cleanup logic
* stale-state handling

For major workflows answer:

> If the JVM/process dies here, what happens after restart?

Identify all workflows for which that answer cannot currently be established.

---

# Phase 11 — Investigate numerical and optimization behaviour

Where the system performs numerical calculations or optimization, identify separately:

### Inputs

### Decision variables

### Constraints

### Objective(s)

### Preprocessing

### Postprocessing

### Rounding/tolerance rules

### Deterministic/non-deterministic behaviour

### Solver configuration

### Time limits

### Failure/infeasibility handling

### Persistence/publication of results

Identify mathematical/business invariants that should hold independently of the exact implementation.

Examples:

* conservation relationships
* upper/lower bounds
* eligibility constraints
* impossible negative values
* capacity limits
* deficit relationships
* allocation totals
* objective monotonicity where mathematically valid

Do NOT assume that two mathematically equivalent optimization solutions must have identical variable assignments.

Identify separately:

1. exact-output regression candidates
2. tolerance-based regression candidates
3. feasibility/invariant-based regression candidates
4. objective-equivalence regression candidates
5. business-equivalence regression candidates

---

# Phase 12 — Existing test-suite audit

Find every existing automated test across all accessible repositories.

Classify them into:

* unit
* component
* integration
* contract
* DB
* UI
* end-to-end
* performance
* concurrency
* recovery
* optimization
* smoke

Determine:

* what behaviour each test actually protects
* whether assertions are strong enough
* whether tests merely execute code without validating behaviour
* duplicated coverage
* missing coverage
* brittle implementation-coupled tests
* ignored/disabled tests
* environment-dependent tests
* obsolete tests

Do not use code coverage percentage alone as an assessment of test quality.

---

# Phase 13 — Historical behaviour opportunities

Look for artifacts that could support replay/differential regression testing.

Examples:

* historical input files
* test fixtures
* production-like DB extracts
* archived outputs
* reconciliation files
* log examples
* optimizer input/output files
* reports
* golden datasets
* support/incident fixtures
* previous test datasets

Do not expose sensitive production data in the report.

Only identify the existence and potential usefulness of data sources.

Determine which workflows could potentially support:

**historical input → current/reference implementation → golden semantic output → candidate implementation comparison**

---

# Phase 14 — Boundary and pathological case analysis

For every significant input dimension identify meaningful:

* zero
* null
* empty
* minimum
* maximum
* minimum ± 1
* maximum ± 1
* negative
* duplicate
* stale
* missing
* malformed
* extremely large
* highly concentrated
* highly sparse
* out-of-order

cases.

Also identify interaction dimensions suitable for pairwise/combinatorial regression testing.

Do not generate thousands of test cases yet.

Create the dimensions and candidate scenarios.

---

# Phase 15 — Failure-injection catalogue

Create a list of failures that a comprehensive regression strategy should eventually exercise.

At minimum consider where applicable:

* DB unavailable
* DB timeout
* commit failure
* downstream service timeout
* malformed response
* message duplication
* message delay
* message reordering
* unavailable cache
* lost distributed lock
* scheduler overlap
* process termination
* partial processing
* stale configuration
* malformed input
* internal library exception
* optimization infeasibility
* optimization timeout
* serialization failure

For each scenario describe the expected system correctness property after failure.

---

# Phase 16 — Build the regression coverage model

After understanding the system, create a proposed coverage matrix.

Use dimensions such as:

| Capability | Normal | Boundary | Invalid | State | Persistence | Integration | Failure | Retry | Concurrency | Historical Replay | Performance |

Identify coverage as:

* EXISTING
* PARTIAL
* MISSING
* NOT APPLICABLE

---

# Phase 17 — Propose regression tiers

Based on the actual system, recommend an execution hierarchy such as:

### R0 — Developer fast regression

Seconds.

### R1 — PR regression

Minutes.

### R2 — full functional/component regression

### R3 — integration/historical replay/failure regression

### R4 — performance/stress/soak/specialized validation

Do not assign tests arbitrarily. Explain why each category belongs in a tier.

---

# Required final deliverable

Produce one comprehensive investigation report containing:

## 1. Executive summary

Explain what the system actually consists of and where regression risk is concentrated.

## 2. Repository/system topology

Include diagrams.

## 3. Dependency map

Especially internal libraries.

## 4. Capability catalogue

With stable IDs.

## 5. Business Rule Register

With source evidence.

## 6. State-machine catalogue

## 7. Persistence/data-flow map

## 8. Integration-contract catalogue

## 9. Carina user-journey catalogue

## 10. Internal-library analysis

## 11. Concurrency/coordination analysis

## 12. Failure/recovery/idempotency analysis

## 13. Numerical/optimization invariants

## 14. Existing test-suite audit

## 15. Historical replay opportunities

## 16. Boundary/pathological scenario catalogue

## 17. Proposed regression coverage matrix

## 18. Proposed regression execution tiers

## 19. Regression gaps ranked by risk

Use:

* CRITICAL
* HIGH
* MEDIUM
* LOW

and explain the reason for each ranking.

## 20. Access gaps / unresolved questions

This section is particularly important.

For anything that cannot be established because another repository, internal dependency, schema, configuration, environment, or artifact is unavailable, list:

* exactly what is missing
* why you believe it exists
* evidence pointing to it
* why it matters
* what access/source would resolve the gap

---

# Evidence requirements

Every significant conclusion must point back to evidence.

Prefer references such as:

`repository / path / class / method`

or:

`repository / configuration file / property`

or:

`repository / SQL file / query`

Do not produce claims like:

> "The application probably retries this operation."

Instead say:

> "Retry behaviour could not be verified. Method X catches exception Y but no retry mechanism was found in the inspected execution path."

Evidence and uncertainty are more important than sounding confident.

---

# Important restrictions

Do NOT:

* implement the regression tests yet
* modify production code
* create speculative architecture
* recommend rewrites unless required to explain a testability problem
* assume internal libraries are irrelevant
* stop analysis at repository boundaries
* infer business rules merely from method names
* treat existing tests as authoritative without comparing them to production code
* equate code coverage with regression completeness
* assume exact numerical equality is always the correct regression criterion
* ignore configuration-dependent behaviour
* ignore SQL because it is outside Java
* ignore Carina because it is "only UI"

---

# Investigation strategy

Work breadth-first first, then depth-first.

First establish the full system topology.

Then identify all major capabilities.

Then trace each major capability deeply.

Do not spend excessive time understanding one class while major portions of the application remain undiscovered.

Maintain an explicit investigation checklist so that it is obvious which repositories/components have and have not been inspected.

If additional repositories become apparent during investigation, investigate them if accessible.

If they are not accessible, add them to the Access Gaps section rather than pretending the analysis is complete.

---

# Definition of done

This investigation is complete only when we can reasonably answer:

1. What does the system promise externally?
2. Where is each important behaviour implemented?
3. Which behaviours cross repository boundaries?
4. Which internal libraries materially affect behaviour?
5. What persistent state can change?
6. What are the important business rules?
7. What are the important state transitions?
8. What interfaces/contracts can regress?
9. What happens under failure, retry, concurrency and restart?
10. Which mathematical/business invariants must always hold?
11. What behaviour is already protected by automated tests?
12. What meaningful behaviour is currently unprotected?
13. What historical data could support differential regression?
14. What pathological cases need synthetic construction?
15. What additional access is required before claiming comprehensive understanding?

Do not begin regression implementation until this investigation report has been reviewed.
