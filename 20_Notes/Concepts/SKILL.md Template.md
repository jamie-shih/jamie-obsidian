---
categories:
  - "[[AI Agents]]"
topics:
  - "[[Claude Code]]"
  - "[[LLM]]"
tags:
  - 0🌲
created: 2026-03-13
---
A synthesized skill definition template combining the best of [[OpenAI vs Anthropic Skill-Creator|OpenAI and Anthropic's skill-creator approaches]].

## Design Principles

- **OpenAI style**: frontmatter as primary trigger surface, `scripts/references/assets` layering, lean body, written for another model instance
- **Anthropic style**: bootstrap/refine/evaluate modes, trigger tests vs task tests, with-skill vs baseline comparison, transcript analysis over final output

## Template Structure

```yaml
---
name: skill-name
description: >
  One-line trigger description (high recall, low false positive)
version: "1.0"
---
```

### Sections

1. **Understand the skill intent** — questions to ask the user on first contact
2. **Determine the trigger** — when should this skill activate
3. **Write the body** — operational instructions for the model
4. **Create evaluation set** — should-trigger, should-not-trigger, and task-quality prompts
5. **Iterate** — revise trigger if over/under-firing, revise body if inefficient, promote repeated work into resources, keep lean

### Output Expectations

When helping create or refine a skill, produce:
- A proposed `name`
- A draft `description`
- A suggested directory layout
- Recommended resources
- Revisions to `SKILL.md`
- A small evaluation set for trigger and task testing
- Concrete next edits based on observed weaknesses

## Source

Extracted from [[OpenAI vs Anthropic Skill-Creator]] — a ChatGPT conversation that analyzed both repositories and produced this synthesized framework.

## Next Steps to Complete

1. "Understand the skill intent" prompting template
2. "Writing the Frontmatter" good/bad examples
3. "Evaluation Workflow" minimal sample set (3 should-trigger, 2 should-not-trigger, 2 task-quality)
4. "Default Response Pattern" output template
