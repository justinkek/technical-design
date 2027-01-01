# Technical design

(audience: agents)

A technical design says what the technical strategy is: what the system will look like once the work is done, what cannot be taken back, what stands in the way and how complex it is.

Write it to `.technical-design/<name>.md`, one file per piece of work. The page holds three parts, in this order:

```text
## Technical Design
## Question Log
## Outcome
```

It says what the system will look like, never how to build it: no file path, no code, no function, class or table name, no step of building.

## Before writing

Read the functional design, `.functional-design/<name>.md` or what the person points to. With no flow diagram, edge cases, problem and goal, say what is missing and stop.

## Technical Design

It holds four subsections, `### Solution Diagram`, `### Irreversible Changes`, `### Blockers` and `### Complexity Estimate`.

### Solution Diagram

A `mermaid` diagram of the result, then a short description naming the key components and their relationships, so the diagram can be searched and read without seeing it. The diagram type depends on what the work changes:

| The work changes         | Diagram type          | Shows                                        |
| ------------------------ | --------------------- | -------------------------------------------- |
| System boundaries        | Architecture diagram  | Services, integrations, data flows           |
| Data flow through system | Sequence diagram      | Actors, messages, order                      |
| Data model               | ER diagram            | Entities, relationships, cardinality         |
| Multiple of the above    | Architecture + detail | High-level architecture + one detail diagram |

1. Show the state _after_ the recommended strategy is applied, not the current state. If the current state matters for context, include a "before" note in the description. Mark each element the work adds, changes or removes.
2. Show the _what_ (components, boundaries, data flows), not the _how_ (code structure, file layout, class hierarchy).
3. Keep an architecture diagram up to date, and say in the description when it supersedes an earlier one.

### Irreversible Changes

One line for each change that cannot be taken back once shipped, such as a data migration or a public contract: what it is and who it affects. With none, write `None`.

### Blockers

What stood in the way of the strategy, each with how it was removed or who can remove it:

```text
- **[Blocker]** - <what stands in the way>. **Removed:** <how, with the evidence>
- **[Blocker]** - <what stands in the way>. **Open:** <why, and who or what can remove it>
```

Work through the strategy with five checks:

1. **Feasibility** - can the recommended strategy actually be built? Are there API limitations, platform constraints, or missing capabilities?
2. **Integration points** - where does the strategy touch external systems? What are the contracts, rate limits, failure modes?
3. **Scale** - does the strategy hold at the expected load? Are there bottlenecks, resource limits, or degradation points?
4. **Data** - are there migration concerns, consistency requirements, or schema constraints?
5. **Security** - does the strategy introduce new attack surfaces, permission models, or data exposure?

Every blocker is either **Removed** or **Open**. Investigate before leaving one open: read the documentation, check the APIs, test the assumptions. It stays open only when the answer cannot be had without someone else, and it names who or what can remove it.

### Complexity Estimate

```text
| Story                    | What it delivers | Points |
| ------------------------ | ---------------- | ------ |
| US2 Each step is written | ...              | 2      |
|                          | ...              | 3      |
|                          | Total            | 5      |
```

One row for each piece of work, under its story: the user story of the functional design it serves, or the path on its flow diagram when it has no stories. The story is its number and a few words, never its whole sentence, and is named on its first row. Work serving several stories stands under `Several stories`. `What it delivers` states the outcome, never how it is built. A page whose pieces of work are tracked elsewhere adds a column naming each one after `Story`, and this stays the one table that lists them. Points measure how complex a story is, never how long it takes, on the scale 1, 2, 3, 5, 8, 13, 21. A story already delivered reads `done` with 0 points.

## Question Log

| Question | Options | Decision | ADR |
| -------- | ------- | -------- | --- |

- At least two options, as a numbered list in one cell: `1. ...<br>2. ...`. With one workable approach, the other is to do nothing and accept the limit.
- The decision names the winning number and gives a one-line reason.
- A question the session cannot settle takes the recommended option, marked `(proposed)`, and is put to the person.
- The ADR is written with `/decision-records:adr`. Without that plugin the cell reads `not written: no decision-records plugin`.

The choice of strategy is the first row, and each choice it leaves open gets a row of its own. A row already there is never dropped or rewritten, except a `(proposed)` one the person has since answered.

The strategy's ADR weighs four metrics as its decision drivers. An ADR that already settles it is linked rather than written again.

| Metric          | What to assess                                                 |
| --------------- | -------------------------------------------------------------- |
| Safe Software   | User safety, edge cases, data integrity, failure modes         |
| Quality         | Testability, reliability, correctness, separation of concerns  |
| Minimal Costs   | Scope of change, time to deliver, infrastructure/runtime costs |
| Maintainability | Complexity, coupling, future extensibility, team familiarity   |

An option shows the _what_, not the _how_. "Use a message queue for async processing" is a strategy. "Install RabbitMQ, create an exchange, bind queues" is building it.

## Outcome

```text
- **Figure:** <the number that shows the work succeeded, and where it is read>
- **Success threshold:** <the value it must reach, and by when>
- **Error watched:** <the failure that would be looked for once it is live>
```

The figure measures a target the functional design states, or its goal when there is none. A value or a date nobody has set reads `not set` in its own place, as `1 click, date not set`, and is put to the person.

## After writing

Every part is there, every blocker is Removed or Open, every user story has a row, every question has its row, and nothing on the page says how to build it.
