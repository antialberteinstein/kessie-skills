---
name: pr-review
description: "Review or test a GitHub pull request. Inspects diffs, analyzes code quality, security, and test coverage, and always posts the review on the PR as comments the author can act on."
metadata:
  author: "Nhat Nguyen"
  requires: "GitHub CLI (gh), git"
---

# Pull Request Review Skill

## Overview
Inspects, reviews, and optionally tests a GitHub pull request, then posts structured, actionable feedback on the PR itself, so the person who opened it can see, understand, and fix each point. It makes no unauthorized code edits.

## When to Use
- Triggered by `/pr-review` or `/pull-request-review <PR_NUMBER | URL>`.
- If the PR identifier is missing, prompt the user for the PR number or URL.
- Clarify mode if unspecified: **Code Review** (diff analysis) vs. **Local Testing** (checkout and run test suite).

## Workflow

### 1. Fetch PR Information
- Inspect metadata and description:
  ```bash
  gh pr view <PR_NUMBER>
  ```
- Inspect changed files and diff:
  ```bash
  gh pr diff <PR_NUMBER>
  ```

### 2. Execution Modes

#### Mode A: Code Review (Default)
- Analyze the diff directly without altering the local git state.
- Evaluate against:
  1. **Correctness & Logic**: Bugs, edge cases, off-by-one errors.
  2. **Security**: Secrets, unvalidated inputs, injection risks.
  3. **Performance & Scalability**: N+1 queries, memory leaks, unindexed lookups.
  4. **Quality & Maintainability**: Clean code, readability, proper error handling.
  5. **Test Coverage**: Presence of unit/integration tests for changed code.

#### Mode B: Local Testing (When requested)
- Checkout the PR branch locally:
  ```bash
  gh pr checkout <PR_NUMBER>
  ```
- Install dependencies and run existing/new tests:
  ```bash
  npm test # or pytest / cargo test / go test depending on stack
  ```
- Verify behavior against requirements.

### 3. Write Structured Feedback
Write clear, constructive feedback formatted as:
- **Summary**: Concise high-level assessment.
- **Key Findings**: Blockers (critical bugs/security issues) vs. Non-blocking suggestions.
- **Code Recommendations**: Concrete code snippets where improvements are needed.
- **Verdict**: `Approve`, `Request Changes`, or `Comment`.

In Mode B, also list the commands you ran and their results.

### 4. Post the Review on the PR (Required)
Every review ends with comments on the PR. Never leave the feedback only in the chat.

- Post one GitHub review: the structured feedback above as the review body, plus an inline comment
  for each finding tied to a specific line.
- Gather the inputs:
  ```bash
  gh pr view <PR> --json url,headRefOid,author \
    --jq '.url, .headRefOid, .author.login'   # PR URL gives OWNER/REPO; headRefOid is the reviewed commit
  gh api user --jq .login                     # your login
  ```
  Use the explicit `repos/OWNER/REPO/...` path from the PR URL; don't rely on gh's `{owner}/{repo}`
  placeholder, which only works inside a checkout of that same repo.
- `event` follows the verdict: `APPROVE`, `REQUEST_CHANGES`, or `COMMENT`. GitHub refuses
  `APPROVE` and `REQUEST_CHANGES` on your own PR (author login equals your login); then use
  `COMMENT` and keep the verdict in the body.
- Inline comments may only target lines inside a diff hunk shown by `gh pr diff`. `line` is the
  line number in the file, not the position in the diff: the new version's number with `side: "RIGHT"`
  (added or unchanged lines), the old version's with `side: "LEFT"` (removed lines). Put findings
  outside the diff in the body instead.
- In a temporary directory, write the body to `body.md` and the inline comments to `comments.json`,
  for example `[{ "path": "src/app.ts", "line": 42, "side": "RIGHT", "body": "<finding and fix>" }]`.
  Build the payload with `jq` (don't hand-escape Markdown into JSON) and post it:
  ```bash
  jq -n --arg event "<EVENT>" --arg commit "<headRefOid>" \
    --rawfile body "$DIR/body.md" --slurpfile comments "$DIR/comments.json" \
    '{event: $event, commit_id: $commit, body: $body, comments: $comments[0]}' > "$DIR/review.json"
  gh api repos/OWNER/REPO/pulls/<PR_NUMBER>/reviews --method POST --input "$DIR/review.json"
  ```
- Write each comment for the PR author: what is wrong, why it matters, and how to fix it.
- Never put secrets, tokens, or personal data in a comment.
- A review is all or nothing: if GitHub rejects it with a 422 because an inline comment can't be
  resolved, move that comment into the body as `path:line – text` and post again. If it fails
  for another reason, report the error verbatim and show the full review in the chat so nothing is lost.
- After posting, give the user the review link (`html_url` in the response).

> **Note**: Do not modify code on the PR branch unless explicitly asked by the user. Posting the review comments is always part of the job and needs no extra request.
