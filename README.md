# RuleTrail GitHub Action

Runs in your CI, builds the change model for a pull request (files, layers, endpoints, risky
migrations, call chains, changed configuration values, calls an endpoint stopped making, field
changes of data types and each changed endpoint's parameters and request and response fields, and
the names the pull request removed or changed with the lines that still use them, at most 240) and
uploads it with the job's OIDC token. No secret to store. It sends the code the pull request
changes, never the whole repository, and masks secrets first. Older versions of the action still
work; RuleTrail then shows the change with less detail.

Java and Spring are read in most detail. Python, TypeScript, JavaScript, Go, Kotlin, C#, Rust, Ruby
and PHP are read with a parser that ships with the action (nothing is downloaded while it runs).
Changes in any other language are checked by their changed lines.

```yaml
name: RuleTrail
on: pull_request
permissions:
  contents: read
  id-token: write        # lets the job prove which repository it runs for
jobs:
  ruletrail:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0   # base and head commits are both needed
      - uses: rule-trail/action@v1
```

The `api` input is RuleTrail's address and defaults to `https://app.rule-trail.com`; a workspace
on another deployment sets it (`with: api: https://…`), as the setup snippet in the app does.

**Screens** (before and after pictures of changed UI, docs/setup/screens.md): give a folder of PNG
screenshots with `screens: <folder>` and add `push` to your default branch as a trigger, so the
"before" pictures stay current. For Storybook or for drawing changed components, use
`rule-trail/action/host@v1`, which runs the same step on the runner (Node and Chrome); this action's
container has neither. `screens-budget` (seconds, default 240) caps all screen work; `0` turns it off.

Pin the action by commit SHA. Fork pull requests get no OIDC token; RuleTrail falls back to the
diff GitHub provides and shows a reduced analysis.
