# c4-diagramming-model

Creates, updates and reviews software architecture diagrams using Simon Brown's C4 model, and uses C4's abstractions to reason about system boundaries, runtime units, ownership and coupling. It is the source of truth for C4 abstractions, diagram types and notation in this plugin.

## Why it exists

Ad hoc boxes and lines aren't architecture diagrams. The rules target the faults they name: a diagram that mixes levels of abstraction, calls a code module a "service", draws a message bus as one box that hides who depends on whom, and leaves lines unlabelled and shapes unexplained. This skill makes every element be classified against C4's fixed abstractions before it is drawn, keeps each diagram to one scope and one level, makes each diagram explain itself, and draws only the diagrams that add value.

## When to use it

- Drawing or reviewing an architecture diagram in any format: boxes and lines, diagrams as code, UML.
- Choosing which diagram levels to produce.
- Deciding whether something is a software system, a container, a component or code.
- Diagramming microservices, or queues and topics.
- Reasoning about boundaries, ownership and coupling with C4's abstractions.

## How to run it

```
/devloop:c4-diagramming-model <diagram to draw or review>
```

Claude can also run it on its own when a task involves architecture diagrams. The `arc42-documentation-template` skill loads it before any C4 diagram in arc42 docs.

## What it does

It models first, then draws: it lists the people, software systems, containers, components and relationships, classifies each against the C4 definitions, and draws views of that model. Every element, relationship and technology is grounded in code, configuration, infrastructure-as-code, documents or what you said; assumptions and open questions are labelled.

By default it draws a system context diagram and a container diagram, plus one deployment diagram per environment when the system is deployed somewhere. Component, code and dynamic diagrams need a reason, and code diagrams should be generated, not drawn.

Each diagram gets:

- **A title** stating its type and scope.
- **A key** explaining every shape, color, border, line style, arrow head and icon.
- **Elements** with a name, an explicit type and a short responsibility; containers and components also state their technology.
- **Lines** that are one-directional and labelled with a specific verb phrase matching the arrow ("Submits orders to", not "Uses"), plus the protocol between containers.

## What it produces

The diagrams you ask for, in the format you ask for, written where you say (for example, a Mermaid diagram in a Markdown file). A review produces findings in the conversation.

## Rules worth knowing

- **A container is a runtime boundary, not a Docker container:** an application or data store that must be running for the system to work. A JAR, DLL or module isn't one.
- **Never draw a message bus as a container.** Each queue or topic is a container (a data store), or relationships are labelled "via" the queue, so that producer-consumer coupling stays visible.
- **Ownership decides how microservices are drawn.** If one team owns them all, each service is a group of containers inside one system; if separate teams own them, each is its own software system.
- **Don't invent extra levels** for subsystems, bounded contexts, layers or libraries.
- **Split a diagram that gets cluttered** rather than enlarging it, keeping each piece at the same level.
- **For workflows, state machines, domain models or data models,** use UML, BPMN or ER diagrams alongside C4 instead of bending C4.
- **With arc42:** Section 3 (Context and Scope) is the system context diagram; Section 5 (Building Block View) levels 1, 2 and 3 are the container, component and code diagrams.

### Mermaid

When the diagram is Mermaid, the skill uses Mermaid's native `C4Context`, `C4Container` and `C4Component` diagrams. Mermaid's C4 diagrams have no legend, so it puts a Markdown legend table directly under each diagram. If a diagram is hard to read, it reorders statements or sets `UpdateLayoutConfig` before adding anything else.

## Files

- `SKILL.md`: when to use the skill, and which rule file to read.
- `c4-model.mini.md`: the compact rule set and final checklist, read before every diagramming or classification decision.
- `c4-model.md`: the full rule set, derived from c4model.com and its source repository (commit `cc44af1`, 2026-11-20), with a source reference on each rule. Read only when the mini rules aren't enough. It deliberately leaves out tool-specific syntax.
- `mermaid.md`: Mermaid syntax, the legend workaround and an example. Read when the diagram is written in Mermaid.
- `c4-model.nano.md`: a shorter rule set. `SKILL.md` doesn't load it.
- `agents/openai.yaml`: display name and short description for other agent interfaces.

## Requirements and dependencies

None. Other skills depend on it: `arc42-documentation-template` defers to it for C4 diagrams, and this skill wins where the two overlap.

## Tests

Evals in `evals/c4-diagramming-model/` (plugin root): `mermaid-container-diagram`. An order platform (storefront, Order API, Fulfilment Worker, PostgreSQL, and an `order-events` RabbitMQ queue) is described in a README and a `docker-compose.yml`. The prompt asks for a Mermaid container diagram in `docs/architecture.md`. The graders check for a `C4Container` diagram, a legend table, a title stating type and scope, the queue drawn as a queue container or a "via" label rather than a bus box, and every relationship labelled. From the repo root:

```
claude plugin eval ./plugins/devloop --eval-dir evals/c4-diagramming-model --runs 1 --scaffold --no-publish --allow-tools Write
```
