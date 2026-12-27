# About Godot Shader Linker

Godot Shader Linker began as an experiment in transferring procedural materials from Blender to Godot. When I started, I couldn't find a tool that met my needs, but I had a rough idea of how to build one.

The problem proved challenging, but it was solvable. As I learned more about the field, my ambitions grew, and so did my sense of what GSL could become.

Over time, I found myself exploring hypotheses that went beyond the original idea. Some called earlier decisions into question. Others suggested ways to apply those decisions more broadly. I became interested in how to describe computations, the relationships between them, and the ways they can be transformed.

That interest shapes much of how GSL evolves today.

## How development works

GSL's architecture is still taking shape. Many design decisions are experimental, and I use them to test ideas that emerge during development.

Writing the implementation is often how I explore the problem itself. Some constraints and patterns only become apparent once I have a complete, working version of a design.

This can give development a **“destructive” quality**. What I learn from a working implementation sometimes gives me good reason to reconsider and replace it.

The costs include long gaps between releases and periodic rewrites of parts of the project. Some of these changes break backward compatibility.

At this stage, I want to keep the freedom to revisit earlier decisions, including the direction of the project itself.

Transferring procedural materials from Blender to Godot remains GSL's main practical goal. It also gives me a way to test new ideas in practice.

## Contributing

I'd like to thank everyone who has shown an interest in GSL and offered to help through GitHub Issues.

For now, I find it difficult to coordinate work on the core. I often discover what a task involves and rethink its scope as I work through it. That makes it hard to divide the work or agree on long-term technical decisions.

As the architecture settles, I may document how to create custom libraries and backends. It's still too early to make any promises.

In the meantime, I welcome ideas and suggestions!
