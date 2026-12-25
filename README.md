<h1 align="center">technical-design</h1>

<p align="center">what the system will look like, in one format</p>

## 1. What it is

`rules/technical-page.md` states one format for a technical design: a diagram of what changes, what cannot be taken back, the blockers, an estimate for each user story, the questions settled and the figure that shows the work succeeded. It goes to `.technical-design/<name>.md`, one file per piece of work. It starts from a functional design, and says what is missing when there is none.

`hooks/guard-technical-design.sh` keeps the steps of building it out of it. It reads the text a session is about to write and denies the write when a line names a file path, a code file, a call or a name written as code, or opens a block of code, naming each line it refused.

## 2. How it works

| File                              | When it runs              | What it does                                                           |
| --------------------------------- | ------------------------- | ---------------------------------------------------------------------- |
| `rules/technical-design.md`       | session start             | points the session at `rules/technical-page.md`, by its installed path |
| `hooks/guard-technical-design.sh` | before an edit or a write | denies a write to a technical design that names how the work is built  |

The guard reads every line of a markdown file under `.technical-design/`, and in any other markdown file the lines under `## Technical Design`, `## Question Log` and `## Outcome`. Sketches and `mermaid`, `xml` and `text` blocks are not read, and neither is a link's address. It cannot see a step of building written in plain words, such as "the list is saved in a table". That stays a rule in the file.

## 3. Install

<!-- ai-plugin-sdk install -->

Copy/paste into your CLI prompt:

```text
Install the technical-design plugin from https://github.com/justinkek/technical-design, refer to the repo's INSTALL.md for instructions.
```

Or 🔗 [check the installation instructions](INSTALL.md).

See 🔗 [product compatibility](COMPATIBILITY.md) for what installation,
hooks and reloads support on each product and surface.

<!-- ai-plugin-sdk install end -->

## 4. Tests

    tests/run-tests

The plugin's own behaviour is above. The SDK's suite runs against it too:

    ../ai-plugin-sdk/tests/run-tests "$PWD"
