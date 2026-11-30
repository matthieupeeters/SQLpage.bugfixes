# Working on SQLPage

## Keep guidance small

This file records durable architectural constraints and instructions for agents.
[CONTRIBUTING.md](./CONTRIBUTING.md) covers contributor setup and validation;
[CI](./.github/workflows/ci.yml) defines the supported test matrix. Discover module
layout, APIs, schemas, and detailed behavior from the code and nearby tests.

Edit and prune these documents rather than appending after every task. Add guidance
only when it expresses a lasting rule that cannot be made clear in code. Put local
implementation caveats beside the implementation or regression test. Keep user-facing
reference material in the official documentation site. Do not duplicate it here.



## Changes and validation

Keep changes scoped to the task, including formatting. Reuse existing tests and
parameterize repeated setup without removing assertions or scenarios. Run the
relevant tests and the formatting/lint checks in CONTRIBUTING.md before stopping.
Report unavailable checks and failures accurately; a test summary followed by a
hung process is a failure.

Update the existing page or documentation migration for changed behavior. Add a
migration only for new documentation content.

Build and preview the official site with the commands in its [README](./examples/official-site/README.md).
Update `configuration.md` for configuration changes.

Add a concise CHANGELOG.md entry only for user-visible changes to SQLPage itself,
and never edit an already tagged release. Be careful: sometimes a tiny subdependency
update does have a user visible impact that needs a changelog entry. 
