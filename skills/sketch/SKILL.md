---
name: sketch
description: "Explain code or a design visually — analogy, the smallest diagram or code-shape sketch that answers, walkthrough, gotcha. Use when explaining how code works, walking a codebase area, reviewing a large diff, or the user says \"how does this work?\", \"show me\", or \"too much text\". Don't use for modifying code, fixing bugs, or multi-session learning (/teach)."
---

Read the code and anything it depends on before sketching. Skip the preamble; keep prose to the line each visual needs.

1. **Analogy** from everyday life. Complex concepts get more than one.
2. **Sketch**: the smallest view that makes the point, placed next to the text it supports. One concept per visual; split rather than cram. Done when every visual answers the current question and nothing else.
3. **Walk through** the code step by step.
4. **Gotcha**: a common mistake or misconception.

## Pick the shape

| Question is about | Sketch |
| --- | --- |
| Logic, algorithm | Pseudocode |
| Runtime control flow | Call tree: indented function names |
| UI structure | Component tree: `<Component>` with state and file path in parentheses |
| File responsibility, broad refactor | Shallow file tree, `├──` / `└──`, one `#` comment per line |
| Interaction between actors, state machine, data flow | Mermaid (`sequenceDiagram`, `stateDiagram`, `flowchart`) |
| What changes | `diff` block shaped like the topic: component, file layout, call tree, or state |
| Mostly new code, or ownership/order hidden by omission | Full code block |
| Visual UI, layout, state comparison, or too dense for Mermaid | One HTML file (below) |

## HTML

Write one self-contained `sketch-<description>.html`: a diagram, infographic, or short slide deck. Use the product's colors, type, and real labels and data; it works on desktop and mobile. Open it with `open sketch-<description>.html` (`xdg-open` on Linux).
