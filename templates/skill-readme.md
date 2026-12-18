# Skill README template

Every skill's `README.md` follows this template. A README is for a person deciding whether to use a skill, or changing it. `SKILL.md` is for Claude. Describe what the skill does; don't copy its instructions.

## Rules

- Use the headings below, spelled as shown, in this order.
- **Required** sections are always present. When one has nothing to say, write a one-line statement of that (examples below), and don't drop the heading.
- **Optional** sections appear only when they have content.
- **Skill-specific sections** go in one place only: after `What it produces`. Give each its own `##` name. Use one only for reference material a reader needs to make sense of the rest, such as a skill's key terms, a decision test it owns, or the list of what it covers. Don't use one for behavior (that's `What it does`) or for rules (that's `Rules worth knowing`).
- Ground every statement in the skill's files. Name other skills by their bare name (`domain-modeling`); use the `/devloop:` prefix only in commands.

## Template

````md
# <skill-name>

<One paragraph: what the skill does, in plain terms.>

## Why it exists

<The problem it solves: what goes wrong without it, and what it does differently.>

## When to use it

- <A situation it is for.>

<What it is not for, and which skill to use instead, when that isn't obvious.>

## How to run it

```
/devloop:<skill-name> <arguments>
```

<Who can start it: "Claude never runs it on its own; only you can start it." (disable-model-invocation: true), or "Claude can also run it on its own when ...". Name any skills that call it.>

## What it does

<Its steps or behavior, in order where order matters. For a reference library, how it finds and applies its content.>

## What it produces

<Files written, with paths; or issues, notes or replies. If it writes nothing: "No files. ...">

## <Skill-specific section>                  (optional, see Rules)

## What it doesn't do                         (optional)

- <A behavior someone might expect and won't get.>

## Rules worth knowing                        (optional)

- **<Rule.>** <Why, or what it means in practice.>

## Extending it                               (optional)

<How to add or change the skill's content, such as library entries, modules or templates, and what must be updated with it.>

## Files

- `SKILL.md`: <what it holds>.
- `<path>`: <what it holds>.

## Requirements and dependencies

- **<Skill, tool or setup it needs, or skill it works with>.** <What it is used for, and what fails without it.>

<If none: "None.">

## Tests

Evals in `evals/<skill-name>/` (plugin root): `<case>` (<what the case checks>). From the repo root:

```
claude plugin eval ./plugins/<name> --eval-dir evals/<skill-name> --runs 1 --scaffold --no-publish [--allow-tools ...]
```

<If none: "None yet: there is no `evals/<skill-name>/`.">
````
